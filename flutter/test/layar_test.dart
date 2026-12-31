import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pyspeak/ai.dart';
import 'package:pyspeak/app.dart';
import 'package:pyspeak/kuti.dart';
import 'package:pyspeak/latihan.dart';
import 'package:pyspeak/main.dart';

import 'tiruan.dart';

late MesinTiruan mesin;
late AiTiruan ai;

Future<void> mulai(WidgetTester w, {bool siap = true, Size ukuran = const Size(1080, 760)}) async {
  w.view.physicalSize = ukuran;
  w.view.devicePixelRatio = 1;
  addTearDown(w.view.reset);
  mesin = MesinTiruan(Directory.systemTemp.createTempSync('py').path);
  ai = AiTiruan();
  app = App(mesin, jsonDecode(File('assets/isi.json').readAsStringSync()) as Peta, http: ai.call);
  if (siap) {
    mesin.simpan['openrouter'] = 'sk-or-ABCD';
    File('${mesin.dir}/setelan.json').writeAsStringSync(jsonEncode({'mulai': true, 'bhs': 'id', 'model': 'm', 'daftar': ['m'], 'kunciAda': ['openrouter']}));
    File('${mesin.dir}/baru.json').writeAsStringSync(jsonEncode({'cek': DateTime.now().millisecondsSinceEpoch, 'lewati': ''}));
  }
  app.saatPerluIzin = mintaIzin;
  await app.muat();
  if (!siap) app.s['bhs'] = 'id';
  await w.pumpWidget(const PYSpeak());
  await w.pump(const Duration(milliseconds: 300));
}

Future<void> foto(WidgetTester w, String n) async {
  await w.pump(const Duration(milliseconds: 400));
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('hasil/$n.png'));
}

Future<void> klik(WidgetTester w, String x) async {
  final f = find.text(x).last;
  await w.ensureVisible(f);
  await w.pump();
  await w.tap(f);
  await w.pump(const Duration(milliseconds: 400));
}

Future<void> selesai(WidgetTester w) async {
  await w.pumpWidget(const SizedBox());
  await w.pump(const Duration(seconds: 20));
}

