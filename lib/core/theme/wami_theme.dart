import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'wami_colors.dart';

/// Thèmes Material 3 de WAMI. Une seule identité ; les comportements propres
/// à chaque système (transitions, défilement, composants) sont réglés ici et
/// dans `core/adaptive`.
abstract final class WamiTheme {
  static ThemeData light({TargetPlatform? platform}) => _build(WamiColors.light, Brightness.light, platform);
  static ThemeData dark({TargetPlatform? platform}) => _build(WamiColors.dark, Brightness.dark, platform);

  static ThemeData _build(WamiColors c, Brightness brightness, TargetPlatform? platform) {
    final scheme = ColorScheme.fromSeed(
      seedColor: WamiColors.orange,
      brightness: brightness,
    ).copyWith(
      primary: WamiColors.orange,
      onPrimary: Colors.white,
      secondary: WamiColors.accent,
      onSecondary: WamiColors.nuit,
      surface: c.bg,
      onSurface: c.ink,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.bg2,
      surfaceContainer: c.bg2,
      surfaceContainerHigh: c.card,
      outline: c.line,
      outlineVariant: c.line,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      platform: platform,
      scaffoldBackgroundColor: c.bg,
      // Pas de famille fixée : police du système sur chaque plateforme.
      extensions: [c],
    );

    return base.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // Android 14+ : geste retour prédictif ; versions antérieures : zoom Material.
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          // iPhone : glissement latéral et retour par balayage depuis le bord.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: WamiColors.orange,
        scaffoldBackgroundColor: c.bg,
        barBackgroundColor: c.glass,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: WamiColors.orange,
        selectionColor: WamiColors.accent.withValues(alpha: 0.3),
        selectionHandleColor: WamiColors.orange,
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 0.5, space: 0.5),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(color: c.bg, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: c.line, width: 2),
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? WamiColors.orange : Colors.transparent),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? WamiColors.orange : null),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: WamiColors.orange),
    );
  }
}
