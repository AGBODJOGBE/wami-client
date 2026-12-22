import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';

/// Choix exclusif court (« Pour vous / Abonnements »).
/// iPhone : contrôle segmenté glissant. Android : `SegmentedButton` Material 3.
class WamiSegmented<T extends Object> extends StatelessWidget {
  const WamiSegmented({super.key, required this.values, required this.labels, required this.selected, required this.onChanged});

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    if (context.isCupertino) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: selected,
          backgroundColor: c.glassFill,
          thumbColor: context.isDark ? const Color(0xFF636366) : Colors.white,
          onValueChanged: (v) {
            if (v != null) onChanged(v);
          },
          children: {
            for (var i = 0; i < values.length; i++)
              values[i]: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Text(labels[i], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink)),
              ),
          },
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (var i = 0; i < values.length; i++) ButtonSegment<T>(value: values[i], label: Text(labels[i])),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onChanged(s.first),
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: WamiColors.orange.withValues(alpha: 0.14),
          selectedForegroundColor: c.tint,
          side: BorderSide(color: c.line),
        ),
      ),
    );
  }
}
