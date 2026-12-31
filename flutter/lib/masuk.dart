import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Masuk ke OpenRouter dengan OAuth PKCE. Pengguna masuk dan menyetujui sendiri di browser;
/// kuncinya diterima lewat http://localhost di komputer ini saja.
class Masuk {
  Masuk({this.tukar = 'https://openrouter.ai/api/v1/auth/keys'});
  final String tukar;
  final rahasia = acak(32), state = acak(16);
  HttpServer? _server;

  static String acak(int n) {
    final r = Random.secure();
    return base64Url.encode([for (var i = 0; i < n; i++) r.nextInt(256)]).replaceAll('=', '');
  }

  static String tantangan(String s) => base64Url.encode(sha256.convert(ascii.encode(s)).bytes).replaceAll('=', '');

  /// [buka] menerima alamat masuk. Hasil: kunci, atau null bila ditolak, habis waktu, atau dibatalkan.
  Future<String?> jalankan(FutureOr<void> Function(String url) buka, {Duration batas = const Duration(minutes: 10)}) async {
    final s = _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final jam = Timer(batas, batalkan);
    try {
      await buka(Uri.https('openrouter.ai', '/auth', {
        'code_challenge': tantangan(rahasia),
        'code_challenge_method': 'S256',
        'key_label': 'PY-Speak',
        'state': state,
        'callback_url': 'http://localhost:${s.port}/callback',
      }).toString());
      await for (final r in s) {
        final q = r.uri.queryParameters, kode = q['code'];
        final sah = r.method == 'GET' && r.uri.path == '/callback' && (kode == null || q['state'] == state);
        r.response
          ..statusCode = sah ? 200 : 404
          ..headers.contentType = ContentType.html
          ..headers.set('Cache-Control', 'no-store')
          ..write(_halaman(sah && kode != null));
        await r.response.close();
        if (!sah) continue;
        return kode == null ? null : await _tukar(kode);
      }
      return null;
    } finally {
      jam.cancel();
      await batalkan();
    }
  }

  Future<void> batalkan() async {
    final s = _server;
    _server = null;
    await s?.close();
  }

  Future<String?> _tukar(String kode) async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final r = await c.postUrl(Uri.parse(tukar));
      r.followRedirects = false;
      r.headers.contentType = ContentType.json;
      r.write(jsonEncode({'code': kode, 'code_verifier': rahasia, 'code_challenge_method': 'S256'}));
      final h = await r.close().timeout(const Duration(seconds: 30));
      final isi = await h.transform(utf8.decoder).join();
      if (h.statusCode != 200) return null;
      final k = (jsonDecode(isi) as Map)['key'];
      return k is String && k.isNotEmpty ? k : null;
    } catch (_) {
      return null;
    } finally {
      c.close(force: true);
    }
  }

  static String _halaman(bool ok) => '<!DOCTYPE html><meta charset=utf-8><title>PY-Speak</title>'
      '<style>body{font:20px/1.5 sans-serif;background:#3A2463;color:#fff;text-align:center;padding:22vh 24px}</style>'
      '<h1>${ok ? 'Berhasil masuk' : 'Belum tersambung'}</h1><p>${ok ? 'Tutup halaman ini dan kembali ke PY-Speak. Kuncinya dipasang otomatis.' : 'Kembali ke PY-Speak untuk mencoba lagi.'}</p>';
}
