import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ai.dart';
import 'alat.dart';
import 'app.dart';
import 'grafik.dart';
import 'kuti.dart';
import 'latihan.dart';

/// Rangka jendela: menu di kiri saat lebar, di bawah saat sempit.
class Rangka extends StatelessWidget {
  const Rangka({super.key});
  static List<(String, String, IconData)> get menu => [
        ('beranda', t('Speak', 'Bicara'), Icons.forum_outlined),
        ('latih', t('Practice', 'Latihan'), Icons.record_voice_over_outlined),
        ('kemajuan', t('Progress', 'Kemajuan'), Icons.show_chart),
        ('setelan', t('Settings', 'Setelan'), Icons.tune),
      ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final (n, arg) = app.kini;
          final w = wr(c), lebar = MediaQuery.sizeOf(c).width >= 760;
          final perdana = app.s['mulai'] != true, aktif = App.utama.contains(app.layar.first.$1) ? app.layar.first.$1 : '';
          final isi = Expanded(child: KeyedSubtree(key: ValueKey('$n ${identityHashCode(arg)} ${app.layar.length}'), child: n == 'obrol' && app.p != null ? const Obrol() : _Halaman(n, arg)));
          final gelapAtas = n == 'sambut' || w.gelap;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: gelapAtas ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: Scaffold(
            backgroundColor: n == 'obrol' ? w.kartu : null, // bilah atas dan bawah menyatu dengan area aman
            body: SafeArea(top: n != 'sambut', bottom: n != 'sambut' && (!App.utama.contains(n) || lebar), child: DefaultTextStyle.merge(
              style: Theme.of(c).textTheme.bodyMedium,
              child: Stack(children: [
                Row(children: [
                  if (lebar && !perdana)
                    Container(
                      width: 208,
                      color: Warna.malam,
                      padding: const EdgeInsets.fromLTRB(14, 30, 14, 18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(padding: const EdgeInsets.only(left: 8), child: Kuti(74, keadaan: app.wajah)),
                        const SizedBox(height: 26),
                        for (final (k, x, i) in menu)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: TextButton.icon(
                              onPressed: () => app.buka(k),
                              icon: Icon(i, size: 22),
                              label: SizedBox(width: double.infinity, child: Text(x)),
                              style: TextButton.styleFrom(
                                animationDuration: Duration.zero, alignment: Alignment.centerLeft, minimumSize: const Size(double.infinity, 48), padding: const EdgeInsets.symmetric(horizontal: 14),
                                foregroundColor: k == aktif ? Warna.diKuning : const Color(0xFFE3D9F5), backgroundColor: k == aktif ? Warna.kuning : null,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), textStyle: const TextStyle(fontFamily: 'Isi', fontSize: 16.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  Expanded(
                    child: Column(children: [
                      isi,
                      if (!lebar && App.utama.contains(n))
                        Container(
                          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(c).bottom),
                          decoration: BoxDecoration(color: w.kartu, border: Border(top: BorderSide(color: w.garis))),
                          child: Row(children: [
                            for (final (k, x, i) in menu)
                              Expanded(child: InkWell(onTap: () => app.buka(k), child: Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Column(children: [Icon(i, color: k == n ? w.tinta : w.redup), Text(x, style: TextStyle(fontSize: 13.5, color: k == n ? w.tinta : w.redup, fontWeight: k == n ? FontWeight.w700 : null))])))),
                          ]),
                        ),
                    ]),
                  ),
                ]),
                if (app.teksPesan != null)
                  Positioned(
                    left: lebar && !perdana ? 232 : 20,
                    right: 24,
                    bottom: lebar ? 24 : 100,
                    child: Center(
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 560),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(color: const Color(0xFF241539), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF54398A))),
                          child: Text(app.teksPesan!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ),
                  ),
              ]),
            )),
          ));
        },
      );
}

class _Halaman extends StatelessWidget {
  const _Halaman(this.n, this.arg);
  final String n;
  final Object? arg;
  @override
  Widget build(BuildContext context) {
    final (String?, Widget) x = switch (n) {
      'sambut' => (null, Sambut()),
      'cobaDulu' => (t('Say it out loud', 'Ucapkan keras-keras'), CobaDulu()),
      'siapkan' => (t('Make it yours', 'Sesuaikan untukmu'), Siapkan()),
      'kunci' => (t('Connect the free AI', 'Sambungkan AI gratis'), Kunci()),
      'topik' => (t('Conversation', 'Percakapan'), Topik()),
      'peran' => (t('Role-play', 'Bermain peran'), Peran()),
      'akademik' => (t('Academic', 'Akademik'), Akademik()),
      'bacaan' => (t('Read and talk', 'Baca lalu bahas'), Bacaan()),
      'teks' => ('${(arg! as Map)['j']}', Teks(arg! as Map)),
      'rangkum' => ('${(arg! as Map)['judul']}', Rangkum(arg! as Map)),
      'latih' => (null, Latih()),
      'bunyi' => (t('Sounds', 'Bunyi'), Bunyi()),
      'bunyi1' => ('${bunyiDari('$arg')['n']}', Bunyi1('$arg')),
      'ucapBunyi' => (t('Say the phrase', 'Ucapkan frasanya'), Sesi('$arg', telinga: false)),
      'telingaBunyi' => (t('Which word?', 'Kata yang mana?'), Sesi('$arg', telinga: true)),
      'ulas' => (t('Review', 'Ulasan'), Ulas()),
      'kemajuan' => (null, Kemajuan()),
      'setelan' => (null, Setelan()),
      'tentang' => (t('About', 'Tentang'), Tentang()),
      _ => (null, Beranda()),
    };
    if (n == 'sambut') return x.$2;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: MediaQuery.sizeOf(context).width < 500 ? const EdgeInsets.fromLTRB(20, 18, 20, 60) : const EdgeInsets.fromLTRB(28, 30, 28, 90),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: n == 'beranda' ? 860 : 680),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (x.$1 != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(children: [
                  IconButton(onPressed: app.mundur, icon: const Icon(Icons.arrow_back), tooltip: t('Back', 'Kembali')),
                  const SizedBox(width: 6),
                  Expanded(child: Semantics(header: true, child: Text(x.$1!, style: judul(31, c: wr(context).tinta)))),
                ]),
              ),
            x.$2,
          ]),
        ),
      ),
    );
  }
}

// ---------- Sambutan ----------
class Sambut extends StatefulWidget {
  const Sambut({super.key});
  @override
  State<Sambut> createState() => _SambutState();
}

class _SambutState extends State<Sambut> {
  static const contoh = [
    ('I ', 'am teaching since', 'have been teaching for', ' ten years.'),
    ('I ', 'very like', 'really like', ' this food.'),
    ('He ', 'explain me the problem', 'explained the problem to me', '.'),
  ];
  int i = 0, fase = 0;
  Timer? j;
  @override
  void initState() {
    super.initState();
    _jalan();
  }

  void _jalan() => j = Timer(Duration(milliseconds: [1800, 1300, 2700][fase]), () {
        setState(() {
          fase = (fase + 1) % 3;
          if (fase == 0) i = (i + 1) % contoh.length;
        });
        _jalan();
      });

