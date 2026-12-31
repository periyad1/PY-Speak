import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'ai.dart';
import 'alat.dart';
import 'app.dart';
import 'kuti.dart';

/// Bandingkan kata per kata dengan urutan terpanjang yang sama (LCS).
(List<String>, List<bool>) bandingkan(String target, String dengar) {
  final a = rata(target).split(' ').where((x) => x.isNotEmpty).toList(), b = rata(dengar).split(' ').where((x) => x.isNotEmpty).toList();
  final m = List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      m[i][j] = a[i] == b[j] ? m[i + 1][j + 1] + 1 : max(m[i + 1][j], m[i][j + 1]);
    }
  }
  final ok = <bool>[];
  var i = 0, j = 0;
  while (i < a.length) {
    if (j < b.length && a[i] == b[j]) {
      ok.add(true);
      i++;
      j++;
    } else if (j < b.length && m[i][j + 1] > m[i + 1][j]) {
      j++;
    } else {
      ok.add(false);
      i++;
    }
  }
  return (a, ok);
}

String teksRekam(bool sudah) {
  final d = app.telinga;
  return !d.aktif ? (sudah ? t('Try again', 'Coba lagi') : t('Start speaking', 'Mulai bicara')) : d.siap ? t('Speak now. Click when done', 'Bicara sekarang. Klik bila selesai') : t('Wait...', 'Tunggu...');
}

/// Ucapkan sebuah kalimat, lalu lihat kata mana yang dipahami.
class LatihUcap extends StatefulWidget {
  const LatihUcap(this.x, {super.key});
  final String x;
  @override
  State<LatihUcap> createState() => _LatihUcapState();
}

class _LatihUcapState extends State<LatihUcap> {
  HasilDengar? h;
  void _rekam() {
    if (app.telinga.aktif) return app.telinga.cukup();
    app.telinga.mulai(otomatis: true, petunjuk: [widget.x], selesai: (r) {
      if (mounted && !r.batal) setState(() => h = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = wr(context), r = h;
    final hasil = <Widget>[];
    if (r != null && r.teks.isEmpty) {
      hasil.add(Padding(padding: const EdgeInsets.only(top: 14), child: Text(t('No words came through. Wait for "Speak now", then start.', 'Tidak ada kata yang tertangkap. Tunggu "Bicara sekarang", lalu mulai.'))));
    } else if (r != null) {
      final (kata, ok) = bandingkan(widget.x, r.teks);
      final n = ok.where((x) => x).length, semua = n == kata.length;
      hasil.addAll([
        Padding(padding: const EdgeInsets.only(top: 14, bottom: 4), child: Text(semua ? t('Clearly understood', 'Dipahami dengan jelas') : t('$n of ${kata.length} words understood', '$n dari ${kata.length} kata dipahami'), style: judul(23, w: FontWeight.w600, c: semua ? w.benar : w.salah))),
        Text.rich(TextSpan(children: [for (var i = 0; i < kata.length; i++) TextSpan(text: '${kata[i]} ', style: ok[i] ? null : TextStyle(color: w.salah, fontWeight: FontWeight.w700))])),
        if (!semua) Redup('${t('Your Mac heard:', 'Mac-mu mendengar:')} ${r.teks}'),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.x, style: const TextStyle(fontSize: 21, height: 1.4)),
      Row(children: [Expanded(child: Tombol(t('Listen', 'Dengar'), () => app.ucap(widget.x))), const SizedBox(width: 10), Expanded(child: Tombol(t('Slower', 'Pelan'), () => app.ucap(widget.x, laju: .7)))]),
      ...hasil,
      Tombol(teksRekam(r != null), _rekam, utama: !app.telinga.aktif, bahaya: app.telinga.aktif),
    ]);
  }
}

void bukaUcap(String x) => dialog((_) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [H(t('Say this', 'Ucapkan ini'), atas: 0), LatihUcap(x), Tombol(t('Close', 'Tutup'), tutup)]));

/// Arti kata dari AI, dengan tombol simpan.
void bukaKata(String w, String kalimat) {
  final ada = app.kata.cast<Map?>().firstWhere((k) => '${k!['w']}'.toLowerCase() == w.toLowerCase(), orElse: () => null);
  final f = ada == null ? app.ai.kata(w, kalimat) : Future.value(ada.cast<String, dynamic>());
  dialog((c) => FutureBuilder<Peta>(
      future: f,
      builder: (c, s) {
        final k = s.data, kt = '${k?['w'] ?? w}';
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(kt, style: judul(30, c: wr(c).tinta)),
          const SizedBox(height: 8),
          if (k != null) ...[
            Redup('${k['jenis']}'),
            Text('${k['arti']}', style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('${k['en']}'),
            const SizedBox(height: 6),
            Redup('${k['contoh']}', u: 17),
          ] else if (s.hasError)
            Text(s.error is GalatAI ? galatTeks(s.error! as GalatAI) : '${s.error}')
          else
            Redup(t('Looking it up...', 'Mencari arti...')),
          Row(children: [
            Expanded(child: Tombol(t('Listen', 'Dengar'), () => app.ucap(kt))),
            const SizedBox(width: 10),
            Expanded(child: Tombol(t('Say it', 'Ucapkan'), () {
              tutup();
              bukaUcap(kt);
            })),
          ]),
          if (k != null && ada == null)
            Tombol(t('Save word', 'Simpan kata'), () {
              app.simpanKata(k);
              tutup();
            }, utama: true),
          if (ada != null)
            Tombol(t('Remove word', 'Hapus kata'), () {
              app.kata.remove(ada);
              app.tulis('kata', app.kata);
              app.segar();
              tutup();
            }, bahaya: true),
          Tombol(t('Close', 'Tutup'), tutup),
        ]);
      }));
}

/// Tulis dalam bahasa Indonesia, dapatkan bahasa Inggrisnya.
class CaraBilang extends StatefulWidget {
  const CaraBilang({super.key});
  @override
  State<CaraBilang> createState() => _CaraBilangState();
}

class _CaraBilangState extends State<CaraBilang> {
  final c = TextEditingController();
  (String, String)? h;
  bool tunggu = false;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _cari() async {
    if (c.text.trim().isEmpty || tunggu) return;
    setState(() => tunggu = true);
    try {
      h = await app.ai.bilang(c.text.trim());
    } on GalatAI catch (e) {
      app.pesan(galatTeks(e));
    }
    if (mounted) setState(() => tunggu = false);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(controller: c, minLines: 2, maxLines: 4, maxLength: 500, decoration: InputDecoration(hintText: t('Write it in Indonesian', 'Tulis dalam bahasa Indonesia'), counterText: '')),
        Tombol(tunggu ? t('Translating...', 'Menerjemahkan...') : t('Show me the English', 'Tampilkan bahasa Inggrisnya'), tunggu ? null : _cari),
        if (h != null) Kotak([Text(h!.$1, style: const TextStyle(fontSize: 20)), if (h!.$2.isNotEmpty) Redup(h!.$2)]),
        if (h != null) Tombol(t('Listen', 'Dengar'), () => app.ucap(h!.$1)),
      ]);
}

