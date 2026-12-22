import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/wami_colors.dart';
import 'intro_timeline.dart';

/// Dessine l'intro : rues vues du ciel, tracé orange, moto, points du logo.
class IntroPainter extends CustomPainter {
  IntroPainter({required this.t, required this.colors, required this.dark, required this.anchor});

  /// Temps écoulé en secondes.
  final double t;
  final WamiColors colors;
  final bool dark;

  /// Position du centre de la caméra à l'écran (fraction de la taille).
  final Offset anchor;

  static final Path _w = () {
    final p = Path()..moveTo(IntroTimeline.points.first.dx, IntroTimeline.points.first.dy);
    for (final o in IntroTimeline.points.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final (focus, scale) = IntroTimeline.camera(t);
    final center = Offset(size.width * anchor.dx, size.height * anchor.dy);
    final mapAlpha = IntroTimeline.mapOpacity(t);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-focus.dx, -focus.dy);

    if (mapAlpha > 0) _city(canvas, mapAlpha);

    // Tracé orange (= le logo à la fin).
    final f = IntroTimeline.ride(t);
    if (f > 0) {
      final metric = _w.computeMetrics().first;
      final part = metric.extractPath(0, metric.length * f);
      canvas.drawPath(
        part,
        Paint()
          ..color = WamiColors.orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = IntroTimeline.trailWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final dotColor = dark ? const Color(0xFFF4F1EC) : WamiColors.nuit;
    final start = IntroTimeline.points.first;
    canvas.drawCircle(start, 7.8, Paint()..color = dotColor);

    final endScale = IntroTimeline.endDotScale(t);
    if (endScale > 0) {
      canvas.drawCircle(IntroTimeline.points.last, 28.6 * endScale, Paint()..color = dotColor);
    }

    final motoAlpha = IntroTimeline.motoOpacity(t);
    if (motoAlpha > 0) {
      final pos = IntroTimeline.positionAt(f);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(IntroTimeline.headingAt(f));
      canvas.scale(IntroTimeline.motoScale(t));
      _motoTop(canvas, motoAlpha);
      canvas.restore();
    }
    canvas.restore();

    // Bords qui se fondent dans le fond, comme un masque radial.
    if (mapAlpha > 0) {
      final rect = Offset.zero & size;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(anchor.dx * 2 - 1, anchor.dy * 2 - 1 + 0.06),
            radius: 0.95,
            colors: [colors.bg.withValues(alpha: 0), colors.bg.withValues(alpha: 0), colors.bg],
            stops: const [0, 0.45, 0.85],
          ).createShader(rect),
      );
    }
  }

  void _city(Canvas canvas, double alpha) {
    Color a(Color c) => c.withValues(alpha: c.a * alpha);

    final block = Paint()..color = a(colors.mapBlock);
    const blocks = [
      Rect.fromLTWH(-92, -40, 108, 70), Rect.fromLTWH(150, -40, 58, 70), Rect.fromLTWH(246, -40, 106, 70),
      Rect.fromLTWH(-92, 70, 108, 76), Rect.fromLTWH(246, 182, 106, 62), Rect.fromLTWH(-92, 182, 108, 62),
      Rect.fromLTWH(52, 182, 60, 62), Rect.fromLTWH(390, 70, 92, 76), Rect.fromLTWH(390, -140, 92, 70),
      Rect.fromLTWH(-230, 70, 102, 76),
    ];
    for (final r in blocks) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), block);
    }

    final tree = Paint()..color = a(colors.mapTree);
    const trees = [(-70.0, 120.0, 9.0), (-40.0, 128.0, 7.0), (280.0, 200.0, 9.0), (300.0, 222.0, 7.0), (420.0, 100.0, 8.0), (-180.0, 96.0, 8.0), (180.0, 10.0, 7.0)];
    for (final (x, y, r) in trees) {
      canvas.drawCircle(Offset(x, y), r, tree);
    }

    final street = Paint()
      ..color = a(colors.mapStreet)
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;
    for (final y in [-150.0, -55.0, 47.0, 164.0, 262.0, 360.0]) {
      canvas.drawLine(Offset(-420, y), Offset(680, y), street);
    }
    for (final x in [-250.0, -110.0, 34.0, 130.0, 226.0, 370.0, 500.0]) {
      canvas.drawLine(Offset(x, -420), Offset(x, 620), street);
    }
    canvas.drawLine(const Offset(-420, 520), const Offset(640, -260), street);

    canvas.drawPath(
      _w,
      Paint()
        ..color = a(colors.road)
        ..style = PaintingStyle.stroke
        ..strokeWidth = IntroTimeline.roadWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Marquage au sol en pointillés.
    final lane = Paint()
      ..color = a(dark ? const Color(0xFF3A3A3F) : Colors.white)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    for (final m in _w.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 13) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), lane);
      }
    }
  }

  /// Moto vue du dessus (zémidjan WAMI), 18 × 38 dans le repère du monde,
  /// centrée sur l'origine et tournée vers le haut.
  void _motoTop(Canvas canvas, double alpha) {
    Paint p(Color c) => Paint()..color = c.withValues(alpha: c.a * alpha);
    canvas.save();
    canvas.scale(18 / 28, 38 / 60);
    canvas.translate(-14, -30);

    // Ombre portée.
    canvas.drawRRect(
      RRect.fromLTRBR(2, 2, 26, 60, const Radius.circular(10)),
      Paint()
        ..color = WamiColors.nuit.withValues(alpha: 0.25 * alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    canvas.drawRRect(RRect.fromLTRBR(11, 0, 17, 12, const Radius.circular(3)), p(WamiColors.nuit));
    canvas.drawRRect(RRect.fromLTRBR(12, 1, 16, 3.4, const Radius.circular(1.2)), p(const Color(0xFFFFE7A3)));
    canvas.drawRRect(RRect.fromLTRBR(1, 12, 27, 15, const Radius.circular(1.5)), p(WamiColors.nuit));
    canvas.drawOval(Rect.fromCenter(center: const Offset(14, 21), width: 13, height: 16), p(WamiColors.orange));
    canvas.drawOval(Rect.fromCenter(center: const Offset(14, 27), width: 22, height: 12), p(WamiColors.nuit));
    canvas.drawCircle(const Offset(14, 25), 5.6, p(WamiColors.accent));
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(14, 25.4), radius: 4.2),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      p(WamiColors.nuit)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(14, 38), width: 20, height: 11.2), p(WamiColors.passenger));
    canvas.drawCircle(const Offset(14, 37), 5, p(Colors.white));
    canvas.drawRRect(RRect.fromLTRBR(9, 43, 19, 48, const Radius.circular(2.5)), p(WamiColors.orange));
    canvas.drawRRect(RRect.fromLTRBR(11, 47, 17, 59, const Radius.circular(3)), p(WamiColors.nuit));
    canvas.drawRRect(RRect.fromLTRBR(11.5, 56.5, 16.5, 58.5, const Radius.circular(1)), p(const Color(0xFFE0482A)));
    canvas.restore();
  }

  @override
  bool shouldRepaint(IntroPainter old) => old.t != t || old.dark != dark || old.colors != colors;
}
