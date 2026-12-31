import 'package:material_ui/material_ui.dart';

import 'alat.dart';
import 'app.dart';
import 'kuti.dart';

typedef Minggu = ({DateTime w, int n, int? g, int? f});

List<Minggu> mingguan(List skor, DateTime kini) => [
      for (var i = 7; i >= 0; i--)
        () {
          final w = senin(DateTime(kini.year, kini.month, kini.day - 7 * i));
          final l = skor.where((x) => senin(DateTime.parse('${x['tgl']}')) == w).toList();
          int? r(String k) {
            final v = [for (final x in l) if (x[k] != null) x[k] as num];
            return v.isEmpty ? null : rerata(v).round();
          }

          return (w: w, n: l.length, g: r('g'), f: r('f'));
        }(),
    ];

String tglPendek(DateTime d) {
  const en = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'], id = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${t(en[d.month - 1], id[d.month - 1])}';
}

/// Rata-rata skor delapan minggu terakhir; arahkan kursor atau klik satu minggu untuk angkanya.
class Grafik extends StatefulWidget {
  const Grafik({super.key});
  @override
  State<Grafik> createState() => _GrafikState();
}

class _GrafikState extends State<Grafik> {
  int? pilih;
  bool tabel = false;
  @override
  Widget build(BuildContext context) {
    final w = wr(context), m = mingguan(app.skor, DateTime.now());
    if (!m.any((x) => x.g != null || x.f != null)) return Redup(t('Finish a lesson with at least 30 words to see your first score.', 'Selesaikan pelajaran dengan minimal 30 kata untuk melihat skor pertamamu.'));
    final p = pilih ?? m.lastIndexWhere((x) => x.n > 0), c = m[p];
    final gt = t('Grammar', 'Tata bahasa'), ft = t('Fluency', 'Kelancaran');
    Widget lgd(Color w, String x, int? v) => Padding(
        padding: const EdgeInsets.only(right: 22),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 12, height: 12, decoration: BoxDecoration(color: w, shape: BoxShape.circle)), const SizedBox(width: 8), Text('$x '), Text('${v ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w700))]));
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      decoration: BoxDecoration(color: w.kartu, border: Border.all(color: w.garis), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(children: [lgd(w.g1, gt, c.g), lgd(w.g2, ft, c.f)]),
        Redup(t('Week of ${tglPendek(c.w)}, ${c.n} ${c.n == 1 ? 'lesson' : 'lessons'}', 'Minggu ${tglPendek(c.w)}, ${c.n} pelajaran')),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (_, b) {
          void ke(Offset o) => setState(() => pilih = ((o.dx - 34) / ((b.maxWidth - 54) / 7)).round().clamp(0, 7));
          return Semantics(
            label: t('Average weekly scores for the last eight weeks', 'Rata-rata skor mingguan delapan minggu terakhir'),
            child: MouseRegion(onHover: (e) => ke(e.localPosition), child: GestureDetector(onTapDown: (e) => ke(e.localPosition), child: CustomPaint(size: Size(b.maxWidth, 210), painter: _Garis(m, p, w)))),
          );
        }),
        TextButton(onPressed: () => setState(() => tabel = !tabel), child: Text(tabel ? t('Hide table', 'Tutup tabel') : t('Show as a table', 'Lihat sebagai tabel'))),
        if (tabel)
          Table(children: [
            TableRow(children: [for (final x in [t('Week', 'Minggu'), gt, ft, t('Lessons', 'Pelajaran')]) Text(x, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))]),
            for (final x in m.where((x) => x.n > 0)) TableRow(children: [for (final y in [tglPendek(x.w), '${x.g ?? '-'}', '${x.f ?? '-'}', '${x.n}']) Text(y, style: const TextStyle(fontSize: 15))]),
          ]),
      ]),
    );
  }
}

class _Garis extends CustomPainter {
  _Garis(this.m, this.p, this.w);
  final List<Minggu> m;
  final int p;
  final Warna w;
  @override
  void paint(Canvas c, Size s) {
    double x(int i) => 34 + i * (s.width - 54) / 7;
    double y(num v) => 12 + (100 - v) * (s.height - 46) / 100;
    void tulis(String a, Offset o, TextAlign r) {
      final q = TextPainter(text: TextSpan(text: a, style: TextStyle(fontFamily: 'Isi', fontSize: 13, color: w.redup)), textDirection: TextDirection.ltr)..layout();
      q.paint(c, Offset(r == TextAlign.right ? o.dx - q.width : (o.dx - q.width / 2).clamp(0, s.width - q.width), o.dy));
    }

    final kisi = Paint()..color = w.garis;
    for (final v in [0, 50, 100]) {
      c.drawLine(Offset(34, y(v)), Offset(s.width - 8, y(v)), kisi);
      tulis('$v', Offset(26, y(v) - 9), TextAlign.right);
    }
    c.drawLine(Offset(x(p), 12), Offset(x(p), y(0)), Paint()..color = w.redup);
    for (var i = 1; i < 8; i += 2) {
      tulis(tglPendek(m[i].w), Offset(x(i), s.height - 22), TextAlign.center);
    }
    for (final (warna, f) in [(w.g1, (Minggu a) => a.g), (w.g2, (Minggu a) => a.f)]) {
      final garis = Paint()
        ..color = warna
        ..strokeWidth = 2;
      for (var i = 1; i < 8; i++) {
        final a = f(m[i - 1]), b = f(m[i]);
        if (a != null && b != null) c.drawLine(Offset(x(i - 1), y(a)), Offset(x(i), y(b)), garis);
      }
      for (var i = 0; i < 8; i++) {
        final v = f(m[i]);
        if (v == null) continue;
        c.drawCircle(Offset(x(i), y(v)), i == p ? 8 : 6.5, Paint()..color = w.kartu);
        c.drawCircle(Offset(x(i), y(v)), i == p ? 6 : 4.5, Paint()..color = warna);
      }
    }
  }

  @override
  bool shouldRepaint(_Garis o) => true;
}
