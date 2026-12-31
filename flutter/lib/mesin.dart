import 'package:flutter/services.dart';

typedef Kejadian = void Function(String nama, Map isi);

/// Kemampuan komputer yang dipakai aplikasi. Uji memakai tiruannya.
abstract class Mesin {
  Kejadian? saatKejadian;
  Future<String> folder();
  Future<void> dengar(String bahasa, List<String> petunjuk);
  Future<void> cukup();
  Future<void> batal();
  Future<void> ucap(String teks, String bahasa, String suara, double laju, String id);
  Future<void> hening();
  Future<List<Map>> suara();
  Future<bool> simpanKunci(String nama, String isi);
  Future<String> bacaKunci(String nama);
  Future<bool> buka(String url);
  Future<void> kedepan();

  /// Membuka halaman masuk: browser di Mac, lembar di atas aplikasi di iPhone.
  Future<bool> masuk(String url);
  Future<bool> simpanGambar(Uint8List isi);
}

class MesinAsli extends Mesin {
  MesinAsli() {
    _k.setMethodCallHandler((c) async {
      if (c.method == 'kejadian') {
        final a = c.arguments as Map;
        saatKejadian?.call(a['nama'] as String, a['isi'] as Map);
      }
    });
  }
  static const _k = MethodChannel('pyspeak');

  @override
  Future<String> folder() async => (await _k.invokeMethod<String>('folder'))!;
  @override
  Future<void> dengar(String bahasa, List<String> petunjuk) => _k.invokeMethod('dengar', {'bahasa': bahasa, 'petunjuk': petunjuk});
  @override
  Future<void> cukup() => _k.invokeMethod('cukup');
  @override
  Future<void> batal() => _k.invokeMethod('batal');
  @override
  Future<void> ucap(String teks, String bahasa, String suara, double laju, String id) =>
      _k.invokeMethod('ucap', {'teks': teks, 'bahasa': bahasa, 'suara': suara, 'laju': laju, 'id': id});
  @override
  Future<void> hening() => _k.invokeMethod('hening');
  @override
  Future<List<Map>> suara() async => (await _k.invokeMethod<List>('suara') ?? const []).cast<Map>();
  @override
  Future<bool> simpanKunci(String nama, String isi) async => await _k.invokeMethod<bool>('simpanKunci', {'nama': nama, 'isi': isi}) ?? false;
  @override
  Future<String> bacaKunci(String nama) async => await _k.invokeMethod<String>('bacaKunci', {'nama': nama}) ?? '';
  @override
  Future<bool> buka(String url) async => await _k.invokeMethod<bool>('buka', {'url': url}) ?? false;
  @override
  Future<void> kedepan() => _k.invokeMethod('kedepan');
  @override
  Future<bool> masuk(String url) async => await _k.invokeMethod<bool>('masuk', {'url': url}) ?? false;
  @override
  Future<bool> simpanGambar(Uint8List isi) async => await _k.invokeMethod<bool>('simpanGambar', {'isi': isi}) ?? false;
}
