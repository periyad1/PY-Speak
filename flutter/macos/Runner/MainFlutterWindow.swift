import AVFoundation
import Cocoa
import FlutterMacOS
import Security
import Speech

class MainFlutterWindow: NSWindow {
  private var jembatan: Jembatan?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.title = "PY-Speak"
    self.minSize = NSSize(width: 420, height: 560)
    self.setContentSize(NSSize(width: 1080, height: 760))
    self.center()
    self.setFrameAutosaveName("PY-Speak")

    RegisterGeneratedPlugins(registry: flutterViewController)
    jembatan = Jembatan(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Penghubung Flutter dengan mikrofon, pengenal suara, suara tutor, Keychain, dan browser.
final class Jembatan: NSObject, AVSpeechSynthesizerDelegate {
  private let kanal: FlutterMethodChannel
  private let penutur = AVSpeechSynthesizer()
  private var idUcap: [ObjectIdentifier: String] = [:]
  private var mesin = AVAudioEngine()
  private var permintaan: SFSpeechAudioBufferRecognitionRequest?
  private var tugas: SFSpeechRecognitionTask?
  private var pengenal: SFSpeechRecognizer?
  private var sesi = 0
  private var rmsAkhir = Date.distantPast

  init(_ m: FlutterBinaryMessenger) {
    kanal = FlutterMethodChannel(name: "pyspeak", binaryMessenger: m)
    super.init()
    penutur.delegate = self
    kanal.setMethodCallHandler { [weak self] c, hasil in self?.tangani(c, hasil) }
  }

  private func kirim(_ nama: String, _ isi: [String: Any] = [:]) {
    DispatchQueue.main.async { self.kanal.invokeMethod("kejadian", arguments: ["nama": nama, "isi": isi]) }
  }

  private func tangani(_ c: FlutterMethodCall, _ hasil: @escaping FlutterResult) {
    let a = c.arguments as? [String: Any] ?? [:]
    switch c.method {
    case "folder":
      let u = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("PY-Speak")
      try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
      hasil(u.path)
    case "dengar":
      sesi += 1
      mintaIzin(a["bahasa"] as? String ?? "en-US", a["petunjuk"] as? [String] ?? [], sesi)
      hasil(nil)
    case "cukup":
      hentikanMik()
      permintaan?.endAudio()
      hasil(nil)
    case "batal":
      sesi += 1
      bersihkan()
      hasil(nil)
    case "ucap":
      ucap(a)
      hasil(nil)
    case "hening":
      idUcap.removeAll()
      penutur.stopSpeaking(at: .immediate)
      hasil(nil)
    case "suara":
      hasil(AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("en") }.map {
        ["id": $0.identifier, "nama": $0.name, "bahasa": $0.language, "mutu": $0.quality.rawValue] as [String: Any]
      })
    case "simpanKunci":
      hasil(simpanKunci(a["nama"] as? String ?? "", a["isi"] as? String ?? ""))
    case "bacaKunci":
      hasil(bacaKunci(a["nama"] as? String ?? ""))
    case "buka", "masuk":
      if let s = a["url"] as? String, let u = URL(string: s), u.scheme == "https" || u.scheme == "x-apple.systempreferences" {
        hasil(NSWorkspace.shared.open(u))
      } else {
        hasil(false)
      }
    case "kedepan":
      NSApp.activate(ignoringOtherApps: true)
      hasil(nil)
    default:
      hasil(FlutterMethodNotImplemented)
    }
  }

  // MARK: Mendengar

  private func mintaIzin(_ bahasa: String, _ petunjuk: [String], _ n: Int) {
    AVCaptureDevice.requestAccess(for: .audio) { boleh in
      guard boleh else { return self.kirim("galat", ["kode": "mikrofon"]) }
      SFSpeechRecognizer.requestAuthorization { st in
        guard st == .authorized else { return self.kirim("galat", ["kode": "ucapan"]) }
        DispatchQueue.main.async { if n == self.sesi { self.mulai(bahasa, petunjuk, n) } }
      }
    }
  }

  private func mulai(_ bahasa: String, _ petunjuk: [String], _ n: Int) {
    bersihkan()
    guard let p = SFSpeechRecognizer(locale: Locale(identifier: bahasa)), p.isAvailable else {
      return kirim("galat", ["kode": "tidakAda"])
    }
    pengenal = p
    let r = SFSpeechAudioBufferRecognitionRequest()
    r.shouldReportPartialResults = true
    r.taskHint = .dictation
    r.contextualStrings = petunjuk
    // Di perangkat bila bisa: suara tidak keluar dari Mac dan tanpa batas satu menit.
    r.requiresOnDeviceRecognition = p.supportsOnDeviceRecognition
    permintaan = r

    mesin = AVAudioEngine() // perangkat masukan bisa berganti sejak terakhir dipakai
    let masuk = mesin.inputNode
    let f = masuk.outputFormat(forBus: 0)
    guard f.sampleRate > 0, f.channelCount > 0 else { return kirim("galat", ["kode": "tanpaMik"]) }
    masuk.installTap(onBus: 0, bufferSize: 1024, format: f) { [weak self] b, _ in
      r.append(b)
      self?.keras(b)
    }
    mesin.prepare()
    do {
      try mesin.start()
    } catch {
      masuk.removeTap(onBus: 0)
      return kirim("galat", ["kode": "tanpaMik"])
    }
    tugas = p.recognitionTask(with: r) { [weak self] h, e in
      DispatchQueue.main.async {
        guard let s = self, n == s.sesi else { return }
        if let h = h {
          if h.isFinal {
            let l = h.transcriptions.map { $0.formattedString }
            s.bersihkan()
            s.kirim("hasil", ["teks": l])
            return
          }
          s.kirim("sebagian", ["teks": [h.bestTranscription.formattedString]])
        }
        if let e = e as NSError? {
          s.bersihkan()
          let kode = e.code == 1110 || e.code == 203 ? "sepi" : e.code == 201 ? "dikte" : "lain"
          s.kirim("galat", ["kode": kode, "rinci": "\(e.domain) \(e.code)"])
        }
      }
    }
    kirim("siap")
  }

  private func keras(_ b: AVAudioPCMBuffer) {
    guard Date().timeIntervalSince(rmsAkhir) > 0.08, let d = b.floatChannelData?[0], b.frameLength > 0 else { return }
    rmsAkhir = Date()
    var j: Float = 0
    for i in 0..<Int(b.frameLength) { j += d[i] * d[i] }
    let db = 20 * log10(max(sqrt(j / Float(b.frameLength)), 0.00001))
    kirim("rms", ["v": Double(max(0, min(1, (db + 50) / 40)))])
  }

  private func hentikanMik() {
    if mesin.isRunning { mesin.stop() }
    mesin.inputNode.removeTap(onBus: 0)
  }

  private func bersihkan() {
    if permintaan != nil { hentikanMik() }
    tugas?.cancel()
    tugas = nil
    permintaan = nil
  }

  // MARK: Bicara

  private func ucap(_ a: [String: Any]) {
    idUcap.removeAll()
    penutur.stopSpeaking(at: .immediate)
    let u = AVSpeechUtterance(string: a["teks"] as? String ?? "")
    let bahasa = a["bahasa"] as? String ?? "en-US"
    if let s = a["suara"] as? String, !s.isEmpty, let v = AVSpeechSynthesisVoice(identifier: s) {
      u.voice = v
    } else {
      u.voice = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == bahasa && !$0.identifier.contains("eloquence") && !$0.identifier.contains("speech.synthesis.voice") }
        .max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: bahasa)
    }
    u.rate = AVSpeechUtteranceDefaultSpeechRate * Float(a["laju"] as? Double ?? 1)
    idUcap[ObjectIdentifier(u)] = a["id"] as? String ?? ""
    penutur.speak(u)
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didStart u: AVSpeechUtterance) {
    if let id = idUcap[ObjectIdentifier(u)] { kirim("ucapMulai", ["id": id]) }
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) {
    if let id = idUcap.removeValue(forKey: ObjectIdentifier(u)) { kirim("ucapSelesai", ["id": id]) }
  }

  // MARK: Kunci API di Keychain

  private func dasar(_ nama: String) -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "PY-Speak", kSecAttrAccount as String: nama]
  }

  private func simpanKunci(_ nama: String, _ isi: String) -> Bool {
    SecItemDelete(dasar(nama) as CFDictionary)
    if isi.isEmpty { return true }
    var q = dasar(nama)
    q[kSecValueData as String] = Data(isi.utf8)
    return SecItemAdd(q as CFDictionary, nil) == errSecSuccess && bacaKunci(nama) == isi
  }

  private func bacaKunci(_ nama: String) -> String {
    var q = dasar(nama)
    q[kSecReturnData as String] = true
    var o: CFTypeRef?
    guard SecItemCopyMatching(q as CFDictionary, &o) == errSecSuccess, let d = o as? Data else { return "" }
    return String(data: d, encoding: .utf8) ?? ""
  }
}