  @override
  void dispose() {
    j?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (a, salah, benar, z) = contoh[i];
    final lebar = MediaQuery.sizeOf(context).width >= 860;
    final mulai = app.s['mulai'] == true;
    final pentas = Container(
      color: Warna.malam,
      padding: EdgeInsets.fromLTRB(30, 30 + MediaQuery.paddingOf(context).top, 30, 30),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Kuti(lebar ? 250 : 170, keadaan: const ['dengar', 'pikir', 'senang'][fase]),
        const SizedBox(height: 28),
        Container(
          constraints: const BoxConstraints(maxWidth: 380, minHeight: 92),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: a),
              fase < 2
                  ? TextSpan(text: salah, style: fase == 1 ? const TextStyle(decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.wavy, decorationColor: Color(0xFFC22A5B)) : null)
                  : TextSpan(text: benar, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0E4E35), backgroundColor: Color(0xFFBFEBD5))),
              TextSpan(text: z),
            ]),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, height: 1.5, color: Warna.diKuning),
          ),
        ),
      ]),
    );
    final ajak = Padding(
      padding: lebar ? const EdgeInsets.all(36) : EdgeInsets.fromLTRB(22, 22, 22, 22 + MediaQuery.paddingOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Pilih<String>(const [('en', 'English'), ('id', 'Indonesia')], (x) => app.s['bhs'] == x, (x) => app.setel({'bhs': x})),
        const SizedBox(height: 30),
        Text(t('Speak first.\nGet it right as you go.', 'Bicara dulu.\nBenarnya sambil jalan.'), style: judul(lebar ? 44 : 34, c: wr(context).tinta)),
        const SizedBox(height: 14),
        Text(t('Talk with Kuti in English, see what to fix, and say it better.', 'Mengobrol dengan Kuti dalam bahasa Inggris, lihat yang perlu diperbaiki, lalu ucapkan lebih baik.'), style: const TextStyle(fontSize: 19)),
        const SizedBox(height: 14),
        Tombol(t('Try one sentence', 'Coba satu kalimat'), () => app.buka('cobaDulu'), utama: true),
        Tombol(mulai ? t('Go to my lessons', 'Ke pelajaranku') : t('Set up my lessons', 'Siapkan pelajaranku'), () => app.buka(mulai ? 'beranda' : 'siapkan')),
        const SizedBox(height: 26),
        Redup(t('Practise interviews, conference questions and your thesis defense. Mistakes are explained in Indonesian. No subscription.', 'Berlatih wawancara, tanya jawab konferensi, dan sidang. Kesalahan dijelaskan dalam bahasa Indonesia. Tanpa langganan.'), u: 16),
      ]),
    );
    return lebar
        ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: pentas), Expanded(child: Center(child: SingleChildScrollView(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: ajak))))])
        : SingleChildScrollView(child: Column(children: [SizedBox(width: double.infinity, child: pentas), ajak]));
  }
}

class CobaDulu extends StatelessWidget {
  const CobaDulu({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Kuti(150, keadaan: app.wajah)),
        const SizedBox(height: 20),
        const LatihUcap('Nice to meet you. I want to speak English with confidence.'),
        Tombol(app.s['mulai'] == true ? t('Go to my lessons', 'Ke pelajaranku') : t('Continue', 'Lanjut'), () => app.buka(app.s['mulai'] == true ? 'beranda' : 'siapkan')),
        const SizedBox(height: 14),
        Redup(t('No AI account needed here. The first time, your Mac asks to allow the microphone and speech recognition.', 'Di sini tidak perlu akun AI. Saat pertama, Mac akan meminta izin mikrofon dan pengenal ucapan.')),
      ]);
}

List<Widget> _pilihanAwal() => [
      Label(t('Level', 'Level')),
      setelan<String>('level', [for (final l in app.isi['level'] as List) ('${l[0]}', '${l[0]} ${t('${l[1]}', '${l[2]}')}')]),
      Label(t('Accent', 'Aksen')),
      Pilih<String>([('en-US', t('American', 'Amerika')), ('en-GB', t('British', 'Inggris (UK)'))], (x) => app.s['aksen'] == x, (x) => app.setel({'aksen': x, 'suara': ''})),
      Label(t('Explain mistakes in', 'Jelaskan kesalahan dalam')),
      setelan<String>('jelas', const [('id', 'Indonesia'), ('en', 'English')]),
    ];

class Siapkan extends StatelessWidget {
  const Siapkan({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [..._pilihanAwal(), const SizedBox(height: 16), Tombol(t('Next: connect the free AI', 'Lanjut: sambungkan AI gratis'), () => app.buka('kunci'), utama: true)]);
}

class Kunci extends StatefulWidget {
  const Kunci({super.key});
  @override
  State<Kunci> createState() => _KunciState();
}

class _KunciState extends State<Kunci> {
  final c = TextEditingController();
  bool ganti = false;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final k = c.text.replaceAll(RegExp(r'\s'), ''), py = app.s['penyedia'] as String;
    if (k.isEmpty) return app.pesan(t('Paste the key first.', 'Tempel kuncinya dulu.'));
    if (!await app.pasangKunci(py, k)) return;
    c.clear();
    ganti = false;
    await app.sesudahSambung(await app.sambung());
  }

  @override
  Widget build(BuildContext context) {
    final py = app.s['penyedia'], rt = py == 'openrouter', k = app.kunci[py] ?? '', ada = k.isNotEmpty && !ganti;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Label(t('Provider', 'Penyedia')),
      Pilih<String>([('openrouter', t('Automatic', 'Otomatis')), ('groq', 'Groq'), ('gemini', 'Gemini')], (x) => py == x, (x) {
        ganti = false;
        app.gantiPenyedia(x);
      }),
      if (ada) ...[
        Kotak([Text(t('Your key is saved', 'Kuncimu sudah tersimpan'), style: judul(20, w: FontWeight.w600, c: wr(context).tinta)), Text(t('Ends in ${k.substring(k.length > 4 ? k.length - 4 : 0)}. You do not need to enter it again.', 'Berakhiran ${k.substring(k.length > 4 ? k.length - 4 : 0)}. Tidak perlu dimasukkan lagi.'))]),
        Tombol(app.menguji ? t('Testing...', 'Menguji...') : t('Test the connection', 'Uji sambungan'), app.menguji ? null : () async => app.sesudahSambung(await app.sambung()), utama: true),
        Tombol(rt ? t('Sign in again', 'Masuk ulang') : t('Use a different key', 'Pakai kunci lain'), () => setState(() => ganti = true)),
      ] else if (rt && app.masuk != null) ...[
        Kotak([Text(t('Waiting for you in the browser', 'Menunggu persetujuanmu di browser'), style: judul(20, w: FontWeight.w600, c: wr(context).tinta)), Text(t('Sign in and approve PY-Speak. This window continues by itself.', 'Masuk dan setujui PY-Speak. Jendela ini akan lanjut sendiri.'))]),
        Tombol(t('Cancel', 'Batal'), app.batalMasuk),
      ] else if (rt) ...[
        const SizedBox(height: 18),
        Text(t('No key to copy. Sign in to OpenRouter, or create a free account there, and approve PY-Speak. The key is made and installed for you.', 'Tidak perlu menyalin kunci. Masuk ke OpenRouter, atau buat akun gratis di sana, lalu setujui PY-Speak. Kuncinya dibuat dan dipasang otomatis.')),
        Tombol(app.menguji ? t('Testing...', 'Menguji...') : t('Sign in and connect', 'Masuk dan sambungkan'), app.menguji ? null : () {
          ganti = false;
          app.masukOtomatis();
        }, utama: true),
      ] else ...[
        Label(t('1. Create a key and copy it', '1. Buat kunci lalu salin')),
        Tombol(py == 'gemini' ? t('Open Google AI Studio', 'Buka Google AI Studio') : t('Open Groq Console', 'Buka Groq Console'), () => app.mesin.buka(py == 'gemini' ? 'https://aistudio.google.com/apikey' : 'https://console.groq.com/keys')),
        Label(t('2. Paste it here, once', '2. Tempel di sini, cukup sekali')),
        TextField(controller: c, obscureText: true, autocorrect: false, enableSuggestions: false, onSubmitted: (_) => _simpan()),
        Tombol(app.menguji ? t('Testing...', 'Menguji...') : t('Save and test', 'Simpan dan uji'), app.menguji ? null : _simpan, utama: true),
      ],
      const SizedBox(height: 20),
      Redup(switch (py) {
        'gemini' => t('On the free tier, Google may use what you send to improve its products. Do not share secrets or unpublished research.', 'Pada paket gratis, Google dapat memakai yang kamu kirim untuk mengembangkan produknya. Jangan kirim rahasia atau riset yang belum terbit.'),
        'groq' => t('Your conversation is sent to Groq. Read its data policy before sharing anything private.', 'Percakapanmu dikirim ke Groq. Baca kebijakan datanya sebelum membagikan hal pribadi.'),
        _ => t('OpenRouter allows 50 free requests a day, about three 12-answer lessons. Some free models may use your text for training, so do not share secrets or unpublished research.', 'OpenRouter memberi 50 permintaan gratis sehari, sekitar tiga pelajaran 12 jawaban. Sebagian model gratis dapat memakai teksmu untuk pelatihan, jadi jangan kirim rahasia atau riset yang belum terbit.'),
      }),
      Redup(t('The key is stored in your Mac\'s Keychain.', 'Kunci disimpan di Keychain Mac-mu.')),
      if (app.s['mulai'] != true)
        Tombol(t('Do this later', 'Nanti saja'), () {
          app.setel({'mulai': true});
          app.buka('beranda');
        }),
    ]);
  }
}

