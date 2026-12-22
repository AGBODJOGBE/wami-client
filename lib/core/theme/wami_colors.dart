import 'package:flutter/material.dart';

/// Couleurs WAMI (direction B du prototype), en clair et en sombre.
/// Lire avec `context.wami` (voir `theme_context.dart`).
@immutable
class WamiColors extends ThemeExtension<WamiColors> {
  const WamiColors({
    required this.bg,
    required this.bg2,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.tint,
    required this.glass,
    required this.glassBorder,
    required this.glassFill,
    required this.road,
    required this.mapBlock,
    required this.mapStreet,
    required this.mapTree,
  });

  /// Orange de marque (boutons principaux, tracé du logo).
  static const orange = Color(0xFFF25C05);

  /// Orange clair (anneaux de stories, accents).
  static const accent = Color(0xFFFF7A2E);

  /// Bleu nuit de marque (points du logo, texte sur orange).
  static const nuit = Color(0xFF14213D);

  /// Bleu du passager sur l'illustration de la moto.
  static const passenger = Color(0xFF3E5A8A);

  /// Couleur du texte cliquable : orange foncé en clair (contraste AA), orange pâle en sombre.
  final Color tint;
  final Color bg;
  final Color bg2;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;

  /// Surfaces en verre (iOS) : remplissage translucide et bord clair.
  final Color glass;
  final Color glassBorder;

  /// Fond des champs, segments et puces inactives.
  final Color glassFill;

  /// Plan de ville de l'intro animée.
  final Color road;
  final Color mapBlock;
  final Color mapStreet;
  final Color mapTree;

  static const light = WamiColors(
    bg: Color(0xFFFFFFFF),
    bg2: Color(0xFFF2F2F7),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    muted: Color(0xFF6C6C70),
    line: Color(0x293C3C43),
    tint: Color(0xFFB84300),
    glass: Color(0xB8FFFFFF),
    glassBorder: Color(0xD9FFFFFF),
    glassFill: Color(0x24787880),
    road: Color(0xFFE4E0DA),
    mapBlock: Color(0xFFF7F5F1),
    mapStreet: Color(0xFFF1EFEB),
    mapTree: Color(0xFFDCEBD7),
  );

  static const dark = WamiColors(
    bg: Color(0xFF000000),
    bg2: Color(0xFF1C1C1E),
    card: Color(0xFF1C1C1E),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFAEAEB2),
    line: Color(0x8C545458),
    tint: Color(0xFFFFA463),
    glass: Color(0x9E1E1E20),
    glassBorder: Color(0x24FFFFFF),
    glassFill: Color(0x24FFFFFF),
    road: Color(0xFF2C2C30),
    mapBlock: Color(0xFF141416),
    mapStreet: Color(0xFF1A1A1C),
    mapTree: Color(0xFF17271C),
  );

  @override
  WamiColors copyWith({
    Color? bg,
    Color? bg2,
    Color? card,
    Color? ink,
    Color? muted,
    Color? line,
    Color? tint,
    Color? glass,
    Color? glassBorder,
    Color? glassFill,
    Color? road,
    Color? mapBlock,
    Color? mapStreet,
    Color? mapTree,
  }) {
    return WamiColors(
      bg: bg ?? this.bg,
      bg2: bg2 ?? this.bg2,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      tint: tint ?? this.tint,
      glass: glass ?? this.glass,
      glassBorder: glassBorder ?? this.glassBorder,
      glassFill: glassFill ?? this.glassFill,
      road: road ?? this.road,
      mapBlock: mapBlock ?? this.mapBlock,
      mapStreet: mapStreet ?? this.mapStreet,
      mapTree: mapTree ?? this.mapTree,
    );
  }

  @override
  WamiColors lerp(ThemeExtension<WamiColors>? other, double t) {
    if (other is! WamiColors) return this;
    return WamiColors(
      bg: Color.lerp(bg, other.bg, t)!,
      bg2: Color.lerp(bg2, other.bg2, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      road: Color.lerp(road, other.road, t)!,
      mapBlock: Color.lerp(mapBlock, other.mapBlock, t)!,
      mapStreet: Color.lerp(mapStreet, other.mapStreet, t)!,
      mapTree: Color.lerp(mapTree, other.mapTree, t)!,
    );
  }
}
