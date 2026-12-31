import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pyspeak/mesin.dart';

/// Uji di macOS dan simulator iPhone: folder, Keychain, dan suara tutor. Mikrofon butuh izin manusia.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('kemampuan perangkat', (w) async {
    final m = MesinAsli();
    final f = await m.folder();
    File('$f/uji.json').writeAsStringSync('{}');
    expect(File('$f/uji.json').existsSync(), true);
    expect(await m.simpanKunci('uji', 'rahasia-1'), true);
    expect(await m.simpanKunci('uji', 'rahasia-2'), true);
    expect(await m.bacaKunci('uji'), 'rahasia-2');
    expect(await m.simpanKunci('uji', ''), true);
    expect(await m.bacaKunci('uji'), '');
    final s = await m.suara();
    expect(s.where((x) => x['bahasa'] == 'en-US'), isNotEmpty);
    final c = Completer<String>();
    m.saatKejadian = (n, d) {
      if (n == 'ucapSelesai') c.complete('${d['id']}');
    };
    await m.ucap('Hello', 'en-US', '', 1, 'u1');
    // Mesin GitHub tidak selalu punya keluaran suara, jadi ini hanya dilaporkan.
    final h = await c.future.timeout(const Duration(seconds: 12), onTimeout: () => 'tidak selesai');
    // ignore: avoid_print
    print('SUARA: $h, ${s.length} suara Inggris');
    expect(await m.buka('file:///etc/passwd'), false);
  });
}
