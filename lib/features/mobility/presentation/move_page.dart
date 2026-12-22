import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../discover/presentation/go_to_place.dart';

/// 4.1 Bouger : tous les déplacements depuis le bouton orange.
class MovePage extends StatelessWidget {
  const MovePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final modes = [
      (WamiIcons.moto, 'Course', 'Maintenant', () => context.push('/recherche')),
      (WamiIcons.cal, 'Sortie planifiée', 'Plus tard', () => context.push('/sortie')),
      (WamiIcons.users, 'Sortie de groupe', 'Prix divisé', () => context.push('/groupe')),
      (WamiIcons.bus, 'Bus Bénin', 'Ville à ville', () => context.push('/bus')),
      (WamiIcons.box, 'Livraison', 'Colis, repas', () => context.push('/livraison')),
      (WamiIcons.bed, 'Hébergement', 'Hôtels, apparts', () => context.push('/hebergement')),
    ];
    return WamiPage(
      title: 'Bouger',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          InkWell(
            onTap: () => context.push('/recherche'),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                const WamiIcon(WamiIcons.pin, color: WamiColors.orange),
                const SizedBox(width: 10),
                Text('Où allez-vous ?', style: WamiText.headline.copyWith(color: c.muted)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final (icon, title, sub, onTap) in modes)
                WamiCard(
                  onTap: onTap,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: WamiColors.orange.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                        child: Center(child: WamiIcon(icon, color: WamiColors.orange)),
                      ),
                      const Spacer(),
                      Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: c.ink)),
                      Text(sub, style: TextStyle(fontSize: 12, color: c.muted)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle('Récents'),
          for (final p in Demo.places.take(3))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 48, height: 48, child: SceneImage(p.scene))),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${p.area} · ${Fmt.minutes(p.minutes)}'),
              trailing: Text(Fmt.fcfa(p.rideFrom), style: TextStyle(color: c.tint, fontWeight: FontWeight.w700)),
              onTap: () => goToPlace(context, p.id, returnTo: '/bouger'),
            ),
        ],
      ),
    );
  }
}
