import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/adaptive/bar_action.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/wami_icon.dart';

/// Moment du ciel affiché en tête du Fil.
enum SkyPhase { day, evening, night }

/// Cotonou : le soleil se couche vers 18 h 30 toute l'année.
SkyPhase skyPhaseAt(DateTime t) {
  final h = t.hour + t.minute / 60;
  if (h >= 6.5 && h < 17) return SkyPhase.day;
  if (h >= 17 && h < 19) return SkyPhase.evening;
  return SkyPhase.night;
}

extension SkyPhaseLook on SkyPhase {
  List<Color> get sky => switch (this) {
        SkyPhase.day => const [Color(0xFF1F5FC4), Color(0xFF3F86DB), Color(0xFFF5A66E)],
        SkyPhase.evening => const [Color(0xFF2A1A3E), Color(0xFF7A3466), Color(0xFFF2894A)],
        SkyPhase.night => const [Color(0xFF070C1C), Color(0xFF14213D), Color(0xFF2A3766)],
      };

  Color get silhouette => switch (this) {
        SkyPhase.day => const Color(0xCC0E2A4A),
        SkyPhase.evening => const Color(0xFF1A1030),
        SkyPhase.night => const Color(0xFF02050F),
      };

  String get greeting => this == SkyPhase.day ? 'Bonjour' : 'Bonsoir';
  String get when => this == SkyPhase.day ? 'aujourd’hui' : 'ce soir';
}

/// En-tête du Fil : ciel qui suit l'heure, palmiers, « Cotonou » en Unbounded.
/// Se replie en barre fine (titre + boutons) quand on fait défiler.
class FeedSkyHeader extends SliverPersistentHeaderDelegate {
  FeedSkyHeader({
    required this.topPadding,
    required this.phase,
    required this.title,
    required this.place,
    required this.liveCount,
    required this.actions,
    required this.onPlaceTap,
  });

  final double topPadding;
  final SkyPhase phase;
  final String title;
  final String place;
  final int liveCount;
  final List<WamiBarAction> actions;
  final VoidCallback onPlaceTap;

  static const _expanded = 200.0;
  static const _collapsed = 60.0;

  @override
  double get maxExtent => topPadding + _expanded;