// ---------- Beranda ----------
class Beranda extends StatelessWidget {
  const Beranda({super.key});
  @override
  Widget build(BuildContext context) {
    final w = wr(context), kini = DateTime.now(), hari = app.stat['hari'] as Map, sudah = hari[tgl(kini)] != null, j = kini.hour, s0 = senin(kini);
    final sapa = j < 11 ? t('Good morning', 'Selamat pagi') : j < 15 ? t('Good afternoon', 'Selamat siang') : j < 18 ? t('Good afternoon', 'Selamat sore') : t('Good evening', 'Selamat malam');
    final kal = app.isi['kalimat'] as List, k = '${kal[kini.difference(DateTime(2026)).inDays.abs() % kal.length]}';
    final p = app.p;
    final ubin = <(IconData, String, String, VoidCallback, Color, Color)>[
      (Icons.forum, t('Conversation', 'Percakapan'), t('Pick a topic', 'Pilih topik'), () => app.buka('topik'), const Color(0xFFFFEBC0), const Color(0xFF443315)),
      (Icons.theater_comedy, t('Role-play', 'Bermain peran'), t('Interview, airport', 'Wawancara, bandara'), () => app.buka('peran'), const Color(0xFFFBDCE6), const Color(0xFF48203A)),
      (Icons.auto_stories, t('Read and talk', 'Baca lalu bahas'), t('Text, then discuss', 'Teks, lalu diskusi'), () => app.buka('bacaan'), const Color(0xFFD5EFE2), const Color(0xFF1D3B35)),
      (Icons.school, t('Academic', 'Akademik'), t('Defense, Q&A', 'Sidang, tanya jawab'), () => app.buka('akademik'), const Color(0xFFE1D7F5), const Color(0xFF382950)),
      (Icons.hearing, t('Sounds', 'Bunyi'), 'th, v, f, -ed', () => app.buka('bunyi'), const Color(0xFFE1D7F5), const Color(0xFF382950)),
      (Icons.graphic_eq, t('Free talk', 'Mengobrol bebas'), t('No topic, no end', 'Tanpa topik dan batas'), () => app.mulaiPelajaran({'jenis': 'bebas', 'judul': 'Free talk'}), const Color(0xFFFFEBC0), const Color(0xFF443315)),
    ];
    return LayoutBuilder(builder: (c, b) {
      final kolom = b.maxWidth > 640 ? 3 : 2;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Redup(sapa, u: 17), Text(sudah ? t('You showed up today. One more?', 'Hari ini sudah latihan. Sekali lagi?') : t('What shall we talk about?', 'Mau mengobrol tentang apa?'), style: judul(34, c: w.tinta))])),
          if (b.maxWidth < 560) Kuti(84, keadaan: app.wajah),
        ]),
        const SizedBox(height: 20),
        Semantics(
          label: t('${app.rentetan} day streak', 'Rentetan ${app.rentetan} hari'),
          child: Row(children: [
            for (var i = 0; i < 7; i++)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Builder(builder: (_) {
                  final d = DateTime(s0.year, s0.month, s0.day + i), ini = tgl(d) == tgl(kini);
                  return Column(children: [
                    Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, color: hari[tgl(d)] != null ? Warna.kuning : w.unguMuda, border: ini ? Border.all(color: w.tinta, width: 2) : null)),
                    const SizedBox(height: 4),
                    Text((app.s['bhs'] == 'id' ? 'SSRKJSM' : 'MTWTFSS')[i], style: TextStyle(fontSize: 14, color: ini ? w.tinta : w.redup, fontWeight: ini ? FontWeight.w700 : null)),
                  ]);
                }),
              ),
          ]),
        ),
        if (app.adaBaru != null)
          Kotak(warna: w.unguMuda, [
            Text('${t('Update available', 'Ada pembaruan')}: ${app.adaBaru!.$1}', style: const TextStyle(fontWeight: FontWeight.w700)),
            Row(children: [
              Tombol(t('Open the download page', 'Buka halaman unduhan'), () => app.mesin.buka(app.adaBaru!.$2), utama: true, penuh: false),
              const SizedBox(width: 10),
              Tombol(t('Skip', 'Lewati'), () {
                app.baru['lewati'] = app.adaBaru!.$1;
                app.tulis('baru', app.baru);
                app.adaBaru = null;
                app.segar();
              }, penuh: false),
            ]),
          ]),
        if (p != null) Tombol('${t('Continue', 'Lanjutkan')}: ${p['judul']}', app.lanjutkan, utama: true),
        if (app.s['model'] == '')
          Kotak(warna: w.unguMuda, [Text(t('Lessons need a free AI connection, once. Sounds and today\'s sentence work without it.', 'Pelajaran butuh sambungan AI gratis, cukup sekali. Latihan bunyi dan kalimat hari ini bisa tanpa itu.')), Tombol(t('Connect the free AI', 'Sambungkan AI gratis'), () => app.buka('kunci'), utama: p == null, penuh: false)]),
        const SizedBox(height: 26),
        Redup(t('Today\'s sentence', 'Kalimat hari ini')),
        Row(children: [Expanded(child: Text(k, style: judul(24, w: FontWeight.w600, c: w.tinta))), const SizedBox(width: 16), Tombol(t('Say it', 'Ucapkan'), () => bukaUcap(k), penuh: false)]),
        const SizedBox(height: 26),
        for (var r = 0; r < ubin.length; r += kolom)
          Padding(padding: const EdgeInsets.only(bottom: 14), child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
          for (final (i, a, d, f, l1, l2) in ubin.skip(r).take(kolom))
            Expanded(
              child: Material(
                color: w.gelap ? l2 : l1,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: f,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(i, size: 38, color: w.gelap ? const Color(0xFFD9CDEF) : Warna.malam), const SizedBox(height: 26), Text(a, style: judul(20, w: FontWeight.w600, c: w.tinta)), Redup(d)]),
                  ),
                ),
              ),
            ),
        ]))),
      ]);
    });
  }
}

/// Isian satu baris dengan tombol mulai.
class _Isi extends StatefulWidget {
  const _Isi(this.label, this.tombol, this.f, {this.baris = 1, this.maks = 160});
  final String label, tombol;
  final FutureOr<void> Function(String) f;
  final int baris, maks;
  @override
  State<_Isi> createState() => _IsiState();
}

