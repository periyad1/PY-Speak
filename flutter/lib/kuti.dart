import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'app.dart';

// Warna sama dengan versi Android.
class Warna {
  const Warna(this.gelap);
  final bool gelap;
  static const kuning = Color(0xFFFFB81F), malam = Color(0xFF3A2463), diKuning = Color(0xFF241539);
  Color get latar => gelap ? const Color(0xFF1A1226) : const Color(0xFFF5F3FA);
  Color get kartu => gelap ? const Color(0xFF271C38) : Colors.white;
  Color get tinta => gelap ? const Color(0xFFF3EEFB) : const Color(0xFF241539);
  Color get redup => gelap ? const Color(0xFFB5A9C9) : const Color(0xFF655A78);
  Color get garis => gelap ? const Color(0xFF41335A) : const Color(0xFFDDD6EA);
  Color get ungu => gelap ? const Color(0xFF6B4BAE) : malam;
  Color get unguMuda => gelap ? const Color(0xFF35274D) : const Color(0xFFE8E1F5);
  Color get salah => gelap ? const Color(0xFFFF8FB1) : const Color(0xFFC22A5B);
  Color get salahMuda => gelap ? const Color(0xFF46203A) : const Color(0xFFFCE6ED);
  Color get benar => gelap ? const Color(0xFF7ED9B0) : const Color(0xFF17714B);
  Color get benarMuda => gelap ? const Color(0xFF1D3B35) : const Color(0xFFE0F3EA);
  Color get g1 => gelap ? const Color(0xFF9476E0) : const Color(0xFF6A48C9);
  Color get g2 => gelap ? const Color(0xFFC9781A) : const Color(0xFFC26A00);
}

/// Menyiarkan perubahan [App] ke semua widget yang memakai [wr], termasuk yang const.
class Siaran extends InheritedNotifier<App> {
  const Siaran({super.key, required App super.notifier, required super.child});
}

Warna wr(BuildContext c) {
  c.dependOnInheritedWidgetOfExactType<Siaran>();
  return Warna(Theme.of(c).brightness == Brightness.dark);
}

/// Kuti: tanda kutip bermata. Keadaannya mengikuti [App.wajah] kecuali [keadaan] diisi.
class Kuti extends StatefulWidget {
  const Kuti(this.lebar, {super.key, this.keadaan = ''});
  final double lebar;
  final String keadaan;
  @override
  State<Kuti> createState() => _KutiState();
}

class _KutiState extends State<Kuti> with SingleTickerProviderStateMixin {
  late final _j = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.of(context).disableAnimations ? _j.stop() : _j.repeat();
  }

  @override
  void dispose() {
    _j.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(size: Size(widget.lebar, widget.lebar * 72 / 102), painter: _Lukis(_j, widget.keadaan)),
        ),
      );
}

class _Lukis extends CustomPainter {
  _Lukis(this.j, this.k) : super(repaint: j);
  final Animation<double> j;
  final String k;

  static Path _kutip(double x) => Path()
    ..moveTo(x, 34)
    ..cubicTo(x, 15, x + 12, 4, x + 28, 2)
    ..cubicTo(x + 31, 2, x + 32, 6, x + 29, 7)
    ..cubicTo(x + 22, 10, x + 19, 14, x + 19, 18)
    ..cubicTo(x + 30, 18, x + 37, 25, x + 37, 35)
    ..cubicTo(x + 37, 45, x + 29, 52, x + 19, 52)
    ..cubicTo(x + 9, 52, x, 45, x, 34)
    ..close();

  @override
  void paint(Canvas c, Size s) {
    final v = j.value, q = Paint()..color = Warna.kuning;
    c.scale(s.width / 102);
    if (k == 'dengar') {
      c.translate(51, 36);
      c.rotate(sin(v * 2 * pi * 2) * 0.07);
      c.translate(-51, -36);
    }
    c.drawPath(_kutip(8), q);
    c.drawPath(_kutip(56), q);
    final kedip = v > .95 ? .1 : 1.0, lirik = k == 'pikir' ? const Offset(3.5, -4) : Offset.zero;
    for (final x in [28.0, 75.5]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, 35) + lirik, width: 11, height: 11 * kedip), Paint()..color = const Color(0xFF2A1846));
    }
    final tebal = k == 'bicara' ? 5 + 6 * (sin(v * 2 * pi * 13).abs()) : k == 'senang' ? 8.0 : 5.0;
    c.drawPath(
        Path()
          ..moveTo(42, 59)
          ..quadraticBezierTo(51, 66, 60, 59),
        Paint()
          ..color = Warna.kuning
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = tebal);
  }

  @override
  bool shouldRepaint(_Lukis o) => o.k != k;
}
