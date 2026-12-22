import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';

enum MotoAccessory { sms, pin }

/// Écran d'attente WAMI : fond flouté et moto qui roule sur place
/// (envoi du code, vérification, recherche…). Même rendu sur les deux systèmes.
class MotoLoaderOverlay extends StatelessWidget {
  const MotoLoaderOverlay({super.key, required this.title, required this.subtitle, this.accessory = MotoAccessory.sms});
  final String title;
  final String subtitle;
  final MotoAccessory accessory;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      liveRegion: true,
      label: '$title $subtitle',
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: ColoredBox(
          color: c.bg.withValues(alpha: 0.55),
          child: Center(
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MotoRunning(accessory: accessory),
                  const SizedBox(height: 6),
                  Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 14, color: c.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moto vue de côté, conducteur et passager, qui roule sur place.
class MotoRunning extends StatefulWidget {
  const MotoRunning({super.key, this.accessory = MotoAccessory.sms, this.width = 220});
  final MotoAccessory accessory;
  final double width;

  @override
  State<MotoRunning> createState() => _MotoRunningState();
}

class _MotoRunningState extends State<MotoRunning> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.width * 0.6,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          painter: MotoSidePainter(t: _ctrl.value, accessory: widget.accessory, dark: context.isDark, muted: context.wami.muted),
        ),
      ),
    );
  }
}

/// Dessin vectoriel repris du prototype (grille 200 × 120).
class MotoSidePainter extends CustomPainter {
  MotoSidePainter({required this.t, required this.accessory, required this.dark, required this.muted});
  final double t;
  final MotoAccessory accessory;
  final bool dark;
  final Color muted;

  static const _spoke = Color(0xFF8A93A6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 120);
    final line = dark ? const Color(0xFFC9CED8) : WamiColors.nuit;

    // Route qui défile.
    final road = Paint()
      ..color = muted.withValues(alpha: 0.5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final shift = (t * 4 % 1) * 30;
    for (var x = -40.0 - shift; x < 240; x += 30) {
      canvas.drawLine(Offset(x, 112), Offset(x + 16, 112), road);
    }

    // Traits de vitesse.
    const speed = [(6.0, 60.0, 28.0, 0.0), (0.0, 74.0, 26.0, .33), (12.0, 46.0, 18.0, .66)];
    for (final (x, y, w, delay) in speed) {
      final p = (t * 3 + delay) % 1;
      final dx = lerpDouble(14, -18, p)!;
      final a = p < .4 ? p / .4 : 1 - (p - .4) / .6;
      final paint = Paint()
        ..color = WamiColors.accent.withValues(alpha: a)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x + dx, y), Offset(x + w + dx, y), paint);
    }

    // Moto (léger rebond).
    final bob = -2 * (0.5 - 0.5 * math.cos(t * 2 * math.pi * 5.6));
    canvas.save();
    canvas.translate(0, bob);

    final angle = t * 2 * math.pi * 4;
    for (final cx in [58.0, 146.0]) {
      canvas.drawCircle(Offset(cx, 92), 15, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = line);
      canvas.save();
      canvas.translate(cx, 92);
      canvas.rotate(angle);
      final sp = Paint()
        ..color = _spoke
        ..strokeWidth = 2;
      canvas.drawLine(const Offset(-9, 0), const Offset(9, 0), sp);
      canvas.drawLine(const Offset(0, -9), const Offset(0, 9), sp);
      canvas.drawCircle(Offset.zero, 3.2, Paint()..color = _spoke);
      canvas.restore();
    }

    final body = Path()
      ..moveTo(46, 80)
      ..quadraticBezierTo(56, 64, 86, 66)
      ..lineTo(120, 64)
      ..quadraticBezierTo(138, 62, 148, 76)
      ..lineTo(152, 86)
      ..quadraticBezierTo(120, 90, 98, 88)
      ..lineTo(54, 88)
      ..close();
    canvas.drawPath(body, Paint()..color = WamiColors.orange);

    final seat = Path()
      ..moveTo(74, 66)
      ..quadraticBezierTo(88, 58, 112, 62)
      ..lineTo(114, 68)
      ..quadraticBezierTo(92, 68, 74, 70)
      ..close();
    canvas.drawPath(seat, Paint()..color = WamiColors.nuit);

    final thick = Paint()
      ..color = line
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(138, 54), const Offset(150, 92), thick);
    canvas.drawLine(const Offset(130, 52), const Offset(146, 52), thick);
    canvas.drawCircle(const Offset(152, 68), 4, Paint()..color = const Color(0xFFFFE7A3));

    // Passager.
    final passenger = Path()
      ..moveTo(84, 64)
      ..quadraticBezierTo(80, 44, 92, 36)
      ..lineTo(100, 36)
      ..quadraticBezierTo(108, 46, 104, 64)
      ..close();
    canvas.drawPath(passenger, Paint()..color = WamiColors.passenger);
    canvas.drawCircle(const Offset(96, 28), 10, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(96, 28), 10, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFD7DCE5));

    // Conducteur, casque orange WAMI.
    final driver = Path()
      ..moveTo(104, 62)
      ..quadraticBezierTo(100, 40, 114, 32)
      ..lineTo(122, 33)
      ..quadraticBezierTo(130, 44, 126, 60)
      ..close();
    canvas.drawPath(driver, Paint()..color = WamiColors.nuit);
    final arm = Path()
      ..moveTo(120, 42)
      ..quadraticBezierTo(132, 46, 138, 54);
    canvas.drawPath(arm, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = WamiColors.nuit);
    canvas.drawCircle(const Offset(120, 22), 11, Paint()..color = WamiColors.accent);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(122, 18, 134, 25, topRight: const Radius.circular(3.5), bottomRight: const Radius.circular(3.5)),
      Paint()..color = WamiColors.nuit,
    );
    canvas.restore();

    // Accessoire : bulle SMS ou repère de carte.
    if (accessory == MotoAccessory.sms) {
      final bubble = RRect.fromLTRBR(146, 2, 196, 32, const Radius.circular(15));
      canvas.drawRRect(bubble, Paint()..color = Colors.white);
      canvas.drawRRect(bubble, Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFE7E2DA));
      final tail = Path()
        ..moveTo(156, 30)
        ..relativeLineTo(-6, 9)
        ..relativeLineTo(13, -7)
        ..close();
      canvas.drawPath(tail, Paint()..color = Colors.white);
      for (var i = 0; i < 3; i++) {
        final p = (t * 2 - i * 0.17) % 1;
        final dy = p < .3 ? -4 * math.sin(p / .3 * math.pi) : 0.0;
        canvas.drawCircle(Offset(160 + i * 11.0, 17 + dy), 3.4, Paint()..color = WamiColors.orange);
      }
    } else {
      final p = (t * 1.8) % 1;
      final dy = -6 * (1 - Curves.elasticOut.transform(p));
      canvas.save();
      canvas.translate(0, dy);
      final pin = Path()
        ..moveTo(171, 40)
        ..cubicTo(171, 40, 157, 26, 157, 16)
        ..arcToPoint(const Offset(185, 16), radius: const Radius.circular(14))
        ..cubicTo(185, 26, 171, 40, 171, 40)
        ..close();
      canvas.drawPath(pin, Paint()..color = dark ? const Color(0xFFF4F1EC) : WamiColors.nuit);
      canvas.drawCircle(const Offset(171, 16), 5.4, Paint()..color = WamiColors.accent);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MotoSidePainter old) => old.t != t || old.dark != dark || old.accessory != accessory;
}
