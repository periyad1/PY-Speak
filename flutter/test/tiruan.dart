import 'dart:convert';
import 'dart:typed_data';

import 'package:pyspeak/mesin.dart';

/// Mesin tiruan: mencatat panggilan dan mengirim kejadian yang diatur uji.
class MesinTiruan extends Mesin {
  MesinTiruan(this.dir);
  final String dir;
  final log = <String>[], simpan = <String, String>{};
  List<String> petunjuk = [];
  void kirim(String n, [Map isi = const {}]) => saatKejadian!(n, isi);
  @override
  Future<String> folder() async => dir;
  @override
  Future<void> dengar(String b, List<String> p) async {
    log.add('dengar');
    petunjuk = p;
  }

  @override
  Future<void> cukup() async => log.add('cukup');
  @override
  Future<void> batal() async => log.add('batal');
  @override
  Future<void> ucap(String x, String b, String s, double l, String id) async => log.add('ucap:$id:$x');
  @override
  Future<void> hening() async => log.add('hening');
  @override
  Future<List<Map>> suara() async => [{'id': 'a', 'nama': 'Samantha', 'bahasa': 'en-US', 'mutu': 2}];
  @override
  Future<bool> simpanKunci(String n, String i) async {
    i.isEmpty ? simpan.remove(n) : simpan[n] = i;
    return true;
  }

  @override
  Future<String> bacaKunci(String n) async => simpan[n] ?? '';
  @override
  Future<bool> buka(String u) async {
    log.add('buka:$u');
    return true;
  }

  @override
  Future<void> kedepan() async {}
  @override
  Future<bool> masuk(String u) => buka(u);
  @override
  Future<bool> simpanGambar(Uint8List i) async {
    log.add('gambar:${i.length}');
    return true;
  }

  void tutorSelesai() {
    final u = log.lastWhere((x) => x.startsWith('ucap:')).split(':')[1];
    kirim('ucapSelesai', {'id': u});
  }
}

/// AI tiruan untuk Groq dan OpenRouter. [antre] dipakai lebih dulu bila ada isinya.
class AiTiruan {
  final log = <(String, String, Map?)>[], antre = <(int, String)>[];
  Future<(int, String)> call(String p, String jalur, String? badan, String kunci) async {
    final b = badan == null ? null : jsonDecode(badan) as Map;
    log.add((p, jalur, b));
    if (antre.isNotEmpty) return antre.removeAt(0);
    if (jalur == 'models') {
      return (200, jsonEncode({'data': [
        for (final (n, o) in [('openai/gpt-9', 'text'), ('liquid/lfm-3-1.7b:free', 'text'), ('nvidia/nemotron-3-ultra:free', 'text'), ('google/gemma-4-31b-it:free', 'text'), ('x/gambar:free', 'image'), ('z-ai/glm-5.3:free', 'text')]) {'id': n, 'architecture': {'output_modalities': [o]}},
      ]}));
    }
    return (200, jsonEncode({'choices': [{'message': {'content': '```json\n${jsonEncode(_buat('${(b!['messages'] as List).first['content']}'))}\n```'}}]}));
  }

  Map _buat(String s) {
    if (s.contains('"ok":true')) return {'ok': true};
    if (s.contains('choose the ONE')) {
      return {'title': 'Present perfect with "for"', 'rule': 'Pakai have/has + verb 3 untuk hal yang mulai dulu dan masih berlanjut. Pakai "for" untuk lamanya.', 'examples': [{'wrong': 'I am teaching since ten years', 'right': 'I have been teaching for ten years'}], 'question': 'I ___ here for five years.', 'options': ['am working', 'have worked', 'work'], 'answer': 1, 'say': 'I have worked here for five years.', 'praise': 'Jawabanmu runtut dan memakai contoh nyata.'};
    }
    if (s.contains('Explain an English word')) return {'base': 'students', 'type': 'noun', 'meaning_id': 'mahasiswa', 'meaning_en': 'people who study', 'example': 'The students ask good questions.'};
    if (s.contains('what they want to say')) return {'english': 'I got stuck in traffic.', 'note': 'Lebih alami daripada "trapped".'};
    return {
      'reply': 'Ten years is a long time! What do your students find most difficult in your classes?',
      'reply_id': 'Sepuluh tahun itu lama! Apa yang paling sulit bagi mahasiswamu?',
      'suggestion': 'They often struggle with programming because it needs a lot of practice.',
      'natural': 'I have been teaching at a university for ten years.',
      'corrections': [
        {'wrong': 'am teaching', 'right': 'have been teaching', 'kind': 'present perfect', 'why': 'Kegiatan ini mulai dulu dan masih berlanjut.'},
        {'wrong': 'since', 'right': 'for', 'kind': 'for / since', 'why': 'Pakai "for" untuk lamanya waktu.'},
        {'wrong': 'bananas are', 'right': 'bananas is', 'kind': 'karangan', 'why': 'x'},
      ],
    };
  }
}