class _IsiState extends State<_Isi> {
  final c = TextEditingController();
  bool tunggu = false;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _f() async {
    if (c.text.trim().isEmpty) return app.pesan(t('Fill this in first.', 'Isi dulu bagian ini.'));
    setState(() => tunggu = true);
    await widget.f(c.text.trim());
    if (mounted) setState(() => tunggu = false);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Label(widget.label),
        TextField(controller: c, minLines: widget.baris, maxLines: widget.baris == 1 ? 1 : 8, maxLength: widget.maks, decoration: const InputDecoration(counterText: ''), onSubmitted: (_) => _f()),
        Tombol(tunggu ? t('One moment...', 'Sebentar...') : widget.tombol, tunggu ? null : _f, utama: true),
      ]);
}

class Topik extends StatelessWidget {
  const Topik({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Isi(t('Your own topic', 'Topikmu sendiri'), t('Start', 'Mulai'), (x) => app.mulaiPelajaran({'jenis': 'klasik', 'judul': x})),
        H(t('Or pick one', 'Atau pilih satu')),
        for (final x in app.isi['topik'] as List) Baris(dua(x), () => app.mulaiPelajaran({'jenis': 'klasik', 'judul': x[0]})),
      ]);
}

class Peran extends StatelessWidget {
  const Peran({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final x in app.isi['peran'] as List) Baris(dua(x['j']), () => app.mulaiPelajaran({'jenis': 'peran', 'judul': dua(x['j']), 'situasi': x['s'], 'aku': x['a'], 'guru': x['g']})),
        H(t('Your own scene', 'Adeganmu sendiri')),
        _Isi(t('Describe the situation, who you are, and who Kuti plays', 'Jelaskan situasinya, siapa kamu, dan Kuti sebagai siapa'), t('Start scene', 'Mulai adegan'),
            (x) => app.mulaiPelajaran({'jenis': 'peran', 'judul': x.length > 40 ? x.substring(0, 40) : x, 'situasi': x, 'aku': 'the person described as the learner', 'guru': 'the other person in the situation'}), baris: 3, maks: 600),
      ]);
}

class Akademik extends StatefulWidget {
  const Akademik({super.key});
  @override
  State<Akademik> createState() => _AkademikState();
}

class _AkademikState extends State<Akademik> {
  late final c = TextEditingController(text: '${app.s['riset']}');
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Label(t('About your research (optional)', 'Tentang risetmu (opsional)'), kecil: t('A title and a few sentences make the questions sharper. This text is sent to the AI provider, so leave out unpublished or restricted details.', 'Judul dan beberapa kalimat membuat pertanyaan lebih tajam. Teks ini dikirim ke penyedia AI, jadi jangan masukkan rincian yang belum terbit atau terbatas.')),
        TextField(controller: c, minLines: 4, maxLines: 10, maxLength: 3000, decoration: const InputDecoration(counterText: '')),
        H(t('Choose a session', 'Pilih sesi')),
        for (final x in app.isi['akademik'] as List)
          Baris(dua(x['j']), () {
            app.setel({'riset': c.text.trim()});
            app.mulaiPelajaran({'jenis': 'akademik', 'judul': dua(x['j']), 'situasi': x['s'], 'aku': x['a'], 'guru': x['g'], 'riset': c.text.trim()});
          }, kecil: dua(x['d'])),
      ]);
}

class Bacaan extends StatelessWidget {
  const Bacaan({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final x in app.isi['bacaan'] as List) Baris('${x['j']}', () => app.buka('teks', x)),
        _Isi(t('A new text about', 'Teks baru tentang'), t('Write one for me', 'Buatkan'), (x) async {
          try {
            final a = await app.ai.artikel(x);
            if (app.kini.$1 == 'bacaan') app.buka('teks', a);
          } on GalatAI catch (e) {
            app.pesan(galatTeks(e));
          }
        }, maks: 120),
        const SizedBox(height: 8),
        Redup(t('Written by AI for language practice. Do not rely on it for facts.', 'Ditulis AI untuk latihan bahasa. Jangan dijadikan sumber fakta.')),
        _Isi(t('Or paste your own text', 'Atau tempel teksmu sendiri'), t('Use this text', 'Pakai teks ini'), (x) => app.buka('teks', {'j': '${x.split(RegExp(r'\s+')).take(6).join(' ')}...', 't': x}), baris: 5, maks: 6000),
      ]);
}

class Teks extends StatelessWidget {
  const Teks(this.b, {super.key});
  final Map b;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final x in '${b['t']}'.split(RegExp(r'\n+'))) Padding(padding: const EdgeInsets.only(bottom: 14), child: KataTeks(x, bukaKata, u: 20)),
        Redup(t('Click a word for its meaning.', 'Klik kata untuk melihat artinya.')),
        Tombol(app.sedangUcap ? t('Stop', 'Berhenti') : t('Read it to me', 'Bacakan'), () {
          if (app.sedangUcap) {
            app.diam();
            app.segar();
          } else {
            app.ucap('${b['t']}');
          }
        }),
        Tombol(t('Talk about it', 'Bahas sekarang'), () => app.mulaiPelajaran({'jenis': 'baca', 'judul': b['j'], 'bacaan': '${b['t']}'}), utama: true),
      ]);
}

// ---------- Obrolan ----------
class Obrol extends StatefulWidget {
  const Obrol({super.key});
  @override
  State<Obrol> createState() => _ObrolState();
}

class _ObrolState extends State<Obrol> {
  final g = ScrollController(), c = TextEditingController(), arti = <int>{}, buka = <int>{};
  int _n = -1;
  bool _ketik = false;

  @override
  void dispose() {
    g.dispose();
    c.dispose();
    super.dispose();
  }

