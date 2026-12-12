import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The FairGram mark: a gold coin with a balance scale on it (a fair
/// weighing between two people). Drawn in code, so it is sharp at any size
/// and needs no image file. Decorative: screen readers skip it, because
/// the app name is always written next to it.
class FairGramMark extends StatelessWidget {
  const FairGramMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MarkPainter(
            gold: scheme.primary,
            light: Color.lerp(scheme.primary, Colors.white, 0.45)!,
            deep: Color.lerp(scheme.primary, Colors.black, 0.35)!,
            ink: scheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.gold,
    required this.light,
    required this.deep,
    required this.ink,
  });

  final Color gold;
  final Color light;
  final Color deep;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final r = s / 2;

    // The coin: a light-to-deep gold gradient with a thin bright rim.
    final coin = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, gold, deep],
          stops: const [0, 0.55, 1],
        ).createShader(coin),
    );
    canvas.drawCircle(
      c,
      r * 0.86,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = ink.withValues(alpha: 0.35),
    );

    // The balance: post, beam, two strings and two pans.
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.045
      ..color = ink;
    final fill = Paint()..color = ink;

    final top = c.dy - r * 0.42;
    final beamY = c.dy - r * 0.28;
    final baseY = c.dy + r * 0.48;
    final halfBeam = r * 0.5;

    canvas.drawLine(Offset(c.dx, top), Offset(c.dx, baseY), stroke);
    canvas.drawLine(
      Offset(c.dx - r * 0.22, baseY),
      Offset(c.dx + r * 0.22, baseY),
      stroke,
    );
    canvas.drawCircle(Offset(c.dx, top), s * 0.035, fill);
    canvas.drawLine(
      Offset(c.dx - halfBeam, beamY),
      Offset(c.dx + halfBeam, beamY),
      stroke,
    );

    for (final side in [-1, 1]) {
      final x = c.dx + side * halfBeam;
      final panY = beamY + r * 0.36;
      final thin = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.022
        ..color = ink;
      canvas.drawLine(Offset(x, beamY), Offset(x - r * 0.16, panY), thin);
      canvas.drawLine(Offset(x, beamY), Offset(x + r * 0.16, panY), thin);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(x, panY),
          width: r * 0.4,
          height: r * 0.22,
        ),
        0,
        math.pi,
        true,
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.gold != gold ||
      old.light != light ||
      old.deep != deep ||
      old.ink != ink;
}
