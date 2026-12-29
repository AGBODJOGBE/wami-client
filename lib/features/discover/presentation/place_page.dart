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
import '../../../core/widgets/crowd_bars.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import 'go_to_place.dart';
import 'widgets/go_button.dart';

typedef PlaceDetail = (Place, List<Post>);

/// 3.2 Lieu, pivot des services : photo, actions disponibles (RG-67),
/// ligne de trajet, affluence par heure, infos, publications.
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
        WamiEvent? event;
        for (final e in Demo.events) {
          if (e.placeId == place.id) {
            event = e;
            break;
          }
        }
        final actions = placeActions(place, eventOnSale: event != null);
        // Heure de pointe de la soirée (16 h à minuit).
        var peak = 0;
        for (var i = 1; i < place.crowdByHour.length; i++) {
          if (place.crowdByHour[i] > place.crowdByHour[peak]) peak = i;
        }
        final friends = posts.map((p) => p.author).where((p) => p.id != Demo.me.id).toSet().toList();
        return PhotoHeaderPage(
          scene: place.scene,
          actions: [
            WamiBarAction(icon: WamiIcons.share, label: 'Partager', onTap: () => showWamiToast(context, 'Lien copié')),
            WamiBarAction(icon: WamiIcons.star, label: 'Ajouter à mes envies', onTap: () {
              WamiHaptics.tap(context);
              showWamiToast(context, 'Ajouté à tes envies');
            }),
          ],
          overlay: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(place.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                '${place.kind.label} · ${place.area} · ${Fmt.thousands(place.visitedBy)} visites confirmées',
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(children: [
                Row(children: [
                  CrowdBars(level: place.crowdLevelAt(hour)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${place.crowdAt(hour).label} ce soir · pic vers ${16 + peak} h',
                      style: TextStyle(fontWeight: FontWeight.w800, color: c.ink),
                    ),
                  ),
                ]),
                if (friends.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    AvatarStack(friends.take(3).toList(), size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        friends.length == 1
                            ? '${friends.first.name.split(' ').first} y est allé'
                            : '${friends.first.name.split(' ').first} et ${friends.length - 1} personne${friends.length > 2 ? 's' : ''} que tu suis y sont allés',
                        style: TextStyle(fontSize: 13, color: c.muted),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 14),
                _ActionGrid(place: place, actions: actions, event: event),
                const SizedBox(height: 14),
                RouteLine(icon: WamiIcons.moto, meta: '${Fmt.minutes(place.minutes)} · ≈ ${Fmt.fcfa(place.rideFrom)}', to: place.name),
                const SizedBox(height: 16),
                Text(place.description, style: WamiText.body.copyWith(color: c.ink, height: 1.45)),
                const SizedBox(height: 8),
                InfoRow(icon: WamiIcons.pin, text: place.area),
                if (place.hours != null) InfoRow(icon: WamiIcons.clock, text: place.hours!),
                if (place.entry != null) InfoRow(icon: WamiIcons.ticket, text: place.entry!),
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
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: [
                    for (final p in posts)
                      GestureDetector(
                        onTap: () => context.push('/publication/${p.id}'),
                        child: ClipRRect(borderRadius: BorderRadius.circular(14), child: SceneImage(p.scene)),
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
                    onPressed: () => place.delivers ? context.push('/menu/${place.businessId}') : context.push('/groupe', extra: place.id),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder(), side: BorderSide(color: c.line)),
                    child: Text(place.delivers ? 'Se faire livrer' : 'À plusieurs', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600)),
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

/// Grille d'actions du lieu (RG-67) : seules celles qui existent.
class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.place, required this.actions, required this.event});
  final Place place;
  final List<PlaceAction> actions;
  final WamiEvent? event;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final cheapest = event == null ? null : event!.tickets.map((t) => t.price).reduce((a, b) => a < b ? a : b);
    (String, String, String, VoidCallback) spec(PlaceAction a) => switch (a) {
          PlaceAction.go => (WamiIcons.moto, 'Y aller', '${Fmt.fcfa(place.rideFrom)} · ${Fmt.minutes(place.minutes)}', () => goToPlace(context, place.id, returnTo: '/lieu/${place.id}')),
          PlaceAction.delivery => (WamiIcons.food, 'Se faire livrer', 'Menu et livraison', () => context.push('/menu/${place.businessId}')),
          PlaceAction.ticket => (WamiIcons.ticket, 'Billet', cheapest == null ? 'En vente' : 'dès ${Fmt.fcfa(cheapest)}', () => context.push('/evenement/${event!.id}')),
          PlaceAction.book => (WamiIcons.bed, 'Réserver', 'Chambres et dates', () => context.push('/hebergement')),
          PlaceAction.group => (WamiIcons.users, 'À plusieurs', 'Prix divisé', () => context.push('/groupe', extra: place.id)),
        };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < actions.length && i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Builder(builder: (context) {
              final (icon, label, sub, onTap) = spec(actions[i]);
              return Material(
                color: c.bg2,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Column(children: [
                      WamiIcon(icon, size: 24, color: WamiColors.orange),
                      const SizedBox(height: 6),
                      Text(label, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.ink)),
                      Text(sub, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 11, color: c.muted)),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
