import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'ai.dart';
import 'masuk.dart';
import 'mesin.dart';

const versi = '0.1.1';
late App app;
bool get diHP => defaultTargetPlatform == TargetPlatform.iOS;
String t(String en, String id) => _gawai(app.s['bhs'] == 'id' ? id : en);

/// Teks ditulis untuk Mac; di iPhone nama perangkat dan kata kerjanya disesuaikan.
String _gawai(String x) => !diHP
    ? x
    : x
        .replaceAll('System Settings', 'Settings')
        .replaceAll(RegExp(r'\bMac\b'), 'iPhone')
        .replaceAllMapped(RegExp(r'\b([Cc]lick|[Kk]lik)\b'), (m) => const {'Click': 'Tap', 'click': 'tap', 'Klik': 'Ketuk', 'klik': 'ketuk'}[m[1]]!);
String dua(Object? a) => '${(a as List)[app.s['bhs'] == 'id' ? 1 : 0]}';
String tgl(DateTime d) => '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
DateTime senin(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
int jumlahKata(String x) => RegExp(r"[\p{L}\p{N}']+", unicode: true).allMatches(x).length;
double rerata(Iterable<num> l) => l.isEmpty ? 0 : l.reduce((a, b) => a + b) / l.length;

/// Seluruh keadaan aplikasi: data tersimpan, layar, pelajaran, suara, dan sambungan AI.
class App extends ChangeNotifier {
  App(this.mesin, this.isi, {Http? http}) {
    ai = AI(setelan: () => s, kunci: (p) => kunci[p] ?? '', http: http ?? httpAsli);
    mesin.saatKejadian = _kejadian;
  }
  final Mesin mesin;
  final Peta isi;
  late final AI ai;
  late final Telinga telinga = Telinga(this);
  String folder = '';

  // ---- Data ----
  Peta s = {
    'mulai': false, 'bhs': 'id', 'jelas': 'id', 'aksen': 'en-US', 'level': 'B1', 'minat': [], 'panjang': 12, 'laju': 0.95, 'suara': '',
    'bebas': false, 'periksa': false, 'tutup': false, 'tema': 'auto', 'penyedia': 'openrouter', 'model': '', 'daftar': [], 'riset': '', 'per': {},
  };
  List kata = [], inti = [], riwayat = [], skor = [];
  Peta stat = {'hari': {}, 'kata': 0, 'salah': {}}, bunyi = {}, baru = {'cek': 0, 'lewati': ''};
  Peta? p; // pelajaran berjalan
  final kunci = <String, String>{};
  List<Map> suara = [];

  Object? _baca(String k) {
    try {
      return jsonDecode(File('$folder/$k.json').readAsStringSync());
    } catch (_) {
      return null;
    }
  }

  /// Tulis ke berkas sementara lalu ganti nama, supaya data lama aman bila aplikasi mati di tengah.
  void tulis(String k, Object? v) {
    if (folder.isEmpty) return;
    try {
      File('$folder/$k.tmp')
        ..writeAsStringSync(jsonEncode(v), flush: true)
        ..renameSync('$folder/$k.json');
    } catch (_) {
      pesan(t('Could not save. Check your free storage.', 'Gagal menyimpan. Periksa sisa penyimpanan.'));
    }
  }

  Future<void> muat() async {
    folder = await mesin.folder();
    s['bhs'] = Platform.localeName.startsWith('id') ? 'id' : 'en';
    final lama = _baca('setelan') as Peta?;
    s.addAll(lama ?? {});
    if (lama == null) {
      // Pasang ulang: Keychain masih menyimpan kunci, jadi tidak perlu diminta lagi.
      for (final n in ['openrouter', 'groq', 'gemini']) {
        if ((await mesin.bacaKunci(n)).isNotEmpty) s['kunciAda'] = [...(s['kunciAda'] as List? ?? const []), n];
      }
      final l = s['kunciAda'] as List?;
      if (l != null) s['penyedia'] = l.first;
    }
    kata = (_baca('kata') as List?) ?? [];
    inti = (_baca('inti') as List?) ?? [];
    riwayat = (_baca('riwayat') as List?) ?? [];
    skor = (_baca('skor') as List?) ?? [];
    stat = (_baca('stat') as Peta?) ?? stat;
    bunyi = (_baca('bunyi') as Peta?) ?? {};
    baru = (_baca('baru') as Peta?) ?? baru;
    p = _baca('jalan') as Peta?;
    // Hanya penyedia yang pernah disambungkan yang dibaca, supaya Keychain tidak ditanya tanpa perlu.
    for (final n in (s['kunciAda'] as List? ?? const [])) {
      kunci['$n'] = await mesin.bacaKunci('$n');
    }
    suara = await mesin.suara();
    layar = [s['mulai'] == true ? ('beranda', null) : ('sambut', null)];
    if (s['model'] == '' && adaKunci) unawaited(sambung());
    if (s['mulai'] == true && DateTime.now().millisecondsSinceEpoch - (baru['cek'] as int) > 12 * 36e5) {
      Timer(const Duration(seconds: 3), () => cekBaru(false));
    }
  }

  void setel(Peta o) {
    s.addAll(o);
    tulis('setelan', s);
    notifyListeners();
  }

  void segar() => notifyListeners();
  bool get adaKunci => (kunci[s['penyedia']] ?? '').isNotEmpty;

  Future<void> hapusSemua() async {
    for (final n in ['openrouter', 'groq', 'gemini']) {
      if (kunci.containsKey(n)) await mesin.simpanKunci(n, '');
    }
    kunci.clear();
    for (final f in Directory(folder).listSync()) {
      if (f is File && f.path.endsWith('.json')) f.deleteSync();
    }
    kata = [];
    inti = [];
    riwayat = [];
    skor = [];
    stat = {'hari': {}, 'kata': 0, 'salah': {}};
    bunyi = {};
    p = null;
    s = {...s, 'mulai': false, 'model': '', 'daftar': [], 'riset': '', 'per': {}, 'minat': [], 'kunciAda': [], 'penyedia': 'openrouter'};
    layar = [('sambut', null)];
    notifyListeners();
  }

  /// Dipanggil saat izin mikrofon atau pengenal ucapan ditolak.
  void Function(String kode, String teks)? saatPerluIzin;

  // ---- Layar ----
  List<(String, Object?)> layar = [('sambut', null)];
  static const utama = ['beranda', 'latih', 'kemajuan', 'setelan'];
  (String, Object?) get kini => layar.last;

  void buka(String n, [Object? arg, bool ganti = false]) {
    telinga.batal();
    diam();
    if (n == 'sambut' && s['mulai'] != true) layar = [];
    if (utama.contains(n)) {
      layar = [(n, arg)];
    } else {
      if (ganti && layar.isNotEmpty) layar.removeLast();
      layar.add((n, arg));
    }
    notifyListeners();
  }

  void mundur() {
    telinga.batal();
    diam();
    layar.removeLast();
    if (layar.isEmpty) layar = [(s['mulai'] == true ? 'beranda' : 'sambut', null)];
    notifyListeners();
  }

  String? teksPesan;
  Timer? _jamPesan;
  void pesan(String x) {
    teksPesan = x;
    _jamPesan?.cancel();
    _jamPesan = Timer(const Duration(milliseconds: 4500), () {
      teksPesan = null;
      notifyListeners();
    });
    notifyListeners();
  }

  // ---- Suara tutor ----
  int _nomor = 0;
  String? _ucapan;
  VoidCallback? _sesudah;
  String wajah = ''; // '', bicara, dengar, pikir, senang

  void ucap(String x, {double? laju, VoidCallback? sesudah}) {
    telinga.batal();
    _ucapan = 'u${++_nomor}';
    _sesudah = sesudah;
    mesin.ucap(x, s['aksen'] as String, s['suara'] as String, laju ?? (s['laju'] as num).toDouble(), _ucapan!);
    notifyListeners();
  }

  bool get sedangUcap => _ucapan != null;

  void diam() {
    if (_ucapan == null) return;
    _ucapan = null;
    _sesudah = null;
    wajah = '';
    mesin.hening();
  }

  void _kejadian(String n, Map d) {
    switch (n) {
      case 'masukBatal':
        if (masuk != null) batalMasuk();
      case 'ucapMulai':
        if (d['id'] == _ucapan) wajah = 'bicara';
        notifyListeners();
      case 'ucapSelesai':
        if (d['id'] != _ucapan) return;
        final f = _sesudah;
        _ucapan = null;
        _sesudah = null;
        wajah = '';
        notifyListeners();
        f?.call();
      default:
        telinga.kejadian(n, d);
    }
  }

  // ---- Sambungan AI ----
  bool menguji = false;
  Masuk? masuk;

  Future<bool> sambung() async {
    final py = s['penyedia'] as String;
    menguji = true;
    notifyListeners();
    try {
      final l = await ai.model(py), m = await ai.uji(py, l);
      if (s['penyedia'] != py) return false;
      setel({'daftar': l, 'model': m, 'mulai': true});
      pesan(t('Connected. You are ready to talk.', 'Tersambung. Siap mengobrol.'));
      return true;
    } on GalatAI catch (e) {
      pesan(galatTeks(e));
      return false;
    } finally {
      menguji = false;
      notifyListeners();
    }
  }

  Future<bool> pasangKunci(String py, String k) async {
    if (!await mesin.simpanKunci(py, k)) {
      pesan(t('This Mac could not store the key.', 'Mac ini gagal menyimpan kunci.'));
      return false;
    }
    kunci[py] = k;
    setel({'kunciAda': kunci.keys.toList()});
    return true;
  }

  Future<void> sesudahSambung(bool ok) async {
    if (!ok || kini.$1 != 'kunci') return;
    layar.length > 1 && layar[layar.length - 2].$1 != 'siapkan' ? mundur() : buka('beranda');
  }

  Future<void> masukOtomatis() async {
    await masuk?.batalkan();
    final m = masuk = Masuk();
    notifyListeners();
    String? k;
    try {
      k = await m.jalankan((u) async {
        if (!await mesin.masuk(u)) throw const FormatException('browser');
      });
    } catch (_) {
      k = null;
    }
    if (masuk != m) return; // sudah dibatalkan atau diulang
    masuk = null;
    await mesin.kedepan();
    if (k == null) return pesan(t('Sign-in was not completed. Try again.', 'Proses masuk belum selesai. Coba lagi.'));
    if (await pasangKunci('openrouter', k) && s['penyedia'] == 'openrouter') await sesudahSambung(await sambung());
  }

  void batalMasuk() {
    final m = masuk;
    masuk = null;
    m?.batalkan();
    notifyListeners();
  }

  void gantiPenyedia(String x) {
    if (x == s['penyedia']) return;
    if (masuk != null) batalMasuk();
    final per = {...(s['per'] as Map), s['penyedia']: {'model': s['model'], 'daftar': s['daftar']}};
    final b = per[x] as Map? ?? {'model': '', 'daftar': []};
    setel({'per': per, 'penyedia': x, 'model': b['model'], 'daftar': b['daftar']});
  }

  // ---- Pelajaran ----
  bool sibuk = false, mengetik = false;
  GalatAI? galat;
  String draf = '';
  (double, int)? _ukur;
  int _urut = 0;

  Future<void> mulaiPelajaran(Peta o) async {
    if (s['model'] == '' && adaKunci) {
      if (!await sambung()) return buka('kunci');
    }
    if (s['model'] == '') {
      pesan(t('Connect the free AI first.', 'Sambungkan AI gratis dulu.'));
      return buka('kunci');
    }
    p = {'id': DateTime.now().millisecondsSinceEpoch, 'pesan': [], 'n': 0, 'batas': o['jenis'] == 'bebas' ? 0 : s['panjang'], 'tgl': tgl(DateTime.now()), ...o};
    tulis('jalan', p);
    mengetik = false;
    draf = '';
    layar = [('beranda', null)];
    buka('obrol');
    await balas();
  }

  void lanjutkan() {
    buka('obrol');
    final l = p!['pesan'] as List;
    if (!sibuk && (l.isEmpty || l.last['r'] == 'saya')) balas();
  }

  bool get giliranku => !sibuk && p != null && (p!['pesan'] as List).isNotEmpty && p!['pesan'].last['r'] == 'guru';

  void kirimSaya(String x, {double dtk = 0, int jeda = 0}) {
    if (x.trim().isEmpty || !giliranku) return;
    if (mengetik && _ukur != null) (dtk, jeda) = _ukur!;
    _ukur = null;
    (p!['pesan'] as List).add(<String, dynamic>{'r': 'saya', 't': x.trim(), 'dtk': dtk, 'jeda': jeda});
    p!['n'] = (p!['n'] as int) + 1;
    draf = '';
    mengetik = false;
    tulis('jalan', p);
    balas();
  }

  Future<void> balas() async {
    final q = p!, u = ++_urut;
    sibuk = true;
    galat = null;
    wajah = 'pikir';
    notifyListeners();
    try {
      final sl = (stat['salah'] as Map).entries.where((e) => (e.value as int) > 1).toList()..sort((a, b) => (b.value as int).compareTo(a.value as int));
      final o = await ai.giliran(q, [for (final e in sl.take(4)) '${e.key}']);
      if (u != _urut || p != q) return;
      final l = q['pesan'] as List;
      if (l.isNotEmpty && l.last['r'] == 'saya') {
        l.last.addAll({'koreksi': o['koreksi'], 'alami': o['alami'], 'tip': o['tip'], 'dinilai': true});
        stat['kata'] = (stat['kata'] as int) + jumlahKata(l.last['t'] as String);
        for (final k in o['koreksi'] as List) {
          final j = '${k['jenis']}'.toLowerCase();
          if (j.isNotEmpty) stat['salah'][j] = ((stat['salah'][j] ?? 0) as int) + 1;
        }
        tulis('stat', stat);
      }
      l.add(<String, dynamic>{'r': 'guru', 't': o['t'], 'arti': o['arti'], 'saran': o['saran']});
      tulis('jalan', q);
      sibuk = false;
      wajah = '';
      notifyListeners();
      if (kini.$1 != 'obrol') return;
      ucap(o['t'] as String, sesudah: () {
        if (s['bebas'] == true && !habis && kini.$1 == 'obrol' && !mengetik && !adaDialog) dengarkan();
      });
    } on GalatAI catch (e) {
      if (u != _urut) return;
      sibuk = false;
      wajah = '';
      galat = e;
      notifyListeners();
    }
  }

  bool adaDialog = false;
  bool get habis => p != null && (p!['batas'] as int) > 0 && (p!['n'] as int) >= (p!['batas'] as int);

  void dengarkan() {
    if (telinga.aktif) return telinga.cukup();
    if (!giliranku) return;
    telinga.mulai(
        otomatis: s['bebas'] == true,
        selesai: (h) {
          if (h.batal) return;
          if (h.teks.isEmpty) return h.kode.isEmpty || h.kode == 'sepi' ? pesan(t('I did not hear anything. Try again.', 'Tidak terdengar apa-apa. Coba lagi.')) : null;
          if (s['periksa'] == true) {
            draf = h.teks;
            mengetik = true;
            _ukur = (h.dtk, h.jeda);
            return notifyListeners();
          }
          kirimSaya(h.teks, dtk: h.dtk, jeda: h.jeda);
        });
  }

  void ketik(bool x) {
    telinga.batal();
    mengetik = x;
    _ukur = null;
    notifyListeners();
  }

  void buang() {
    _urut++;
    sibuk = false;
    galat = null;
    p = null;
    tulis('jalan', null);
    buka('beranda');
  }

  Future<GalatAI?> akhiri({bool tanpa = false}) async {
    final q = p!;
    if (!(q['pesan'] as List).any((m) => m['r'] == 'saya')) {
      buang();
      return null;
    }
    telinga.batal();
    diam();
    _urut++;
    galat = null;
    if (!tanpa) {
      sibuk = true;
      notifyListeners();
      try {
        q['inti'] = await ai.inti(q);
      } on GalatAI catch (e) {
        sibuk = false;
        notifyListeners();
        return e;
      }
      sibuk = false;
    }
    final h = tgl(DateTime.now());
    stat['hari'][h] = ((stat['hari'][h] ?? 0) as int) + 1;
    tulis('stat', stat);
    riwayat = [q, ...riwayat].take(60).toList();
    tulis('riwayat', riwayat);
    final u = ukur(q), n = nilai(u);
    skor = [...skor, {'id': q['id'], 'tgl': q['tgl'], 'g': n.$1, 'f': n.$2, 'kata': u.kata}];
    tulis('skor', skor);
    if (p == q) {
      p = null;
      tulis('jalan', null);
    }
    if (kini.$1 == 'obrol') buka('rangkum', q, true);
    return null;
  }

  // ---- Kata dan bunyi ----
  static const jarak = [0, 1, 3, 7, 14, 30];
  List get jatuh => kata.where((k) => (k['kapan'] as int) <= DateTime.now().millisecondsSinceEpoch).toList();

  void simpanKata(Peta k) {
    if (!kata.any((x) => x['w'] == k['w'])) kata.insert(0, {...k, 'kotak': 0, 'kapan': DateTime.now().millisecondsSinceEpoch});
    tulis('kata', kata);
    pesan(t('Word saved.', 'Kata disimpan.'));
  }

  void nilaiUlasan(Map k, bool ingat) {
    k['kotak'] = ingat ? min(5, (k['kotak'] as int) + 1) : 0;
    k['kapan'] = DateTime.now().millisecondsSinceEpoch + (ingat ? jarak[k['kotak'] as int] * 86400000 : 600000);
    tulis('kata', kata);
    notifyListeners();
  }

  void catatBunyi(String k, String j, double n) {
    final o = bunyi.putIfAbsent(k, () => {'u': [], 'd': []}) as Map;
    final l = [...o[j] as List, n];
    o[j] = l.skip(max(0, l.length - 20)).toList();
    tulis('bunyi', bunyi);
  }

  int? persen(String k, String j) {
    final l = (bunyi[k] as Map?)?[j] as List?;
    return l == null || l.length < 4 ? null : (rerata(l.cast<num>()) * 100).round();
  }

  bool _cocok(String w, String h) {
    final l = {w, ...((isi['sama'] as Map)[w] as List? ?? const [])};
    return rata(h).split(' ').any(l.contains);
  }

  /// tepat = tebakan pertama; tertukar = terdengar pasangannya; hampir = ada di tebakan lain.
  String nilaiKata(String w, String lawan, List<String> l) {
    final a = l.isEmpty ? '' : l.first, x = _cocok(w, a), y = _cocok(lawan, a);
    if (x && y) return rata(a).split(' ').length == 1 ? 'tepat' : 'hampir';
    if (x) return 'tepat';
    if (y) return 'tertukar';
    return l.skip(1).any((z) => _cocok(w, z)) ? 'hampir' : 'lain';
  }

  // ---- Kemajuan ----
  int get rentetan {
    final h = stat['hari'] as Map;
    var d = DateTime.now(), n = 0;
    if (h[tgl(d)] == null) d = DateTime(d.year, d.month, d.day - 1);
    while (h[tgl(d)] != null) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  // ---- Pembaruan ----
  /// Rilis Mac memakai berkas `PY-Speak-mac-VERSI.dmg` di Releases yang sama dengan Android.
  (String, String)? adaBaru;
  Future<void> cekBaru(bool manual) async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final r = await c.getUrl(Uri.parse('https://api.github.com/repos/periyad1/PY-Speak/releases?per_page=30'));
      r.headers.set('User-Agent', 'PY-Speak');
      final h = await r.close().timeout(const Duration(seconds: 10));
      final j = jsonDecode(await h.transform(utf8.decoder).join()) as List;
      baru['cek'] = DateTime.now().millisecondsSinceEpoch;
      tulis('baru', baru);
      adaBaru = pilihRilis(j, versi, diHP ? 'ios' : 'mac');
      if (adaBaru != null && !manual && baru['lewati'] == adaBaru!.$1) adaBaru = null;
      if (manual && adaBaru == null) pesan(t('You have the latest version.', 'Sudah versi terbaru.'));
      notifyListeners();
    } catch (_) {
      if (manual) pesan(t('Could not reach GitHub. Try again later.', 'Tidak bisa menghubungi GitHub. Coba lagi nanti.'));
    } finally {
      c.close(force: true);
    }
  }
}

