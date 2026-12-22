import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/wami_icon.dart';

/// Rond de story : anneau dégradé orange (nouveau) ou gris (déjà vu).
class StoryRing extends StatelessWidget {
  const StoryRing({super.key, required this.label, this.scene, this.seen = false, this.onTap, this.isAdd = false});
  final String label;
  final Scene? scene;
  final bool seen;
  final bool isAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      label: isAdd ? 'Partager une sortie' : 'Voir $label',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 70,
          child: Column(
            children: [
              Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAdd ? c.bg2 : (seen ? c.line : null),
                  gradient: isAdd || seen
                      ? null
                      : const SweepGradient(colors: [WamiColors.accent, Color(0xFFFFC27A), Color(0xFFE0482A), WamiColors.accent]),
                ),
                child: isAdd
                    ? Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Center(child: WamiIcon(WamiIcons.camera, size: 26, color: c.ink)),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: WamiColors.accent, border: Border.all(color: c.bg, width: 2.5)),
                              child: const Center(child: WamiIcon(WamiIcons.plus, size: 12, strokeWidth: 3, color: WamiColors.nuit)),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.bg, width: 2.5)),
                        child: ClipOval(child: SceneImage(scene ?? Scene.beach)),
                      ),
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: c.ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
