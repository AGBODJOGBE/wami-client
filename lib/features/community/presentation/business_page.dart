import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';

/// 6.3 Page d'établissement (maquis, restaurant, hôtel) : suivre, menu,
/// réserver, publications des clients. Gérée depuis WAMI Business.
class BusinessPage extends StatefulWidget {
  const BusinessPage({super.key, required this.businessId});
  final String businessId;

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final place = Demo.places.where((p) => p.businessId == widget.businessId).firstOrNull ?? Demo.placeById('saveurs');
    final posts = Demo.posts.where((p) => p.placeId == place.id).toList();
    return PhotoHeaderPage(
      scene: place.scene,
      overlay: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Flexible(child: Text(place.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          const WamiIcon(WamiIcons.verified, color: Colors.white, size: 20, semanticLabel: 'Établissement vérifié'),
        ]),
        Text('${place.kind.label} · ${place.area} · ★ 4,6', style: const TextStyle(color: Colors.white)),
      ]),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(children: [
            Row(children: [
              Expanded(
                child: WamiButton(
                  label: _following ? 'Abonné' : 'Suivre',
                  kind: _following ? WamiButtonKind.secondary : WamiButtonKind.primary,
                  onPressed: () {
                    WamiHaptics.tap(context);
                    setState(() => _following = !_following);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: WamiButton.secondary(label: 'Voir le menu', onPressed: () => context.push('/menu/${widget.businessId}'))),
            ]),
            const SizedBox(height: 14),
            Text(place.description, style: WamiText.body.copyWith(color: c.ink)),
            InfoRow(icon: WamiIcons.clock, text: place.hours ?? ''),
            InfoRow(icon: WamiIcons.pin, text: place.area),
            InfoRow(icon: WamiIcons.phone, text: 'Appeler l’établissement', trailing: Text('Appeler', style: TextStyle(color: c.tint))),
            const SizedBox(height: 12),
            SectionTitle('Publications des clients', action: posts.isEmpty ? null : '${posts.length}'),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.count(crossAxisCount: 3, mainAxisSpacing: 4, crossAxisSpacing: 4, children: [
            for (final p in posts)
              GestureDetector(onTap: () => context.push('/immersif/${p.id}'), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: SceneImage(p.scene))),
          ]),
        ),
      ],
      bottom: BottomActionBar(
        child: WamiButton(label: 'Y aller', onPressed: () => context.push('/lieu/${place.id}')),
      ),
    );
  }
}
