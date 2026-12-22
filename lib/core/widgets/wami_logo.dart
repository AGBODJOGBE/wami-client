import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/wami_text.dart';

/// Symbole WAMI (le W « piste ») suivi du mot WAMI.
class WamiLogo extends StatelessWidget {
  const WamiLogo({super.key, this.onDark = false, this.size = 24});

  /// `true` sur une photo ou un fond sombre : points et texte en blanc.
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'WAMI',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(onDark ? 'assets/logos/symbole-blanc.svg' : 'assets/logos/symbole-orange.svg', height: size),
            const SizedBox(width: 8),
            Text('WAMI', style: WamiText.brandSmall.copyWith(color: onDark ? Colors.white : null, fontSize: size * 0.8)),
          ],
        ),
      ),
    );
  }
}
