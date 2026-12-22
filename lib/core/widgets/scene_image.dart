import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Illustrations du prototype en attendant les vraies photos des lieux
/// (qui viendront de l'API, avec crédits).
enum Scene { beach, lagoon, stage, maquis, market, room, room2, room3 }

class SceneImage extends StatelessWidget {
  const SceneImage(this.scene, {super.key, this.alignment = Alignment.center});
  final Scene scene;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/scenes/${scene.name}.svg',
      fit: BoxFit.cover,
      alignment: alignment,
      excludeFromSemantics: true,
    );
  }
}
