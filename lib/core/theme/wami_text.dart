import 'package:flutter/material.dart';

/// Styles de texte WAMI.
///
/// - Le texte courant et les titres de navigation utilisent la police du
///   système (SF Pro sur iPhone, Roboto sur Android) : on ne fixe pas de famille.
/// - Les titres de marque (bienvenue, intro, grandes étapes) utilisent Unbounded.
abstract final class WamiText {
  static const brandFamily = 'Unbounded';

  /// Mot « WAMI » et grands titres de marque.
  static const brandXL = TextStyle(fontFamily: brandFamily, fontSize: 40, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: 0.8);

  /// Titre d'une étape (« Trouvez où sortir… », « Entrez le code »).
  static const brandTitle = TextStyle(fontFamily: brandFamily, fontSize: 28, height: 1.18, fontWeight: FontWeight.w700, letterSpacing: -0.5);

  /// Petit logo texte.
  static const brandSmall = TextStyle(fontFamily: brandFamily, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 0.4);

  /// Grand titre de page (« Cotonou » sur le Fil), comme les apps du système.
  static const largeTitle = TextStyle(fontSize: 34, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: 0.3);

  static const title2 = TextStyle(fontSize: 22, height: 1.27, fontWeight: FontWeight.w700);
  static const headline = TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 16, height: 1.38);
  static const callout = TextStyle(fontSize: 15, height: 1.4);
  static const footnote = TextStyle(fontSize: 13, height: 1.35);
  static const caption = TextStyle(fontSize: 12, height: 1.33);
}