void main() {
  setUpAll(() async {
    final m = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final f in m) {
      final l = FontLoader('${f['family']}');
      for (final a in f['fonts'] as List) {
        l.addFont(rootBundle.load('${a['asset']}'));
      }
      await l.load();
    }
  });

  testWidgets('sambutan sampai masuk otomatis', (w) async {
    await mulai(w, siap: false);
    await foto(w, '01-sambut');
    await w.pump(const Duration(milliseconds: 1500));
    await w.pump(const Duration(milliseconds: 1400));
    await foto(w, '02-sambut-benar');
    await klik(w, 'Coba satu kalimat');
    await klik(w, 'Mulai bicara');
    mesin.kirim('siap');
    await w.pump();
    expect(find.text('Bicara sekarang. Klik bila selesai'), findsOneWidget);
    mesin.kirim('hasil', {'teks': ['Nice to meet you. I want to speak English with confident']});
    await w.pump();
    expect(find.text('11 dari 12 kata dipahami'), findsNothing);
    expect(find.textContaining('kata dipahami'), findsOneWidget);
    await foto(w, '03-coba');
    await klik(w, 'Lanjut');
    await klik(w, 'Lanjut: sambungkan AI gratis');
    await foto(w, '04-kunci');
    await klik(w, 'Groq');
    await w.enterText(find.byType(TextField), ' gsk_rahasia ');
    await klik(w, 'Simpan dan uji');
    await w.pump(const Duration(milliseconds: 300));
    expect(app.kini.$1, 'beranda');
    expect(mesin.simpan['groq'], 'gsk_rahasia');
    expect(File('${mesin.dir}/setelan.json').readAsStringSync().contains('gsk_rahasia'), false);
    await selesai(w);
  });

  testWidgets('pelajaran penuh', (w) async {
    await mulai(w);
    await foto(w, '05-beranda');
    await klik(w, 'Percakapan');
    await klik(w, 'Mengajar dan belajar');
    expect(mesin.log.last.startsWith('ucap:'), true);
    await w.sendKeyEvent(LogicalKeyboardKey.space);
    mesin.kirim('siap');
    mesin.kirim('sebagian', {'teks': ['I am teaching at university since ten years']});
    await w.pump();
    await foto(w, '06-dengar');
    await w.sendKeyEvent(LogicalKeyboardKey.space);
    expect(mesin.log.last, 'cukup');
    mesin.kirim('hasil', {'teks': ['I am teaching at university since ten years']});
    await w.pump(const Duration(milliseconds: 300));
    await w.pump(const Duration(milliseconds: 300));
    expect((app.p!['pesan'][1]['koreksi'] as List).length, 2);
    await foto(w, '07-obrol');
    await klik(w, 'Lihat 2 perbaikan');
    await foto(w, '08-koreksi');
    await klik(w, 'Tutup');
    await klik(w, 'Terjemah');
    expect(find.textContaining('Sepuluh tahun itu lama'), findsOneWidget);
    // Jaringan putus: pesan tidak digandakan saat dicoba lagi.
    ai.antre.add((0, 'SocketException'));
    await klik(w, 'Ketik');
    await w.enterText(find.byType(TextField), 'fine');
    await klik(w, 'Kirim');
    expect(find.textContaining('Tidak tersambung ke AI'), findsOneWidget);
    await klik(w, 'Coba lagi');
    expect((app.p!['n'], (app.p!['pesan'] as List).length), (2, 5));
    // Aplikasi ditutup di tengah pelajaran.
    final lama = app.p!['id'];
    await app.muat();
    expect(app.p!['id'], lama);
    app.lanjutkan();
    await w.pump(const Duration(milliseconds: 300));
    await klik(w, 'Selesai');
    await w.pump(const Duration(milliseconds: 300));
    expect(app.kini.$1, 'rangkum');
    await foto(w, '09-rangkum');
    expect((app.riwayat.length, app.skor.length, app.p), (1, 1, null));
    await klik(w, 'have worked');
    expect(find.text('Benar'), findsOneWidget);
    await selesai(w);
  });

  testWidgets('bebas tangan mengirim sendiri', (w) async {
    await mulai(w);
    app.s['bebas'] = true;
    await app.mulaiPelajaran({'jenis': 'bebas', 'judul': 'Free talk'});
    await w.pump(const Duration(milliseconds: 300));
    mesin.tutorSelesai();
    expect(app.telinga.aktif, true);
    mesin.kirim('siap');
    mesin.kirim('sebagian', {'teks': ['I like it']});
    await w.pump(const Duration(seconds: 2));
    expect(mesin.log.last, 'cukup');
    mesin.kirim('hasil', {'teks': ['I like it']});
    await w.pump(const Duration(milliseconds: 300));
    expect(app.p!['n'], 1);
    await selesai(w);
  });

  testWidgets('bunyi, latihan, dan kemajuan', (w) async {
    await mulai(w);
    app.kata = [{'w': 'thorough', 'jenis': 'adjective', 'arti': 'teliti', 'en': 'careful', 'contoh': 'A thorough review.', 'kotak': 0, 'kapan': 0}];
    app.buka('latih');
    await foto(w, '10-latih');
    app.buka('bunyi');
    await foto(w, '11-bunyi');
    app.buka('ucapBunyi', 'th1');
    await w.pump(const Duration(milliseconds: 300));
    await klik(w, 'Mulai bicara');
    final q = mesin.petunjuk;
    expect(q.length, 2);
    mesin.kirim('siap');
    mesin.kirim('hasil', {'teks': [q[1]]});
    await w.pump();
    expect(find.textContaining('Terdengar seperti'), findsOneWidget);
    await foto(w, '12-tertukar');
    expect(app.bunyi['th1']['u'], [0]);
    await klik(w, 'Coba lagi');
    mesin.kirim('hasil', {'teks': [q[0]]});
    await w.pump();
    expect(app.bunyi['th1']['u'], [0]);
    app.buka('telingaBunyi', 'ii');
    await foto(w, '13-telinga');
    final k = DateTime.now(), r = Random(4);
    app.skor = [for (var i = 0; i < 16; i++) if (i != 6) {'tgl': tgl(k.subtract(Duration(days: 3 * i))), 'g': 88 - 2 * i + r.nextInt(5), 'f': i > 12 ? null : 70 - 2 * i + r.nextInt(6), 'kata': 90}];
    app.stat = {'hari': {tgl(k): 1}, 'kata': 1840, 'salah': {'present perfect': 6, 'articles': 4}};
    app.buka('kemajuan');
    await foto(w, '14-kemajuan');
    app.setel({'tema': 'gelap'});
    await foto(w, '15-gelap');
    app.buka('tentang');
    await foto(w, '16-tentang');
    app.buka('setelan');
    await foto(w, '17-setelan');
    await selesai(w);
  });

  testWidgets('tidak ada yang meluber di jendela sempit', (w) async {
    await mulai(w, ukuran: const Size(420, 700));
    for (final n in ['sambut', 'cobaDulu', 'siapkan', 'kunci', 'beranda', 'topik', 'peran', 'akademik', 'bacaan', 'latih', 'bunyi', 'kemajuan', 'setelan', 'tentang']) {
      app.buka(n);
      await w.pump(const Duration(milliseconds: 200));
      expect(w.takeException(), null, reason: n);
    }
    app.buka('beranda');
    await foto(w, '18-sempit');
    await app.mulaiPelajaran({'jenis': 'bebas', 'judul': 'Free talk'});
    await foto(w, '19-sempit-obrol');
    expect(find.byType(Kuti), findsWidgets);
    expect(bandingkan('a b', 'a b').$2, [true, true]);
    await selesai(w);
  });

  testWidgets('iPhone: teks, area aman, pasang ulang', (w) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await mulai(w, siap: false, ukuran: const Size(393, 852));
      w.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      await w.pump();
      await foto(w, 'i1-sambut');
      app.buka('cobaDulu');
      await w.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('iPhone akan meminta izin'), findsOneWidget);
      // Izin ditolak: ada jalan ke Settings.
      app.telinga.mulai(selesai: (_) {});
      mesin.kirim('galat', {'kode': 'mikrofon'});
      await w.pump(const Duration(milliseconds: 400));
      await klik(w, 'Buka Settings');
      expect(mesin.log.last, 'buka:app-settings:');
      app.buka('kunci');
      await foto(w, 'i2-kunci');
      // Aplikasi dipasang ulang: berkas hilang, Keychain masih ada.
      mesin.simpan['groq'] = 'gsk_lama';
      final a2 = App(mesin, app.isi, http: ai.call);
      app = a2;
      await a2.muat();
      await w.pump(const Duration(milliseconds: 300));
      expect((a2.s['penyedia'], a2.s['model'] != '', a2.s['mulai']), ('groq', true, true));
      a2.s['bhs'] = 'id';
      await w.pumpWidget(const SizedBox());
      await w.pumpWidget(const PYSpeak());
      a2.buka('beranda');
      await foto(w, 'i3-beranda');
      await a2.mulaiPelajaran({'jenis': 'klasik', 'judul': 'Teaching and learning'});
      a2.kirimSaya('I am teaching at university since ten years');
      await w.pump(const Duration(milliseconds: 300));
      await w.pump(const Duration(milliseconds: 300));
      await foto(w, 'i4-obrol');
      expect(find.text('Ketuk, bicara, ketuk lagi bila selesai'), findsOneWidget);
      a2.ketik(true);
      await foto(w, 'i5-ketik');
      for (final n in ['topik', 'peran', 'akademik', 'bacaan', 'latih', 'bunyi', 'kemajuan', 'setelan', 'tentang']) {
        a2.buka(n);
        await w.pump(const Duration(milliseconds: 200));
        expect(w.takeException(), null, reason: n);
      }
      await klik(w, 'Simpan QRIS ke Foto');
      expect(mesin.log.last.startsWith('gambar:'), true);
      a2.buka('ucapBunyi', 'th1');
      await foto(w, 'i6-bunyi');
      await selesai(w);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
