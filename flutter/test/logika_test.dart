import 'dart:convert';
import 'dart:io';

import 'package:pyspeak/ai.dart';
import 'package:pyspeak/app.dart';
import 'package:pyspeak/grafik.dart';
import 'package:pyspeak/latihan.dart';
import 'package:pyspeak/masuk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tiruan.dart';

App buat([AiTiruan? ai]) => App(MesinTiruan(Directory.systemTemp.createTempSync('py').path), jsonDecode(File('assets/isi.json').readAsStringSync()) as Peta, http: (ai ?? AiTiruan()).call);

void main() {
  test('koreksi karangan dibuang', () {
    final l = saringKoreksi([{'wrong': 'am teaching', 'right': 'have taught'}, {'wrong': 'bananas', 'right': 'x'}, {'wrong': 'I', 'right': 'i'}], 'I am teaching, here.');
    expect(l.map((x) => x['salah']), ['am teaching']);
  });

  test('urutan model', () {
    expect(urutGemini(['gemini-3.8-flash', 'gemini-3.5-flash-lite', 'gemini-3.1-flash-lite', 'gemini-3.1-pro-preview', 'gemini-3.5-flash-image', 'gemini-embedding-001']), ['gemini-3.5-flash-lite', 'gemini-3.1-flash-lite', 'gemini-3.8-flash']);
    expect(urutGroq(['whisper-large-v3', 'openai/gpt-oss-20b', 'qwen/qwen3.8-27b', 'openai/gpt-oss-120b']), ['openai/gpt-oss-120b', 'qwen/qwen3.8-27b', 'openai/gpt-oss-20b']);
  });

  test('PKCE sesuai RFC 7636', () {
    expect(Masuk.tantangan('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'), 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
    expect(Masuk().rahasia.length, 43);
  });

  test('masuk otomatis: state palsu ditolak, kode ditukar', () async {
    Map? diterima;
    final srv = await HttpServer.bind('127.0.0.1', 0);
    srv.listen((r) async {
      diterima = jsonDecode(await utf8.decodeStream(r)) as Map;
      r.response.write(jsonEncode({'key': 'sk-or-uji'}));
      await r.response.close();
    });
    final c = HttpClient(), kode = <int>[];
    Future<int> get(String u) async => (await (await c.getUrl(Uri.parse(u))).close()).statusCode;
    final m = Masuk(tukar: 'http://127.0.0.1:${srv.port}/');
    final k = await m.jalankan((u) {
      final cb = Uri.parse(u).queryParameters['callback_url']!;
      expect(u.contains(m.rahasia), false);
      () async {
        kode.add(await get(cb.replaceFirst('/callback', '/favicon.ico')));
        kode.add(await get('$cb?code=curian&state=salah'));
        kode.add(await get('$cb?code=k%2B1&state=${m.state}'));
      }();
    });
    expect(k, 'sk-or-uji');
    expect(diterima, {'code': 'k+1', 'code_verifier': m.rahasia, 'code_challenge_method': 'S256'});
    expect(kode.take(2), [404, 404]);
    final t = Masuk();
    expect(await t.jalankan((u) => get('${Uri.parse(u).queryParameters['callback_url']}?error=access_denied').ignore()), null);
    final b = Masuk();
    expect(await b.jalankan((_) => Future.delayed(const Duration(milliseconds: 50), b.batalkan).ignore()), null);
    await srv.close(force: true);
  });

  test('galat AI: ulang tanpa berpikir, model cadangan, status 200 berisi galat', () async {
    final ai = AiTiruan();
    app = buat(ai)..kunci['openrouter'] = 'k';
    app.s.addAll({'model': 'a', 'daftar': ['a', 'b']});
    ai.antre.addAll([(400, '{"error":{"message":"reasoning unsupported"}}'), (200, '{"error":{"code":429,"message":"limit"}}')]);
    expect((await app.ai.bilang('macet')).$1, 'I got stuck in traffic.');
    expect(ai.log.map((x) => x.$3!['model']), ['a', 'a', 'b']);
    expect(ai.log[1].$3!.containsKey('reasoning'), false);
    ai.antre.addAll(List.filled(3, (404, '{"error":{"message":"No endpoints found matching your data policy"}}')));
    await expectLater(app.ai.bilang('x'), throwsA(isA<GalatAI>().having((e) => e.kode, 'kode', 'kebijakan')));
  });

  test('penilaian kata dan pasangan bunyi', () {
    app = buat();
    expect(app.nilaiKata('think', 'sink', ['the word is sync']), 'tertukar');
    expect(app.nilaiKata('think', 'sink', ['fink', 'think']), 'hampir');
    expect(app.nilaiKata('three', 'tree', ['The word is 3.']), 'tepat');
    for (final b in app.isi['bunyi'] as List) {
      for (final x in b['p'] as List) {
        expect(app.nilaiKata('${x[0]}', '${x[1]}', [frasa('${x[0]}')]), 'tepat');
        expect(app.nilaiKata('${x[0]}', '${x[1]}', [frasa('${x[1]}')]), 'tertukar');
      }
    }
    expect(bandingkan('I have worked here.', 'i have work here').$2, [true, true, false, true]);
  });

  test('skor, minggu, dan versi', () {
    expect(nilai(Ukuran(100, 4, 85, 60, 4)), (80, 50));
    expect(nilai(Ukuran(20, 0, 0, 0, 0)), (null, null));
    final m = mingguan([{'tgl': '2026-12-28', 'g': 80, 'f': null}, {'tgl': '2026-12-31', 'g': 90, 'f': 60}, {'tgl': '2026-12-27', 'g': 10, 'f': 10}], DateTime(2026, 12, 31, 22));
    expect((m.last.g, m.last.f, m.last.n, m[6].g), (85, 60, 2, 10));
    Map r(String v, {bool pra = false, String a = 'mac'}) => {'draft': false, 'prerelease': pra, 'html_url': 'https://github.com/periyad1/PY-Speak/releases/tag/$v', 'assets': [{'name': a == 'mac' ? 'PY-Speak-mac-$v.dmg' : 'PY-Speak-$v.apk'}]};
    expect(pilihRilis([r('0.9.0', a: 'apk'), r('0.10.0'), r('0.9.9'), r('2.0.0', pra: true)], '0.1.0')?.$1, '0.10.0');
    expect(pilihRilis([r('0.1.0')], '0.1.0'), null);
  });

  test('ucapan disambung saat pengenal mulai dari awal', () async {
    app = buat();
    final m = app.mesin as MesinTiruan;
    HasilDengar? h;
    app.telinga.mulai(selesai: (x) => h = x);
    m.kirim('siap');
    m.kirim('sebagian', {'teks': ['I am teaching at university']});
    m.kirim('sebagian', {'teks': ['since']});
    m.kirim('sebagian', {'teks': ['since ten years']});
    app.telinga.cukup();
    m.kirim('hasil', {'teks': ['since ten years']});
    expect(h!.teks, 'I am teaching at university since ten years');
    String? izin;
    app.saatPerluIzin = (_, x) => izin = x;
    app.telinga.mulai(selesai: (x) => h = x);
    m.kirim('galat', {'kode': 'mikrofon'});
    expect((h!.teks, h!.kode, izin!.contains('Microphone')), ('', 'mikrofon', true));
  });
}
