import 'package:flutter/material.dart';

import '../adaptive/haptics.dart';
import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';
import 'wami_icon.dart';

/// Choix d'une quantité (pass, plats, places) : − 2 +.
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged, this.max = 10, required this.label});
  final int value;
  final ValueChanged<int> onChanged;
  final int max;

  /// Pour les lecteurs d'écran (« Pass samedi 27 »).
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    Widget btn(String icon, String l, bool enabled, int next) => Semantics(
          button: true,
          enabled: enabled,
          label: l,
          child: InkWell(
            onTap: enabled
                ? () {
                    WamiHaptics.tap(context);
                    onChanged(next);
                  }
                : null,
            customBorder: const CircleBorder(),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: enabled ? (icon == WamiIcons.plus ? WamiColors.orange : c.glassFill) : c.glassFill.withValues(alpha: 0.4)),
              child: Center(child: WamiIcon(icon, size: 16, strokeWidth: 2.4, color: icon == WamiIcons.plus && enabled ? Colors.white : c.ink)),
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value > 0) ...[
          btn(WamiIcons.minus, 'Retirer un $label', true, value - 1),
          SizedBox(width: 30, child: Text('$value', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.ink))),
        ],
        btn(WamiIcons.plus, 'Ajouter un $label', value < max, value + 1),
      ],
    );
  }
}