  void _bawah() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (g.hasClients) g.animateTo(g.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });

  void _kirim() {
    app.kirimSaya(c.text);
    c.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = app.p!, l = p['pesan'] as List, w = wr(context), d = app.telinga;
    final n = l.length * 2 + (app.sibuk ? 1 : 0) + (app.galat != null ? 100 : 0);
    if (n != _n) {
      _n = n;
      _bawah();
    }
    if (app.mengetik && !_ketik && app.draf.isNotEmpty) c.text = app.draf;
    _ketik = app.mengetik;
    final batas = p['batas'] as int;
    return CallbackShortcuts(
      bindings: {if (!app.mengetik) const SingleActivator(LogicalKeyboardKey.space): app.dengarkan},
      child: Focus(
        autofocus: true,
        child: Column(children: [
          Container(
            decoration: BoxDecoration(color: w.kartu, border: Border(bottom: BorderSide(color: w.garis))),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(children: [
              IconButton(onPressed: app.mundur, icon: const Icon(Icons.arrow_back), tooltip: t('Back', 'Kembali')),
              const SizedBox(width: 6),
              Expanded(child: Text('${p['judul']}', style: judul(19, w: FontWeight.w600, c: w.tinta), overflow: TextOverflow.ellipsis)),
              if (batas > 0) Redup('${p['n']} / $batas'),
              const SizedBox(width: 12),
              TextButton(onPressed: app.sibuk ? null : _akhiri, child: Text(t('Finish', 'Selesai'))),
              TextButton(onPressed: _buang, style: TextButton.styleFrom(foregroundColor: w.salah), child: Text(t('Discard', 'Buang'))),
            ]),
          ),
          if (batas > 0) LinearProgressIndicator(value: ((p['n'] as int) / batas).clamp(0, 1).toDouble(), color: Warna.kuning, backgroundColor: w.garis, minHeight: 4),
          Expanded(
            child: ColoredBox(color: w.latar, child: ListView(controller: g, padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24), children: [
              for (final (i, m) in l.indexed) _tengah(m['r'] == 'guru' ? _guru(i, m as Map, i == l.length - 1) : _saya(m as Map)),
              if (app.sibuk) _tengah(Row(children: [const Kuti(44, keadaan: 'pikir'), const SizedBox(width: 14), Redup(t('Thinking...', 'Berpikir...'), u: 17)])),
              if (app.galat != null)
                _tengah(Kotak(warna: w.salahMuda, [Text(galatTeks(app.galat!)), Tombol(t('Try again', 'Coba lagi'), app.balas, utama: true, penuh: false), Tombol(t('AI settings', 'Setelan AI'), () => app.buka('kunci'), penuh: false)])),
              if (app.habis && !app.sibuk && app.galat == null)
                _tengah(Column(children: [
                  Tombol(t('Finish and see my takeaway', 'Selesai dan lihat intinya'), _akhiri, utama: true),
                  Tombol(t('Keep talking', 'Lanjut mengobrol'), () {
                    p['batas'] = batas + 6;
                    app.tulis('jalan', p);
                    app.segar();
                  }),
                ])),
            ])),
          ),
          Container(
            decoration: BoxDecoration(color: w.kartu, border: Border(top: BorderSide(color: w.garis))),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: app.mengetik
                    ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Expanded(child: TextField(controller: c, autofocus: true, minLines: 1, maxLines: 5, maxLength: 1500, textInputAction: TextInputAction.send, keyboardType: TextInputType.text, decoration: InputDecoration(counterText: '', hintText: t('Your answer', 'Jawabanmu')), onSubmitted: (_) => _kirim())),
                        const SizedBox(width: 10),
                        Tombol(t('Send', 'Kirim'), app.giliranku ? _kirim : null, utama: true, penuh: false),
                        const SizedBox(width: 6),
                        IconButton(onPressed: () => app.ketik(false), icon: const Icon(Icons.mic_none), tooltip: t('Speak instead', 'Pakai suara'), constraints: const BoxConstraints(minWidth: 48, minHeight: 50)),
                      ])
                    : Column(children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 28, maxHeight: 110),
                          child: SingleChildScrollView(
                            reverse: true,
                            child: Text(
                              d.aktif ? (d.teks.isNotEmpty ? d.teks : d.siap ? t('Listening...', 'Mendengarkan...') : t('Wait...', 'Tunggu...')) : !app.giliranku ? '' : diHP ? (app.s['bebas'] == true ? t('Hands-free is on. Tap to start.', 'Mode bebas tangan aktif. Ketuk untuk mulai.') : t('Tap, speak, tap again when done', 'Ketuk, bicara, ketuk lagi bila selesai')) : app.s['bebas'] == true ? t('Hands-free is on. Press Space to start.', 'Mode bebas tangan aktif. Tekan Spasi untuk mulai.') : t('Press Space, speak, press Space again when done', 'Tekan Spasi, bicara, tekan Spasi lagi bila selesai'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: d.teks.isNotEmpty && d.aktif ? w.tinta : w.redup),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(child: Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _bantu, child: Text(t('Help me answer', 'Bantu jawab'))))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 90),
                              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Warna.kuning.withValues(alpha: .35), spreadRadius: d.keras * 16)]),
                              child: IconButton.filled(
                                onPressed: app.giliranku ? app.dengarkan : null,
                                tooltip: d.aktif ? t('Done', 'Selesai') : t('Speak', 'Bicara'),
                                icon: Icon(d.aktif ? Icons.check : Icons.mic_none, size: 34),
                                style: IconButton.styleFrom(fixedSize: const Size(74, 74), backgroundColor: d.aktif ? w.salah : Warna.kuning, foregroundColor: d.aktif ? w.latar : Warna.diKuning, disabledBackgroundColor: w.unguMuda),
                              ),
                            ),
                          ),
                          Expanded(child: Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => app.ketik(true), child: Text(t('Type', 'Ketik'))))),
                        ]),
                      ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _tengah(Widget x) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Padding(padding: const EdgeInsets.only(bottom: 22), child: SizedBox(width: double.infinity, child: x))));

  Widget _guru(int i, Map m, bool akhir) {
    final samar = app.s['tutup'] == true && !buka.contains(i), teks = KataTeks('${m['t']}', samar ? (_, _) {} : bukaKata, u: 19);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Kuti(44, keadaan: akhir ? app.wajah : ''),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          samar ? ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6), child: ExcludeSemantics(child: teks)) : teks,
          if (arti.contains(i) && m['arti'] != '') Redup('${m['arti']}', u: 17),
          Wrap(children: [
            TextButton(onPressed: () => app.ucap('${m['t']}'), child: Text(t('Listen again', 'Dengar lagi'))),
            TextButton(onPressed: () => app.ucap('${m['t']}', laju: .7), child: Text(t('Slower', 'Pelan'))),
            TextButton(
                onPressed: () => setState(() => samar ? buka.add(i) : arti.contains(i) ? arti.remove(i) : arti.add(i)),
                child: Text(samar ? t('Show text', 'Lihat teks') : arti.contains(i) ? t('Hide translation', 'Tutup arti') : t('Translate', 'Terjemah'))),
          ]),
        ]),
      ),
    ]);
  }

  Widget _saya(Map m) {
    final w = wr(context), k = (m['koreksi'] as List?) ?? const [], teks = '${m['t']}';
    final ada = k.isNotEmpty || (m['alami'] ?? '') != '' || (m['tip'] ?? '') != '';
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        decoration: BoxDecoration(color: w.unguMuda, borderRadius: const BorderRadius.all(Radius.circular(20)).copyWith(bottomRight: const Radius.circular(4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(TextSpan(children: garisi(teks, k, TextStyle(decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.wavy, decorationColor: w.salah))), style: const TextStyle(fontSize: 19, height: 1.6)),
          if (m['dinilai'] == true)
            ada
                ? TextButton(
                    onPressed: () => _koreksi(m),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: k.isEmpty ? w.benar : w.salah, textStyle: const TextStyle(fontFamily: 'Isi', fontWeight: FontWeight.w700, fontSize: 15.5)),
                    child: Text(k.isNotEmpty ? t(k.length == 1 ? 'See 1 fix' : 'See ${k.length} fixes', 'Lihat ${k.length} perbaikan') : (m['tip'] ?? '') != '' ? t('No mistakes. See the tip', 'Tanpa kesalahan. Lihat saran') : t('Correct. See a more natural way', 'Benar. Lihat versi lebih alami')))
                : Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(t('No mistakes', 'Tanpa kesalahan'), style: TextStyle(color: w.benar, fontWeight: FontWeight.w700, fontSize: 15.5))),
        ]),
      ),
    );
  }

  void _koreksi(Map m) => dialog((c) {
        final w = wr(c), k = m['koreksi'] as List, a = '${m['alami'] ?? ''}', tip = '${m['tip'] ?? ''}';
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          H(k.isNotEmpty ? t('What to fix', 'Yang perlu diperbaiki') : t('Your answer', 'Jawabanmu'), atas: 0),
          for (final x in k)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${x['salah']}', style: TextStyle(color: w.salah, decoration: TextDecoration.lineThrough, decorationColor: w.salah)),
                Text('${x['benar']}', style: TextStyle(color: w.benar, fontWeight: FontWeight.w700)),
                Text('${x['alasan']}'),
              ]),
            ),
          if (a.isNotEmpty)
            Kotak([
              Text(t('More natural', 'Lebih alami'), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(a),
              Row(children: [
                Tombol(t('Listen', 'Dengar'), () => app.ucap(a), penuh: false),
                const SizedBox(width: 10),
                Tombol(t('Say it', 'Ucapkan'), () {
                  tutup();
                  bukaUcap(a);
                }, penuh: false),
              ]),
            ]),
          if (tip.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: Text(tip)),
          const SizedBox(height: 12),
          Redup(t('If a word is not what you said, the Mac misheard you.', 'Bila ada kata yang bukan ucapanmu, Mac salah dengar.')),
          Tombol(t('Close', 'Tutup'), tutup),
        ]);
      });

  void _bantu() {
    final g = (app.p!['pesan'] as List).lastWhere((m) => m['r'] == 'guru', orElse: () => const {'saran': ''}), s = '${g['saran'] ?? ''}';
    dialog((c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          H(t('Help me answer', 'Bantu jawab'), atas: 0),
          if (s.isNotEmpty) ...[Text(s, style: const TextStyle(fontSize: 19)), Tombol(t('Listen', 'Dengar'), () => app.ucap(s), penuh: false), Redup(t('Change it to fit you, then say it aloud.', 'Sesuaikan dengan dirimu, lalu ucapkan.')), const SizedBox(height: 18)],
          const CaraBilang(),
          Tombol(t('Close', 'Tutup'), tutup),
        ]));
  }

  void _buang() => dialog((c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        H(t('Discard this lesson?', 'Buang pelajaran ini?'), atas: 0),
        Text(t('It will not count towards your progress.', 'Pelajaran ini tidak masuk ke kemajuanmu.')),
        Tombol(t('Discard', 'Buang'), () {
          tutup();
          app.buang();
        }, bahaya: true),
        Tombol(t('Keep it', 'Jangan dibuang'), tutup),
      ]));

  Future<void> _akhiri() async {
    final e = await app.akhiri();
    if (e == null || !mounted) return;
    await dialog((c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          H(t('The takeaway is not ready', 'Intinya belum siap'), atas: 0),
          Text(galatTeks(e)),
          Tombol(t('Try again', 'Coba lagi'), () {
            tutup();
            _akhiri();
          }, utama: true),
          Tombol(t('Finish without it', 'Selesai tanpa itu'), () {
            tutup();
            app.akhiri(tanpa: true);
          }),
        ]));
  }
}

