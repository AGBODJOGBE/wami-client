import 'package:flutter/material.dart';

import '../adaptive/back_button.dart';
import '../adaptive/bar_action.dart';
import '../theme/theme_context.dart';
import 'scene_image.dart';

/// Fiche à grande photo (lieu, événement, hébergement) : la photo se réduit
/// au défilement, les boutons flottent dessus (verre sur iPhone).
class PhotoHeaderPage extends StatelessWidget {
  const PhotoHeaderPage({super.key, required this.scene, required this.slivers, this.actions = const [], this.bottom, this.overlay, this.height = 340});
  final Scene scene;
  final List<Widget> slivers;
  final List<WamiBarAction> actions;
  final Widget? bottom;

  /// Contenu posé en bas de la photo (titre, étiquettes).
  final Widget? overlay;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Scaffold(
      backgroundColor: c.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: height,
            pinned: true,
            stretch: true,
            backgroundColor: c.bg,
            surfaceTintColor: Colors.transparent,
            leadingWidth: 64,
            leading: const Padding(padding: EdgeInsets.only(left: 8), child: Center(child: WamiBackButton())),
            actions: [for (final a in actions) Padding(padding: const EdgeInsets.only(right: 8), child: WamiRoundButton(action: a, size: 40))],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  SceneImage(scene),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x40000000), Color(0x00000000), Color(0xA6000000)],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                  if (overlay != null) Positioned(left: 16, right: 16, bottom: 18, child: overlay!),
                ],
              ),
            ),
          ),
          ...slivers,
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      bottomNavigationBar: bottom,
    );
  }
}