bool lebihBaru(String a, String b) {
  final x = a.split('.').map(int.parse).toList(), y = b.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i] > y[i];
  }
  return false;
}

(String, String)? pilihRilis(List rilis, String kini, [String sistem = 'mac']) {
  (String, String)? h;
  for (final r in rilis) {
    if (r['draft'] == true || r['prerelease'] == true) continue;
    for (final a in r['assets'] as List? ?? const []) {
      final v = RegExp('^PY-Speak-$sistem-(\\d+\\.\\d+\\.\\d+)\\.(dmg|ipa)\$').firstMatch('${a['name']}')?.group(1);
      final u = '${r['html_url']}';
      if (v != null && u.startsWith('https://github.com/periyad1/PY-Speak/') && lebihBaru(v, h?.$1 ?? kini)) h = (v, u);
    }
  }
  return h;
}

// ---- Skor: rumus sama dengan versi Android ----
class Ukuran {
  Ukuran(this.kata, this.kor, this.wpm, this.dtk, this.jeda);
  final int kata, kor, wpm, jeda;
  final double dtk;
}

Ukuran ukur(Map p) {
  final l = (p['pesan'] as List).where((m) => m['r'] == 'saya').toList();
  int k(Iterable x) => x.fold(0, (a, m) => a + jumlahKata(m['t'] as String));
  final b = l.where((m) => ((m['dtk'] ?? 0) as num) > 3).toList();
  final d = b.fold<double>(0, (a, m) => a + (m['dtk'] as num));
  return Ukuran(k(l), l.fold(0, (a, m) => a + ((m['koreksi'] as List?)?.length ?? 0)), d > 15 ? (k(b) / d * 60).round() : 0, d, b.fold(0, (a, m) => a + (m['jeda'] as int)));
}