/// Garis bawahi bagian yang salah tanpa mengubah teksnya.
List<TextSpan> garisi(String x, List kor, TextStyle gaya) {
  final r = <(int, int)>[];
  for (final k in kor) {
    final kata = RegExp(r'[\p{L}\p{N}]+', unicode: true).allMatches('${k['salah']}').map((m) => RegExp.escape(m[0]!)).toList();
    if (kata.isEmpty) continue;
    final re = RegExp('(?<![\\p{L}\\p{N}])${kata.join('[^\\p{L}\\p{N}]+')}(?![\\p{L}\\p{N}])', unicode: true, caseSensitive: false);
    for (final m in re.allMatches(x)) {
      if (!r.any((q) => m.start < q.$2 && m.end > q.$1)) {
        r.add((m.start, m.end));
        break;
      }
    }
  }
  r.sort((a, b) => a.$1.compareTo(b.$1));
  final l = <TextSpan>[];
  var n = 0;
  for (final (a, b) in r) {
    l
      ..add(TextSpan(text: x.substring(n, a)))
      ..add(TextSpan(text: x.substring(a, b), style: gaya));
    n = b;
  }
  return l..add(TextSpan(text: x.substring(n)));
}

class _Angka extends StatelessWidget {
  const _Angka(this.l);
  final List<(String, String)> l;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: wr(context).garis))),
        child: Row(children: [for (final (a, b) in l) Expanded(child: Column(children: [Text(a, style: judul(30, c: wr(context).tinta).copyWith(fontFeatures: const [FontFeature.tabularFigures()])), Redup(b)]))]),
      );
}

class Rangkum extends StatefulWidget {
  const Rangkum(this.p, {super.key});
  final Map p;
  @override
  State<Rangkum> createState() => _RangkumState();
}

class _RangkumState extends State<Rangkum> {
  int? pilih;
  @override
  Widget build(BuildContext context) {
    final p = widget.p, w = wr(context), u = ukur(p);
    final (g, f) = nilai(u);
    final i = p['inti'] as Map?, soal = i?['soal'] as Map?;
    final ada = app.inti.any((x) => x['id'] == p['id']);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Redup('${p['tgl']}'),
      _Angka([('${g ?? '-'}', t('grammar', 'tata bahasa')), ('${f ?? '-'}', t('fluency', 'kelancaran')), ('${u.kata}', t('words said', 'kata diucapkan')), ('${u.kor}', t('fixes', 'perbaikan'))]),
      Redup(t('Scores are out of 100 and only practice estimates, not a CEFR or test score. Grammar needs 30 words; fluency needs longer spoken answers.', 'Skor dari 100 dan hanya perkiraan latihan, bukan nilai CEFR atau tes resmi. Tata bahasa butuh 30 kata; kelancaran butuh jawaban lisan yang lebih panjang.')),
      if (i != null) ...[
        if (i['puji'] != '') Padding(padding: const EdgeInsets.only(top: 18), child: Text('${i['puji']}')),
        Kotak([
          Text('${i['judul']}', style: judul(21, w: FontWeight.w600, c: w.tinta)),
          const SizedBox(height: 6),
          Text('${i['aturan']}'),
          for (final c in i['contoh'] as List) ...[
            const SizedBox(height: 10),
            if (c['salah'] != '') Text('${c['salah']}', style: TextStyle(color: w.redup, decoration: TextDecoration.lineThrough)),
            Text('${c['benar']}', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ]),
        Tombol(ada ? t('Saved', 'Tersimpan') : t('Save this takeaway', 'Simpan inti ini'), ada ? null : () {
          app.inti.insert(0, {'id': p['id'], 'judul': i['judul'], 'aturan': i['aturan']});
          app.tulis('inti', app.inti);
          app.segar();
        }),
        if (soal != null) ...[
          H(t('Try it', 'Coba')),
          Text('${soal['t']}', style: const TextStyle(fontSize: 19)),
          Pilih<int>([for (final (n, x) in (soal['pilihan'] as List).indexed) (n, '$x')], (n) => pilih == n, (n) => setState(() => pilih = n)),
          if (pilih != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(pilih == soal['jawab'] ? t('Correct', 'Benar') : t('Not yet. Try another.', 'Belum tepat. Coba yang lain.'), style: TextStyle(fontWeight: FontWeight.w700, color: pilih == soal['jawab'] ? w.benar : w.salah))),
        ],
        if (i['ucap'] != '') ...[H(t('Say it aloud', 'Ucapkan')), Text('${i['ucap']}', style: const TextStyle(fontSize: 19)), Tombol(t('Practise this sentence', 'Latih kalimat ini'), () => bukaUcap('${i['ucap']}'), utama: true)],
      ],
      H(t('All your answers', 'Semua jawabanmu')),
      for (final m in p['pesan'] as List)
        if (m['r'] == 'saya')
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: w.garis))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m['t']}'),
              for (final k in (m['koreksi'] as List? ?? const []))
                Text.rich(TextSpan(children: [TextSpan(text: '${k['salah']}', style: TextStyle(color: w.salah, decoration: TextDecoration.lineThrough)), TextSpan(text: '  ${k['benar']}', style: TextStyle(color: w.benar, fontWeight: FontWeight.w700))])),
            ]),
          ),
    ]);
  }
}

