import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'kuti.dart';
import 'main.dart';

// Potongan tampilan yang dipakai berulang.
TextStyle judul(double u, {FontWeight w = FontWeight.w800, Color? c}) => TextStyle(fontFamily: 'Judul', fontSize: u, fontWeight: w, height: 1.15, letterSpacing: -u * .015, color: c);

class H extends StatelessWidget {
  const H(this.x, {super.key, this.u = 22, this.atas = 28});
  final String x;
  final double u, atas;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: atas, bottom: 10),
        child: Semantics(header: true, child: Text(x, style: judul(u, w: FontWeight.w600, c: wr(context).tinta))),
      );
}

class Redup extends StatelessWidget {
  const Redup(this.x, {super.key, this.u = 15});
  final String x;
  final double u;
  @override
  Widget build(BuildContext context) => Text(x, style: TextStyle(color: wr(context).redup, fontSize: u, height: 1.45));
}

class Tombol extends StatelessWidget {
  const Tombol(this.x, this.f, {super.key, this.utama = false, this.bahaya = false, this.warna, this.penuh = true, this.tinggi = 50, this.u = 17});
  final String x;
  final VoidCallback? f;
  final bool utama, bahaya, penuh;
  final (Color, Color)? warna;
  final double tinggi, u;
  @override
  Widget build(BuildContext context) {
    final w = wr(context);
    final (l, d) = warna ?? (utama ? (Warna.kuning, Warna.diKuning) : bahaya ? (w.salahMuda, w.salah) : (w.unguMuda, w.tinta));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: penuh ? double.infinity : null,
        child: FilledButton(
          onPressed: f,
          style: FilledButton.styleFrom(
            backgroundColor: l, foregroundColor: d, disabledBackgroundColor: warna == null ? l.withValues(alpha: .5) : l, disabledForegroundColor: warna == null ? d.withValues(alpha: .55) : d,
            minimumSize: Size(0, tinggi), padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: TextStyle(fontFamily: 'Isi', fontWeight: FontWeight.w700, fontSize: u),
          ),
          child: Text(x, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class Baris extends StatelessWidget {
  const Baris(this.x, this.f, {super.key, this.kecil, this.kanan});
  final String x;
  final String? kecil, kanan;
  final VoidCallback? f;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: f,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: wr(context).garis))),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(x), if (kecil != null) Redup(kecil!, u: 14.5)])),
            if (kanan != null) Redup(kanan!),
          ]),
        ),
      );
}

class Pilih<T> extends StatelessWidget {
  const Pilih(this.l, this.v, this.f, {super.key});
  final List<(T, String)> l;
  final bool Function(T) v;
  final void Function(T) f;
  @override
  Widget build(BuildContext context) {
    final w = wr(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (k, x) in l)
          Semantics(
            selected: v(k),
            child: OutlinedButton(
              onPressed: () => f(k),
              style: OutlinedButton.styleFrom(
                backgroundColor: v(k) ? w.ungu : w.kartu, foregroundColor: v(k) ? Colors.white : w.tinta, side: BorderSide(color: v(k) ? w.ungu : w.garis, width: 1.5), minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), textStyle: const TextStyle(fontFamily: 'Isi', fontSize: 16),
              ),
              child: Text(x),
            ),
          ),
      ]),
    );
  }
}

Pilih setelan<T>(String k, List<(T, String)> l) => Pilih<T>(l, (x) => app.s[k] == x, (x) => app.setel({k: x}));

class Label extends StatelessWidget {
  const Label(this.x, {super.key, this.kecil});
  final String x;
  final String? kecil;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(x, style: const TextStyle(fontWeight: FontWeight.w700)), if (kecil != null) Redup(kecil!)]),
      );
}

class Kotak extends StatelessWidget {
  const Kotak(this.isi, {super.key, this.warna});
  final List<Widget> isi;
  final Color? warna;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: warna ?? wr(context).benarMuda, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: isi),
      );
}

/// Teks yang tiap katanya bisa diklik untuk melihat arti.
class KataTeks extends StatefulWidget {
  const KataTeks(this.x, this.f, {super.key, this.u = 18});
  final String x;
  final void Function(String kata, String kalimat) f;
  final double u;
  @override
  State<KataTeks> createState() => _KataTeksState();
}

class _KataTeksState extends State<KataTeks> {
  final _r = <TapGestureRecognizer>[];
  void _bersih() {
    for (final r in _r) {
      r.dispose();
    }
    _r.clear();
  }

  @override
  void dispose() {
    _bersih();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _bersih();
    final l = <InlineSpan>[];
    var n = 0;
    for (final m in RegExp("[A-Za-z]+(?:['’-][A-Za-z]+)*").allMatches(widget.x)) {
      if (m.start > n) l.add(TextSpan(text: widget.x.substring(n, m.start)));
      final r = TapGestureRecognizer()..onTap = () => widget.f(m[0]!, widget.x);
      _r.add(r);
      l.add(TextSpan(text: m[0], recognizer: r, mouseCursor: SystemMouseCursors.click));
      n = m.end;
    }
    l.add(TextSpan(text: widget.x.substring(n)));
    return Text.rich(TextSpan(children: l), style: TextStyle(fontSize: widget.u, height: 1.55, color: wr(context).tinta));
  }
}

Future<void> dialog(Widget Function(BuildContext) isi, {double lebar = 480}) async {
  app.telinga.batal();
  app.adaDialog = true;
  await showDialog<void>(
    context: navigator.currentContext!,
    builder: (_) => ListenableBuilder(
      listenable: app,
      builder: (c, _) => Dialog(
        backgroundColor: wr(c).kartu,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: lebar), child: SingleChildScrollView(padding: const EdgeInsets.all(26), child: DefaultTextStyle.merge(style: Theme.of(c).textTheme.bodyMedium, child: isi(c)))),
      ),
    ),
  );
  app.adaDialog = false;
  app.telinga.batal();
}

void tutup() => navigator.currentState!.pop();