/// Tata bahasa: turun 5 tiap 1 perbaikan per 100 kata. Kelancaran: 70% laju (40-130 kata/menit), 30% jeda panjang.
(int?, int?) nilai(Ukuran u) => (
      u.kata >= 30 ? (100 - 5 * (u.kor / u.kata * 100)).clamp(0, 100).round() : null,
      u.wpm > 0 ? (70 * ((u.wpm - 40) / 90).clamp(0, 1) + 30 * (1 - min(1, u.jeda / (u.dtk / 60) / 8))).round() : null,
    );

String galatTeks(GalatAI e) => switch (e.kode) {
      'jaringan' => t('No connection to the AI. Check your internet, then try again.', 'Tidak tersambung ke AI. Periksa internet, lalu coba lagi.'),
      'tanpaKunci' => t('Connect the free AI first.', 'Sambungkan AI gratis dulu.'),
      'tanpaGratis' => t('This Google project has no free tier. Use Automatic or Groq instead.', 'Proyek Google ini tidak punya paket gratis. Pakai Otomatis atau Groq.'),
      'verifikasi' => t('Google asks you to verify this project first, in AI Studio.', 'Google meminta proyek ini diverifikasi dulu di AI Studio.'),
      'kebijakan' => t('Your OpenRouter privacy settings block the free models. Change them at openrouter.ai/settings/privacy, or use Groq.', 'Setelan privasi OpenRouter-mu memblokir model gratis. Ubah di openrouter.ai/settings/privacy, atau pakai Groq.'),
      'kunci' => '${t('The AI provider refused this key.', 'Penyedia AI menolak kunci ini.')} ${e.rinci}',
      'kuota' => t('The free limit is used up for now. Wait a minute; if it still fails, the daily limit is reached.', 'Batas gratis sedang habis. Tunggu semenit; bila tetap gagal, berarti batas harian tercapai.'),
      'model' => t('No free AI model answered. Try again later or switch provider.', 'Tidak ada model AI gratis yang menjawab. Coba lagi nanti atau ganti penyedia.'),
      'sibuk' => t('The AI service is busy. Try again in a moment.', 'Layanan AI sedang sibuk. Coba lagi sebentar.'),
      'format' => t('The AI gave an unreadable answer. Try again.', 'Jawaban AI tidak terbaca. Coba lagi.'),
      _ => '${t('Something went wrong. Try again.', 'Ada kendala. Coba lagi.')} ${e.rinci}',
    };