// ---------- Latihan ----------
class Latih extends StatelessWidget {
  const Latih({super.key});
  @override
  Widget build(BuildContext context) {
    final n = app.jatuh.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t('Practice', 'Latihan'), style: judul(34, c: wr(context).tinta)),
      const SizedBox(height: 10),
      Baris(t('Difficult sounds', 'Bunyi yang sulit'), () => app.buka('bunyi'), kecil: t('th, v, f, z, -ed and more. No AI needed.', 'th, v, f, z, -ed, dan lainnya. Tanpa AI.')),
      _Isi(t('Say a word or sentence', 'Ucapkan kata atau kalimat'), t('Practise', 'Latih'), bukaUcap),
      const SizedBox(height: 6),
      Redup(t('This checks whether your Mac understands you, not how close your accent is.', 'Ini memeriksa apakah Mac memahamimu, bukan seberapa mirip aksenmu.')),
      H(t('How do I say...', 'Bagaimana bilang...')),
      const CaraBilang(),
      H(t('Saved words', 'Kata tersimpan')),
      if (app.kata.isEmpty) Redup(t('Click any word Kuti says, then save it.', 'Klik kata apa pun yang diucapkan Kuti, lalu simpan.')) else Tombol(n > 0 ? t('Review $n now', 'Ulas $n sekarang') : t('Nothing due today', 'Tidak ada ulasan hari ini'), n > 0 ? () => app.buka('ulas') : null, utama: n > 0),
      for (final k in app.kata) Baris('${k['w']}', () => bukaKata('${k['w']}', ''), kecil: '${k['arti']}'),
      H(t('Saved takeaways', 'Inti tersimpan')),
      if (app.inti.isEmpty) Redup(t('Finish a lesson to get one.', 'Selesaikan satu pelajaran untuk mendapatkannya.')),
      for (final x in [...app.inti])
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${x['judul']}', style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('${x['aturan']}'),
            TextButton(onPressed: () {
              app.inti.remove(x);
              app.tulis('inti', app.inti);
              app.segar();
            }, child: Text(t('Remove', 'Hapus'))),
          ]),
        ),
    ]);
  }
}

class Bunyi extends StatelessWidget {
  const Bunyi({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('Ten sounds that Indonesian speakers often find difficult.', 'Sepuluh bunyi yang sering sulit bagi penutur Indonesia.')),
        const SizedBox(height: 8),
        for (final b in app.isi['bunyi'] as List)
          Baris('${b['n']}  ${b['c'][0]}', () => app.buka('bunyi1', b['k']), kecil: (b['p'] as List).take(2).map((x) => (x as List).join(' / ')).join(', '), kanan: app.persen('${b['k']}', 'u') == null ? null : '${app.persen('${b['k']}', 'u')}%'),
        const SizedBox(height: 14),
        Redup(t('The percentage shows how often your Mac recognised the right word. Treat a single miss lightly.', 'Persentase menunjukkan seberapa sering Mac mengenali kata yang benar. Satu kali meleset tidak perlu dirisaukan.')),
      ]);
}

class Bunyi1 extends StatelessWidget {
  const Bunyi1(this.k, {super.key});
  final String k;
  @override
  Widget build(BuildContext context) {
    final b = bunyiDari(k), u = app.persen(k, 'u'), d = app.persen(k, 'd');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Kotak([Text(dua(b['d']))]),
      for (final x in (b['p'] as List).take(4)) Row(children: [Expanded(child: Tombol('${x[0]}', () => app.ucap('${x[0]}'))), const SizedBox(width: 10), Expanded(child: Tombol('${x[1]}', () => app.ucap('${x[1]}')))]),
      const SizedBox(height: 8),
      Redup(t('Click each word and listen for the difference.', 'Klik tiap kata dan dengarkan bedanya.')),
      Tombol('${t('Train my ear', 'Latih telinga')}${d == null ? '' : ' ($d%)'}', () => app.buka('telingaBunyi', k)),
      Tombol('${t('Say the words', 'Ucapkan katanya')}${u == null ? '' : ' ($u%)'}', () => app.buka('ucapBunyi', k), utama: true),
      H(t('In a sentence', 'Dalam kalimat')),
      Text('${b['s']}', style: const TextStyle(fontSize: 19)),
      Tombol(t('Practise this sentence', 'Latih kalimat ini'), () => bukaUcap('${b['s']}')),
    ]);
  }
}

class Ulas extends StatefulWidget {
  const Ulas({super.key});
  @override
  State<Ulas> createState() => _UlasState();
}

class _UlasState extends State<Ulas> {
  bool lihat = false;
  @override
  Widget build(BuildContext context) {
    if (app.jatuh.isEmpty) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('All done. These words will come back later.', 'Selesai. Kata-kata ini akan muncul lagi nanti.')), Tombol(t('Back to practice', 'Kembali ke latihan'), app.mundur, utama: true)]);
    final k = app.jatuh.first as Map, w = wr(context);
    void jawab(bool x) {
      lihat = false;
      app.nilaiUlasan(k, x);
    }

    return Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(34),
        decoration: BoxDecoration(color: w.kartu, border: Border.all(color: w.garis), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [Text('${k['w']}', style: judul(38, c: w.tinta), textAlign: TextAlign.center), if (lihat) ...[const SizedBox(height: 10), Text('${k['arti']}'), Redup('${k['contoh']}', u: 17)], Tombol(t('Listen', 'Dengar'), () => app.ucap('${k['w']}'), penuh: false)]),
      ),
      if (lihat)
        Row(children: [Expanded(child: Tombol(t('Forgot', 'Lupa'), () => jawab(false))), const SizedBox(width: 10), Expanded(child: Tombol(t('Knew it', 'Ingat'), () => jawab(true), utama: true))])
      else
        Tombol(t('Show meaning', 'Lihat arti'), () => setState(() => lihat = true), utama: true),
    ]);
  }
}

// ---------- Kemajuan ----------
class Kemajuan extends StatelessWidget {
  const Kemajuan({super.key});
  @override
  Widget build(BuildContext context) {
    final n = (app.stat['hari'] as Map).values.fold<int>(0, (a, b) => a + (b as int)), s = (app.stat['salah'] as Map).entries.toList()..sort((a, b) => (b.value as int).compareTo(a.value as int));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t('Progress', 'Kemajuan'), style: judul(34, c: wr(context).tinta)),
      _Angka([('${app.rentetan}', t('day streak', 'hari beruntun')), ('$n', t('lessons', 'pelajaran')), ('${app.stat['kata']}', t('words said', 'kata diucapkan'))]),
      H(t('Weekly scores', 'Skor mingguan')),
      const Grafik(),
      if (s.isNotEmpty) H(t('Mistakes that come back', 'Kesalahan yang sering muncul')),
      for (final x in s.take(5)) Baris('${x.key}', null, kanan: '${x.value}'),
      H(t('Past lessons', 'Pelajaran lalu')),
      if (app.riwayat.isEmpty) Redup(t('Your finished lessons will be listed here.', 'Pelajaran yang selesai akan muncul di sini.')),
      for (final p in app.riwayat) Baris('${p['judul']}', () => app.buka('rangkum', p), kecil: '${p['tgl']}'),
    ]);
  }
}

