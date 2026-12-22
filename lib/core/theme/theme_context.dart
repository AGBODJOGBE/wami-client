import 'package:flutter/material.dart';

import 'wami_colors.dart';

extension WamiThemeContext on BuildContext {
  /// Couleurs WAMI du thème courant (clair ou sombre).
  WamiColors get wami => Theme.of(this).extension<WamiColors>() ?? WamiColors.light;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// `true` pour le rendu iPhone. Suit la plateforme du thème, ce qui permet
  /// de forcer l'un ou l'autre rendu dans les tests et dans la galerie.
  bool get isCupertino {
    final p = Theme.of(this).platform;
    return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
  }

  /// L'utilisateur a demandé de réduire les animations (réglage du téléphone).
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