class HasilDengar {
  HasilDengar(this.teks, {this.alternatif = const [], this.dtk = 0, this.jeda = 0, this.batal = false, this.kode = ''});
  final String teks, kode;
  final List<String> alternatif;
  final double dtk;
  final int jeda;
  final bool batal;
}

/// Mendengar sampai pengguna selesai. Pengenal suara Apple kadang mulai dari awal setelah jeda,
/// jadi potongan yang sudah selesai disimpan dan disambung.
class Telinga {
  Telinga(this.app);
  final App app;
  bool aktif = false, siap = false, _tutup = false, _otomatis = false;
  final _bagian = <String>[];
  String _sementara = '', _kode = '';
  double keras = 0;
  int _jeda = 0;
  double _bicara = 0;
  DateTime? _akhir;
  Timer? _diam, _sepi, _jaga;
  void Function(HasilDengar)? _selesai;

  String get teks => [..._bagian, _sementara].where((x) => x.isNotEmpty).join(' ');

  void mulai({bool otomatis = false, List<String> petunjuk = const [], required void Function(HasilDengar) selesai}) {
    app.diam();
    batal();
    aktif = true;
    siap = _tutup = false;
    _otomatis = otomatis;
    _bagian.clear();
    _sementara = _kode = '';
    _jeda = 0;
    _bicara = 0;
    _akhir = null;
    _selesai = selesai;
    app.wajah = 'dengar';
    app.mesin.dengar(app.s['aksen'] as String, petunjuk);
    app.segar();
  }