// ---------- Setelan ----------
class Setelan extends StatelessWidget {
  const Setelan({super.key});
  @override
  Widget build(BuildContext context) {
    final s = app.s, mati = [(false, t('Off', 'Mati')), (true, t('On', 'Nyala'))];
    final v = app.suara.where((x) => x['bahasa'] == s['aksen']).toList()..sort((a, b) => (b['mutu'] as int).compareTo(a['mutu'] as int));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t('Settings', 'Setelan'), style: judul(34, c: wr(context).tinta)),
      const H('AI', atas: 18),
      Baris(s['model'] == '' ? t('Not connected', 'Belum tersambung') : t('Connected', 'Tersambung'), () => app.buka('kunci'), kecil: s['model'] == '' ? t('Connect the free AI', 'Sambungkan AI gratis') : const {'gemini': 'Google Gemini', 'groq': 'Groq', 'openrouter': 'OpenRouter'}[s['penyedia']]),
      if ((s['daftar'] as List).isNotEmpty) ...[
        Label('Model', kecil: t('If its free limit runs out, the next ones are tried.', 'Bila batas gratisnya habis, model berikutnya dicoba.')),
        DropdownButton<String>(isExpanded: true, value: '${s['model']}', items: [for (final m in s['daftar'] as List) DropdownMenuItem(value: '$m', child: Text('$m', overflow: TextOverflow.ellipsis))], onChanged: (x) => app.setel({'model': x})),
      ],
      H(t('Lessons', 'Pelajaran')),
      ..._pilihanAwal(),
      Label(t('Answers per lesson', 'Jawaban per pelajaran')),
      setelan<int>('panjang', const [(6, '6'), (12, '12'), (20, '20')]),
      Label(t('Interests', 'Minat')),
      Pilih<String>([for (final x in app.isi['minat'] as List) ('${x[0]}', dua(x))], (x) => (s['minat'] as List).contains(x), (x) => app.setel({'minat': (s['minat'] as List).contains(x) ? [...(s['minat'] as List).where((y) => y != x)] : [...s['minat'] as List, x]})),
      Label(t('Hands-free', 'Bebas tangan'), kecil: t('Kuti listens by itself after speaking and sends when you pause. Use headphones, or the microphone may hear Kuti.', 'Kuti langsung mendengarkan setelah bicara, dan mengirim saat kamu berhenti. Pakai earphone supaya mikrofon tidak menangkap suara Kuti.')),
      setelan<bool>('bebas', mati),
      Label(t('Check my text before sending', 'Periksa teks sebelum dikirim')),
      setelan<bool>('periksa', mati),
      Label(t('Listening mode: blur Kuti\'s text', 'Mode menyimak: samarkan teks Kuti')),
      setelan<bool>('tutup', mati),
      H(t('Voice', 'Suara')),
      if (v.isNotEmpty)
        DropdownButton<String>(isExpanded: true, value: v.any((x) => x['id'] == s['suara']) ? '${s['suara']}' : '', items: [DropdownMenuItem(value: '', child: Text(t('Best available', 'Terbaik yang ada'))), for (final x in v) DropdownMenuItem(value: '${x['id']}', child: Text('${x['nama']}${(x['mutu'] as int) > 1 ? ' (${t('high quality', 'mutu tinggi')})' : ''}'))], onChanged: (x) => app.setel({'suara': x})),
      Redup(diHP ? t('More natural voices are free in Settings > Accessibility > Spoken Content (or Read & Speak) > Voices > English.', 'Suara yang lebih alami bisa diunduh gratis di Settings > Accessibility > Spoken Content (atau Read & Speak) > Voices > English.') : t('More natural voices are free in System Settings > Accessibility > Spoken Content > System Voice > Manage Voices.', 'Suara yang lebih alami bisa diunduh gratis di System Settings > Accessibility > Spoken Content > System Voice > Manage Voices.')),
      Label(t('Speed', 'Kecepatan')),
      setelan<double>('laju', [(.8, t('Slow', 'Pelan')), (.95, t('Normal', 'Normal')), (1.1, t('Fast', 'Cepat'))]),
      Tombol(t('Test the voice', 'Coba suara'), () => app.ucap('Hello, I am Kuti. Shall we talk?')),
      H(t('Display', 'Tampilan')),
      setelan<String>('bhs', const [('en', 'English'), ('id', 'Indonesia')]),
      setelan<String>('tema', [('auto', t('Automatic', 'Otomatis')), ('terang', t('Light', 'Terang')), ('gelap', t('Dark', 'Gelap'))]),
      H(t('About', 'Tentang')),
      Baris('PY-Speak $versi', () => app.buka('tentang'), kecil: t('Updates, QRIS and privacy', 'Pembaruan, QRIS, dan privasi')),
      const SizedBox(height: 14),
      Tombol(t('Delete all my data', 'Hapus semua dataku'), () => dialog((c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            H(t('Delete everything?', 'Hapus semuanya?'), atas: 0),
            Text(t('Lessons, saved words, settings and API keys on this Mac will be removed. This cannot be undone.', 'Pelajaran, kata, setelan, dan kunci API di Mac ini akan dihapus. Tidak bisa dibatalkan.')),
            Tombol(t('Delete all my data', 'Hapus semua dataku'), () {
              tutup();
              app.hapusSemua();
            }, bahaya: true),
            Tombol(t('Keep it', 'Jangan hapus'), tutup),
          ])), bahaya: true),
    ]);
  }
}

class Tentang extends StatelessWidget {
  const Tentang({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Column(children: [const Kuti(130), const SizedBox(height: 12), Text('PY-Speak $versi', style: judul(25, w: FontWeight.w600, c: wr(context).tinta)), Text(t('Made by Periyadi', 'Dibuat oleh Periyadi'))])),
        Tombol(t('Check for updates', 'Cek pembaruan'), () async {
          await app.cekBaru(true);
          if (app.adaBaru != null) app.buka('beranda');
        }, utama: true),
        Tombol(t('Open on GitHub', 'Buka di GitHub'), () => app.mesin.buka('https://github.com/periyad1/PY-Speak')),
        Tombol(t('See the welcome page', 'Lihat halaman sambutan'), () => app.buka('sambut')),
        H(t('Support PY-Speak', 'Dukung PY-Speak')),
        Text(t('Any amount helps, and it is entirely optional. Check the recipient name before you pay.', 'Nominal bebas dan sepenuhnya sukarela. Periksa nama penerima sebelum membayar. Terima kasih!')),
        const SizedBox(height: 16),
        Center(child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/qris.png', width: 300, filterQuality: FilterQuality.none, semanticLabel: 'QRIS'))),
        const SizedBox(height: 8),
        if (diHP)
          Tombol(t('Save QRIS to Photos', 'Simpan QRIS ke Foto'), () async {
            final d = await rootBundle.load('assets/qris.png');
            final ok = await app.mesin.simpanGambar(d.buffer.asUint8List());
            app.pesan(ok ? t('Saved. Choose the picture inside your payment app.', 'Tersimpan. Pilih gambarnya di aplikasi pembayaranmu.') : t('Could not save it. Take a screenshot instead.', 'Gagal menyimpan. Ambil tangkapan layar saja.'));
          })
        else
          Center(child: Redup(t('Scan with your phone: DANA, GoPay, OVO, ShopeePay or mobile banking.', 'Pindai dengan HP: DANA, GoPay, OVO, ShopeePay, atau m-banking.'))),
        H(t('Your privacy', 'Privasimu')),
        Redup(t('Your lessons, words and settings stay on this Mac. What you say in a lesson is sent as text to the AI provider you chose. Speech is turned into text by Apple\'s speech recognition, on this Mac when it is supported, otherwise on Apple\'s servers.', 'Pelajaran, kata, dan setelan tersimpan di Mac ini. Ucapanmu saat pelajaran dikirim sebagai teks ke penyedia AI pilihanmu. Suara diubah menjadi teks oleh pengenal ucapan Apple, di Mac ini bila didukung, selain itu di server Apple.')),
        const SizedBox(height: 10),
        Redup(t('Fonts: Bricolage Grotesque and Atkinson Hyperlegible, SIL Open Font License.', 'Huruf: Bricolage Grotesque dan Atkinson Hyperlegible, SIL Open Font License.')),
      ]);
}
