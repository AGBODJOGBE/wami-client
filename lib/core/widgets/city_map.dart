import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';

/// Carte stylisée de Cotonou (lagune, océan, grands axes) dessinée en local.
///
/// Sert de fond aux écrans Carte, Course, Radar du bus et Suivi de livraison
/// en attendant le fournisseur de cartes (à valider : Mapbox, Google Maps ou
/// OpenStreetMap). Les positions sont en fractions (0–1) de la zone affichée.
class CityMap extends StatelessWidget {
  const CityMap({super.key, this.route, this.progress = 1, this.children = const []});

  /// Tracé d'un trajet (points en fractions).
  final List<Offset>? route;

  /// Part du trajet déjà parcourue (0–1), dessinée en orange plein.
  final double progress;

  /// Marqueurs posés par-dessus (voir [MapMarker]).
  final List<MapMarker> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter(dark: context.isDark, route: route, progress: progress))),
            for (final m in children)
              Positioned(
                left: m.at.dx * size.width - m.size.width / 2,
                top: m.at.dy * size.height - m.size.height / 2,
                width: m.size.width,
                height: m.size.height,
                child: m.child,
              ),
          ],
        );
      },
    );
  }
}

class MapMarker {
  const MapMarker({required this.at, required this.child, this.size = const Size(44, 44)});
  final Offset at;
  final Widget child;
  final Size size;
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.dark, this.route, this.progress = 1});
  final bool dark;
  final List<Offset>? route;
  final double progress;

  @override
  void paint(Canvas canvas, Size s) {
    final land = dark ? const Color(0xFF0F1A31) : const Color(0xFFEFEDE6);
    final water = dark ? const Color(0xFF123352) : const Color(0xFFC9E2E6);
    final road = dark ? const Color(0xFF1E2B4A) : Colors.white;
    final park = dark ? const Color(0xFF13293A) : const Color(0xFFDCE8D5);
    canvas.drawRect(Offset.zero & s, Paint()..color = land);

    Offset p(double x, double y) => Offset(x * s.width, y * s.height);

    // Océan au sud, lagune et lac Nokoué au nord-est.
    final ocean = Path()
      ..moveTo(0, s.height * .86)
      ..quadraticBezierTo(s.width * .5, s.height * .8, s.width, s.height * .84)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(ocean, Paint()..color = water);
    final lagoon = Path()
      ..moveTo(s.width * .58, 0)
      ..quadraticBezierTo(s.width * .62, s.height * .3, s.width * .55, s.height * .55)
      ..quadraticBezierTo(s.width * .52, s.height * .7, s.width * .6, s.height * .82)
      ..lineTo(s.width * .68, s.height * .82)
      ..quadraticBezierTo(s.width * .62, s.height * .66, s.width * .66, s.height * .5)
      ..quadraticBezierTo(s.width * .74, s.height * .25, s.width * .7, 0)
      ..close();
    canvas.drawPath(lagoon, Paint()..color = water);
    canvas.drawOval(Rect.fromLTWH(s.width * .66, -s.height * .08, s.width * .5, s.height * .3), Paint()..color = water);

    // Parcs.
    for (final r in [Rect.fromLTWH(s.width * .12, s.height * .2, s.width * .18, s.height * .1), Rect.fromLTWH(s.width * .32, s.height * .58, s.width * .14, s.height * .08)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), Paint()..color = park);
    }

    // Grands axes.
    final main = Paint()
      ..color = road
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final minor = Paint()
      ..color = road
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(0, .74), p(1, .7), main);
    canvas.drawLine(p(.08, .05), p(.5, .78), main);
    canvas.drawLine(p(0, .42), p(.6, .4), main);
    canvas.drawLine(p(.6, .45), p(1, .5), main);
    for (var i = 1; i < 9; i++) {
      canvas.drawLine(p(i / 9, .08), p(i / 9 - .03, .8), minor);
    }
    for (var j = 1; j < 7; j++) {
      canvas.drawLine(p(0, j / 8), p(.55, j / 8 + .02), minor);
    }

    final r = route;
    if (r != null && r.length > 1) {
      final path = Path()..moveTo(p(r.first.dx, r.first.dy).dx, p(r.first.dx, r.first.dy).dy);
      for (final o in r.skip(1)) {
        final q = p(o.dx, o.dy);
        path.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = WamiColors.orange.withValues(alpha: 0.35)
          ..strokeWidth = 6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * math.max(0, math.min(1, progress))),
        Paint()
          ..color = WamiColors.orange
          ..strokeWidth = 6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.dark != dark || old.progress != progress || old.route != route;
}

/// Position le long d'un trajet (fractions), pour placer un véhicule.
Offset pointAlong(List<Offset> route, double t) {
  if (route.length < 2) return route.first;
  final lengths = <double>[];
  var total = 0.0;
  for (var i = 0; i < route.length - 1; i++) {
    final l = (route[i + 1] - route[i]).distance;
    lengths.add(l);
    total += l;
  }
  var d = t.clamp(0.0, 1.0) * total;
  for (var i = 0; i < lengths.length; i++) {
    if (d <= lengths[i]) return Offset.lerp(route[i], route[i + 1], d / lengths[i])!;
    d -= lengths[i];
  }
  return route.last;
}

/// Pastille de lieu sur la carte (photo ronde + halo d'affluence).
class PlacePin extends StatelessWidget {
  const PlacePin({super.key, required this.child, this.halo, this.selected = false, this.onTap, this.label});
  final Widget child;
  final Color? halo;
  final bool selected;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.18 : 1,
          duration: const Duration(milliseconds: 200),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? WamiColors.orange : c.bg, width: 3),
              boxShadow: [
                if (halo != null) BoxShadow(color: halo!.withValues(alpha: 0.45), blurRadius: 18, spreadRadius: 6),
                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: ClipOval(child: child),
          ),
        ),
      ),
    );
  }
}

/// Point bleu « vous êtes ici ».
class MeDot extends StatelessWidget {
  const MeDot({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF2F7CF6).withValues(alpha: 0.2)),
      alignment: Alignment.center,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF2F7CF6), border: Border.all(color: Colors.white, width: 3)),
      ),
    );
  }
}
