import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';

/// Quatre barres d'affluence (0 à 4 pleines). Toujours accompagnées d'un
/// libellé lisible (« Animé »), jamais seules.
class CrowdBars extends StatelessWidget {
  const CrowdBars({super.key, required this.level, this.onPhoto = false});

  /// 0 (vide) à 4 (bondé).
  final int level;

  /// Sur une photo sombre : barres vides en blanc translucide.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final empty = onPhoto ? Colors.white.withValues(alpha: 0.35) : c.line;
    return ExcludeSemantics(
      child: SizedBox(
        height: 16,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.only(right: 3),
                width: 5,
                height: 6 + i * 3.4,
                decoration: BoxDecoration(color: i < level ? WamiColors.accent : empty, borderRadius: BorderRadius.circular(2)),
              ),
          ],
        ),
      ),
    );
  }
}
