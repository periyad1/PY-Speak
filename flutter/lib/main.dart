import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'alat.dart';
import 'app.dart';
import 'kuti.dart';
import 'layar.dart';
import 'mesin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  app = App(MesinAsli(), jsonDecode(await rootBundle.loadString('assets/isi.json')) as Map<String, dynamic>);
  await app.muat();
  app.saatPerluIzin = mintaIzin;
  // iOS membekukan aplikasi di belakang: hentikan mikrofon dan suara lebih dulu.
  AppLifecycleListener(onHide: () {
    if (!diHP) return;
    app.telinga.batal();
    app.diam();
    app.segar();
  });
  runApp(const PYSpeak());
}

void mintaIzin(String kode, String teks) => dialog((c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      H(t('Permission needed', 'Butuh izin'), atas: 0),
      Text(teks),
      Tombol(t('Open Settings', 'Buka Settings'), () {
        tutup();
        app.mesin.buka(diHP ? 'app-settings:' : 'x-apple.systempreferences:com.apple.preference.security?Privacy_${kode == 'mikrofon' ? 'Microphone' : 'SpeechRecognition'}');
      }, utama: true),
      Tombol(t('Not now', 'Nanti saja'), tutup),
    ]));

final navigator = GlobalKey<NavigatorState>();

ThemeData tema(bool gelap) {
  final w = Warna(gelap);
  final skema = ColorScheme.fromSeed(seedColor: Warna.malam, brightness: gelap ? Brightness.dark : Brightness.light)
      .copyWith(primary: w.ungu, onPrimary: Colors.white, surface: w.latar, onSurface: w.tinta, error: w.salah);
  final garis = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: w.garis, width: 1.5));
  return ThemeData(
    colorScheme: skema,
    fontFamily: 'Isi',
    scaffoldBackgroundColor: w.latar,
    textTheme: TextTheme(bodyMedium: TextStyle(fontSize: 17, height: 1.5, color: w.tinta), bodyLarge: TextStyle(fontSize: 17, height: 1.5, color: w.tinta)),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: w.kartu, border: garis, enabledBorder: garis, focusedBorder: garis.copyWith(borderSide: const BorderSide(color: Warna.kuning, width: 2.5)), contentPadding: const EdgeInsets.all(14)),
  );
}

class PYSpeak extends StatelessWidget {
  const PYSpeak({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, _) => Siaran(
          notifier: app,
          child: MaterialApp(
          title: 'PY-Speak',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigator,
          theme: tema(false),
          darkTheme: tema(true),
          themeMode: switch (app.s['tema']) { 'terang' => ThemeMode.light, 'gelap' => ThemeMode.dark, _ => ThemeMode.system },
          home: const Rangka(),
        )),
      );
}
