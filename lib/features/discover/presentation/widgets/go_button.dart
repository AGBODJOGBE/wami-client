import 'package:flutter/material.dart';

import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/utils/format.dart';

/// Bouton signature « Y aller · 1 500 F » : du contenu à la course en un geste.
class GoButton extends StatelessWidget {
  const GoButton({super.key, required this.price, required this.onTap, this.label = 'Y aller'});
  final int price;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WamiColors.accent,
      shape: const StadiumBorder(),
      elevation: 4,
      shadowColor: WamiColors.orange.withValues(alpha: 0.45),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          WamiHaptics.confirm(context);
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Text('$label · ${Fmt.fcfa(price)}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: WamiColors.nuit)),
        ),
      ),
    );
  }
}
