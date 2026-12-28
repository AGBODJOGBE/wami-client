import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';
import 'wami_icon.dart';

/// Ligne de trajet, élément signature de la v4 (reprend la route du logo).
///
/// « Toi » ─ ─ [moto · 14 min · ≈ 800 F] ─ ─ 📍 Fidjrossè
/// S'affiche partout où l'on va quelque part : publication, lieu, billet,
/// logement. Le prix est une estimation depuis la position (RG-66).
class RouteLine extends StatelessWidget {
  const RouteLine({super.key, required this.icon, required this.meta, required this.to, this.from = 'Toi'});

  /// Icône du moyen de transport ([WamiIcons.moto], [WamiIcons.car], [WamiIcons.bus]…).
  final String icon;

  /// « 14 min · ≈ 800 F »
  final String meta;
  final String to;
  final String from;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final label = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.ink);
    return Semantics(
      label: 'Trajet de $from à $to : $meta',
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.bg, border: Border.all(color: c.ink, width: 3)),
          ),
          const SizedBox(width: 6),
          Text(from, style: label),
          const SizedBox(width: 6),
          const Expanded(child: _Dashes()),
          Container(
            height: 30,
            padding: const EdgeInsets.fromLTRB(8, 0, 10, 0),
            decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: context.isDark ? 0.18 : 0.14), borderRadius: BorderRadius.circular(15)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WamiIcon(icon, size: 16, color: WamiColors.orange),
                const SizedBox(width: 5),
                Text(meta, style: label),
              ],
            ),
          ),
          const Expanded(child: _Dashes()),
          const SizedBox(width: 4),
          const WamiIcon(WamiIcons.pin, size: 18, color: WamiColors.orange, strokeWidth: 2.4),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(to, maxLines: 1, overflow: TextOverflow.ellipsis, style: label),
          ),
        ],
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final n = (box.maxWidth / 7).floor().clamp(1, 40);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < n; i++)
                Container(width: 3, height: 2.5, decoration: BoxDecoration(color: WamiColors.accent, borderRadius: BorderRadius.circular(2))),
            ],
          ),
        );
      },
    );
  }
}