// ---------- Bunyi ----------
Map bunyiDari(String k) => (app.isi['bunyi'] as List).firstWhere((b) => b['k'] == k) as Map;
String frasa(String w) => 'The word is $w';

/// Enam soal satu bunyi. [telinga] = pilih kata yang diputar; selain itu ucapkan katanya.
class Sesi extends StatefulWidget {
  const Sesi(this.k, {super.key, required this.telinga, this.acak});
  final String k;
  final bool telinga;
  final Random? acak;
  @override
  State<Sesi> createState() => _SesiState();
}

class _SesiState extends State<Sesi> {
  late List<(String, String, List)> soal;
  int i = 0;
  final n = <double>[], salah = <String>[];
  String? h, terdengar;
  bool dinilai = false;

  @override
  void initState() {
    super.initState();
    _baru();
  }

  void _baru() {
    final r = widget.acak ?? Random(), p = [...bunyiDari(widget.k)['p'] as List]..shuffle(r);
    soal = [
      for (final (j, x) in p.take(6).indexed)
        // Ucapan: utamakan kata sasaran, sesekali pasangannya. Telinga: selalu acak.
        (widget.telinga ? r.nextBool() : j % 3 != 2) ? ('${x[0]}', '${x[1]}', x as List) : ('${x[1]}', '${x[0]}', x as List),
    ];
    i = 0;
    n.clear();
    salah.clear();
    h = null;
    dinilai = false;
    if (widget.telinga) WidgetsBinding.instance.addPostFrameCallback((_) => app.ucap(soal[0].$1, laju: .85));
  }

  void _nilai(double x) {
    if (dinilai) return; // mengulang tidak menaikkan skor
    dinilai = true;
    n.add(x);
    if (x < 1) salah.add(soal[i].$1);
    app.catatBunyi(widget.k, widget.telinga ? 'd' : 'u', x);
  }