  void kejadian(String n, Map d) {
    if (!aktif) return;
    final l = (d['teks'] as List?)?.cast<String>() ?? const <String>[];
    switch (n) {
      case 'siap':
        siap = true;
        _sepi = Timer(const Duration(seconds: 12), () => _beres());
      case 'rms':
        keras = (d['v'] as num).toDouble();
      case 'sebagian':
        if (l.isEmpty || l.first == _sementara) return;
        _sepi?.cancel();
        _catat(l.first);
        if (_otomatis && !_tutup) {
          _diam?.cancel();
          _diam = Timer(const Duration(milliseconds: 1900), cukup);
        }
      case 'hasil':
        final x = l.isEmpty ? '' : l.first;
        if (x.isNotEmpty) _catat(x);
        return _beres(l);
      case 'galat':
        _kode = '${d['kode']}';
        if (_kode == 'mikrofon' || _kode == 'ucapan') {
          app.saatPerluIzin?.call(_kode, _pesan(''));
        } else if (teks.isEmpty && _kode != 'sepi') {
          app.pesan(_pesan('${d['rinci'] ?? ''}'));
        }
        return _beres();
    }
    app.segar();
  }

  void _catat(String x) {
    final n = DateTime.now(), a = _sementara.split(' ').where((w) => w.isNotEmpty).toList(), b = x.split(' ');
    if (a.length >= 3 && b.length < a.length * 0.6 && rata(a.first) != rata(b.first)) _bagian.add(_sementara);
    if (_akhir != null) {
      final d = n.difference(_akhir!).inMilliseconds / 1000;
      if (d > 1.6) _jeda++;
      _bicara += min(d, 1.6);
    }
    _akhir = n;
    _sementara = x;
  }