  @override
  double get minExtent => topPadding + _collapsed;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final big = (1 - t * 1.8).clamp(0.0, 1.0);
    final small = ((t - 0.55) / 0.45).clamp(0.0, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Ciel peint à sa taille dépliée et calé en haut : le repli le rogne.
            Positioned(top: 0, left: 0, right: 0, height: maxExtent, child: CustomPaint(painter: _SkyPainter(phase, decor: 1 - t))),
            if (big > 0)
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Opacity(
                  opacity: big,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(phase.greeting, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85))),
                      const SizedBox(height: 2),
                      Text(title, style: WamiText.brandXL.copyWith(fontSize: 36, color: Colors.white)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _PlacePill(label: '$place · ${phase.when}', onTap: onPlaceTap),
                          if (liveCount > 0) _LiveCount(text: '$liveCount lieux qui bougent'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: topPadding + 8,
              left: 20,
              right: 12,
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: Opacity(
                      opacity: small,
                      child: Text(title, style: WamiText.brandSmall.copyWith(color: Colors.white)),
                    ),
                  ),
                  for (final a in actions) Padding(padding: const EdgeInsets.only(left: 8), child: _GlassButton(action: a)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(FeedSkyHeader old) => true;
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.action});
  final WamiBarAction action;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: action.label,
      child: Semantics(
        button: true,
        label: action.label,
        excludeSemantics: true,
        child: Material(
          color: Colors.white.withValues(alpha: 0.16),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: action.onTap,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    WamiIcon(action.icon, size: 20, color: Colors.white),
                    if (action.badge)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: WamiColors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlacePill extends StatelessWidget {
  const _PlacePill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(width: 2),
              const Icon(Icons.expand_more, size: 18, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveCount extends StatelessWidget {
  const _LiveCount({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: WamiColors.accent,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: WamiColors.accent.withValues(alpha: 0.7), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    );
  }
}

/// Ciel dessiné : dégradé, soleil ou lune et étoiles, palmiers en silhouette.
class _SkyPainter extends CustomPainter {
  _SkyPainter(this.phase, {this.decor = 1});
  final SkyPhase phase;

  /// Opacité du soleil, de la lune et des palmiers (s'effacent au repli).
  final double decor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      rect,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: phase.sky).createShader(rect),
    );

    switch (phase) {
      case SkyPhase.day:
        _glow(canvas, Offset(w * 0.78, h * 0.40), 24, const Color(0xFFFFE6A8));
      case SkyPhase.evening:
        _glow(canvas, Offset(w * 0.70, h * 0.92), 34, const Color(0xFFFFD58A));
      case SkyPhase.night:
        final rnd = math.Random(7); // mêmes étoiles à chaque dessin
        final star = Paint();
        for (var i = 0; i < 30; i++) {
          star.color = Colors.white.withValues(alpha: 0.25 + rnd.nextDouble() * 0.5);
          canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.8), 0.5 + rnd.nextDouble() * 1.1, star);
        }
        final moon = Offset(w * 0.76, h * 0.42);
        canvas.saveLayer(rect, Paint());
        canvas.drawCircle(moon, 17, Paint()..color = const Color(0xFFF4EBD0).withValues(alpha: decor));
        canvas.drawCircle(moon + const Offset(8, -5), 15, Paint()..blendMode = BlendMode.clear);
        canvas.restore();
    }

    final ink = Paint()..color = phase.silhouette.withValues(alpha: phase.silhouette.a * decor);
    final ground = Path()
      ..moveTo(w * 0.45, h)
      ..quadraticBezierTo(w * 0.78, h - 20, w, h - 12)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(ground, ink);
    _palm(canvas, Offset(w * 0.88, h - 8), h * 0.60, -0.20, ink);
    _palm(canvas, Offset(w * 0.99, h - 4), h * 0.40, 0.10, ink);
  }

  void _glow(Canvas canvas, Offset c, double r, Color base) {
    final color = base.withValues(alpha: decor);
    canvas.drawCircle(c, r * 2.4, Paint()..shader = RadialGradient(colors: [base.withValues(alpha: 0.45 * decor), base.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: c, radius: r * 2.4)));
    canvas.drawCircle(c, r, Paint()..color = color);
  }

  void _palm(Canvas canvas, Offset base, double height, double lean, Paint p) {
    final top = base + Offset(height * lean, -height);
    final ctrl = base + Offset(height * lean * 0.2 - height * 0.08, -height * 0.5);
    final trunk = Path()
      ..moveTo(base.dx - 4, base.dy)
      ..quadraticBezierTo(ctrl.dx - 2, ctrl.dy, top.dx - 1.5, top.dy)
      ..lineTo(top.dx + 1.5, top.dy)
      ..quadraticBezierTo(ctrl.dx + 2, ctrl.dy, base.dx + 4, base.dy)
      ..close();
    canvas.drawPath(trunk, p);

    final r = height * 0.45;
    for (final a in const [-3.0, -2.5, -1.95, -1.25, -0.65, -0.15]) {
      final tip = top + Offset(math.cos(a) * r, math.sin(a) * r * 0.45 + math.cos(a).abs() * r * 0.40);
      final dir = tip - top;
      final normal = Offset(-dir.dy, dir.dx) / dir.distance * (r * 0.13);
      final mid = (top + tip) / 2 + Offset(0, -r * 0.16);
      final leaf = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(mid.dx + normal.dx, mid.dy + normal.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(mid.dx - normal.dx * 0.3, mid.dy - normal.dy * 0.3, top.dx, top.dy)
        ..close();
      canvas.drawPath(leaf, p);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.phase != phase || old.decor != decor;
}