  void _lanjut() {
    app.telinga.batal();
    app.diam();
    setState(() {
      i++;
      h = null;
      dinilai = false;
    });
    if (widget.telinga && i < soal.length) app.ucap(soal[i].$1, laju: .85);
  }

  void _rekam() {
    if (app.telinga.aktif) return app.telinga.cukup();
    final (w, l, _) = soal[i];
    app.telinga.mulai(otomatis: true, petunjuk: [frasa(w), frasa(l)], selesai: (r) {
      if (!mounted || r.batal) return;
      if (r.teks.isEmpty) return app.pesan(t('No words came through. Say the whole phrase at normal speed.', 'Tidak ada kata yang tertangkap. Ucapkan frasa lengkap dengan kecepatan biasa.'));
      setState(() {
        h = app.nilaiKata(w, l, r.alternatif);
        terdengar = r.teks;
        _nilai(h == 'tepat' ? 1 : h == 'hampir' ? .5 : 0);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = wr(context), b = bunyiDari(widget.k);
    if (i >= soal.length) {
      final s = (rerata(n) * 100).round();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$s%', style: judul(44, c: w.tinta)),
        Text(s >= 80 ? t('Strong round. Try another sound next.', 'Putaran yang bagus. Coba bunyi lain berikutnya.') : t('One more round will help. Listen to the pairs first.', 'Satu putaran lagi akan membantu. Dengarkan dulu pasangan katanya.')),
        if (salah.isNotEmpty) H(t('Words to repeat', 'Kata untuk diulang')),
        for (final x in salah) Baris(x, () => bukaUcap(frasa(x))),
        Tombol(t('Another round', 'Putaran lagi'), () => setState(_baru), utama: true),
        Tombol(t('Back to this sound', 'Kembali ke bunyi ini'), app.mundur),
      ]);
    }
    final (x, l, p) = soal[i];
    final kaki = Tombol(i + 1 < soal.length ? t('Next', 'Lanjut') : t('See result', 'Lihat hasil'), _lanjut, utama: h != null);
    if (widget.telinga) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Redup('${i + 1} / ${soal.length}'),
        Tombol(t('Play again', 'Putar lagi'), () => app.ucap(x, laju: .85)),
        Row(children: [
          for (final (j, q) in p.indexed) ...[
            if (j > 0) const SizedBox(width: 12),
            Expanded(child: Tombol('$q', h != null ? null : () => setState(() {
              h = '$q';
              _nilai(q == x ? 1 : 0);
            }), tinggi: 96, u: 24, warna: h == null ? null : q == x ? (w.benarMuda, w.benar) : q == h ? (w.salahMuda, w.salah) : null)),
          ],
        ]),
        if (h != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(h == x ? t('Correct', 'Benar') : t('It was "$x"', 'Yang diputar "$x"'), style: judul(23, w: FontWeight.w600, c: h == x ? w.benar : w.salah))),
        if (h != null) kaki,
      ]);
    }
    final (ket, warna) = switch (h) {
      'tepat' => (t('Clearly understood', 'Dipahami dengan jelas'), w.benar),
      'hampir' => (t('Close. Say it once more', 'Hampir. Ucapkan sekali lagi'), w.tinta),
      'tertukar' => (t('It sounded like "$l"', 'Terdengar seperti "$l"'), w.salah),
      _ => (t('Not recognised', 'Tidak dikenali'), w.salah),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Redup('${i + 1} / ${soal.length}'),
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(color: w.kartu, border: Border.all(color: w.garis), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Redup('The word is', u: 19),
          Text(x, style: judul(46, c: w.tinta)),
          Redup('${t('not', 'bukan')} $l', u: 17),
          Tombol(t('Listen', 'Dengar'), () => app.ucap(frasa(x)), penuh: false),
        ]),
      ),
      if (h != null) ...[
        Padding(padding: const EdgeInsets.only(top: 14), child: Text(ket, style: judul(23, w: FontWeight.w600, c: warna))),
        if (h != 'tepat') ...[Redup('${t('Your Mac heard:', 'Mac-mu mendengar:')} $terdengar'), Text(dua(b['d']))],
      ],
      Tombol(teksRekam(h != null), _rekam, utama: h == null && !app.telinga.aktif, bahaya: app.telinga.aktif),
      if (h != null) kaki else Tombol(t('Skip', 'Lewati'), _lanjut),
    ]);
  }
}
