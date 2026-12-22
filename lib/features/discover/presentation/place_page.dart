import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/load_cubit.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/entities.dart';
import 'go_to_place.dart';
import 'widgets/go_button.dart';

typedef PlaceDetail = (Place, List<Post>);

/// 2.4 Fiche lieu : photo, affluence par heure, infos, publications, Y aller.
class PlacePage extends StatelessWidget {
  const PlacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<LoadCubit<PlaceDetail>, LoadState<PlaceDetail>>(
      builder: (context, s) {
        final v = s.value;
        if (v == null) return WamiPage(title: 'Lieu', body: s.error == null ? const Loading() : EmptyState(text: s.error!));
        final (place, posts) = v;
        final hour = DateTime.now().hour;
        return PhotoHeaderPage(
          scene: place.scene,
          actions: [
            WamiBarAction(icon: WamiIcons.share, label: 'Partager', onTap: () => showWamiToast(context, 'Lien copié')),
            WamiBarAction(icon: WamiIcons.star, label: 'Ajouter à mes envies', onTap: () {
              WamiHaptics.tap(context);
              showWamiToast(context, 'Ajouté à vos envies');
            }),
          ],
          overlay: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(place.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                Tag(place.kind.label, onPhoto: true),
                Tag(Fmt.minutes(place.minutes), icon: WamiIcons.clock, onPhoto: true),
                Tag(place.crowdAt(hour).label, onPhoto: true),
              ]),
            ],
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(children: [
                Text(place.description, style: WamiText.body.copyWith(color: c.ink, height: 1.45)),
                const SizedBox(height: 8),
                InfoRow(icon: WamiIcons.pin, text: place.area),
                if (place.hours != null) InfoRow(icon: WamiIcons.clock, text: place.hours!),
                if (place.entry != null) InfoRow(icon: WamiIcons.ticket, text: place.entry!),
                InfoRow(icon: WamiIcons.users, text: '${Fmt.thousands(place.visitedBy)} personnes y sont allées'),
                if (place.businessId != null)
                  InfoRow(
                    icon: WamiIcons.food,
                    text: 'Menu et réservation',
                    trailing: TextButton(onPressed: () => context.push('/etablissement/${place.businessId}'), child: Text('Voir', style: TextStyle(color: c.tint))),
                  ),
                const SizedBox(height: 12),
                const SectionTitle('Affluence ce soir'),
                _CrowdChart(values: place.crowdByHour, currentHour: hour),
                const SizedBox(height: 16),
                SectionTitle('Ils y sont allés', action: posts.isEmpty ? null : '${posts.length}'),
                if (posts.isEmpty) const EmptyState(text: 'Pas encore de publication ici.'),
              ]),
            ),
            if (posts.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  children: [
                    for (final p in posts)
                      GestureDetector(
                        onTap: () => context.push('/immersif/${p.id}'),
                        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: SceneImage(p.scene)),
                      ),
                  ],
                ),
              ),
          ],
          bottom: BottomActionBar(
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/groupe', extra: place.id),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder(), side: BorderSide(color: c.line)),
                    child: Text('À plusieurs', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 10),
                GoButton(price: place.rideFrom, onTap: () => goToPlace(context, place.id, returnTo: '/lieu/${place.id}')),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Barres d'affluence de 16 h à minuit ; l'heure actuelle en orange.
class _CrowdChart extends StatelessWidget {
  const _CrowdChart({required this.values, required this.currentHour});
  final List<double> values;
  final int currentHour;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      label: 'Affluence de 16 heures à minuit',
      child: SizedBox(
        height: 110,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: 80 * values[i] + 4,
                        decoration: BoxDecoration(
                          color: 16 + i == currentHour ? WamiColors.orange : c.glassFill,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(i.isEven ? '${16 + i}h' : '', style: TextStyle(fontSize: 11, color: c.muted)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