  void cukup() {
    if (!aktif || _tutup) return;
    _tutup = true;
    _diam?.cancel();
    app.mesin.cukup();
    _jaga = Timer(const Duration(seconds: 4), () => _beres());
    app.segar();
  }

  void _henti() {
    aktif = siap = false;
    keras = 0;
    for (final j in [_diam, _sepi, _jaga]) {
      j?.cancel();
    }
    app.mesin.batal();
    app.wajah = '';
  }

  void batal() {
    if (!aktif) return;
    _henti();
    final f = _selesai;
    _selesai = null;
    f?.call(HasilDengar('', batal: true));
    app.segar();
  }

  void _beres([List<String> alt = const []]) {
    if (!aktif) return;
    final h = HasilDengar(teks, alternatif: alt.isEmpty ? [teks] : alt, dtk: _bicara, jeda: _jeda, kode: _kode);
    _henti();
    final f = _selesai;
    _selesai = null;
    app.segar();
    f?.call(h);
  }

  String _pesan(String r) => switch (_kode) {
        'mikrofon' => diHP ? t('Turn on Microphone for PY-Speak in Settings.', 'Nyalakan Microphone untuk PY-Speak di Settings.') : t('Allow the microphone in System Settings > Privacy & Security > Microphone.', 'Izinkan mikrofon di System Settings > Privacy & Security > Microphone.'),
        'ucapan' => diHP ? t('Turn on Speech Recognition for PY-Speak in Settings.', 'Nyalakan Speech Recognition untuk PY-Speak di Settings.') : t('Allow PY-Speak in System Settings > Privacy & Security > Speech Recognition.', 'Izinkan PY-Speak di System Settings > Privacy & Security > Speech Recognition.'),
        'dikte' => t('Turn on Dictation in System Settings > ${diHP ? 'General > ' : ''}Keyboard, then try again.', 'Nyalakan Dictation di System Settings > ${diHP ? 'General > ' : ''}Keyboard, lalu coba lagi.'),
        'tanpaMik' => t('No microphone found. Connect one, or type instead.', 'Mikrofon tidak ditemukan. Sambungkan mikrofon, atau ketik saja.'),
        'tidakAda' => t('Speech recognition is not available right now. Check your internet.', 'Pengenal suara sedang tidak tersedia. Periksa internet.'),
        _ => '${t('The microphone stopped. Try again.', 'Mikrofon berhenti. Coba lagi.')} $r',
      };
}
