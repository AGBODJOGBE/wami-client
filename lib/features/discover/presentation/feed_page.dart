import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/crowd_bars.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import 'feed_cubit.dart';
import 'go_to_place.dart';
import 'widgets/sky_header.dart';
import 'widgets/ticket_post_card.dart';

/// 2.1 Fil (accueil v4). Fixe : grand titre « Cotonou » et onglets en pilules.
/// Défile : bandeau de partage, pouls de la ville, publications « ticket de
/// sortie » entrecoupées d'une sortie de groupe et d'un événement, fin du fil.
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, s) {
        final cubit = context.read<FeedCubit>();
        final showPulse = s.tab != FeedTab.friends && s.pulse.isNotEmpty;
        return Scaffold(
          backgroundColor: c.bg,
          body: WamiLargeTitlePage(
            title: 'Cotonou',
            header: SliverPersistentHeader(
              pinned: true,
              delegate: FeedSkyHeader(
                topPadding: MediaQuery.paddingOf(context).top,
                phase: skyPhaseAt(DateTime.now()),
                title: 'Cotonou',
                place: 'Haie Vive',
                liveCount: s.pulse.length,
                onPlaceTap: () => context.push('/recherche'),
                actions: [
                  WamiBarAction(icon: WamiIcons.search, label: 'Rechercher', onTap: () => context.push('/recherche')),
                  WamiBarAction(icon: WamiIcons.bell, label: 'Notifications, nouvelles', badge: true, onTap: () => context.push('/notifications')),
                  WamiBarAction(icon: WamiIcons.send, label: 'Messages', onTap: () => context.push('/messages')),
                ],
              ),
            ),
            onRefresh: cubit.load,
            bottomInset: 120,
            pinned: _TabPills(selected: s.tab, onSelect: cubit.setTab),
            slivers: [
              if (s.lastVisit != null && s.tab == FeedTab.forYou)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  sliver: SliverToBoxAdapter(child: _ShareBanner(place: s.lastVisit!, onDismiss: cubit.dismissVisit)),
                ),
              if (showPulse)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 0, 0),
                  sliver: SliverToBoxAdapter(child: _Pulse(places: s.pulse)),
                ),
              if (s.loading && s.posts.isEmpty)
                const SliverToBoxAdapter(child: Loading())
              else if (s.error != null)
                SliverToBoxAdapter(child: EmptyState(text: s.error!, action: 'Réessayer', onAction: cubit.load))
              else if (s.posts.isEmpty)
                const SliverToBoxAdapter(child: EmptyState(text: 'Personne que tu suis n’a encore partagé de sortie. Les lieux populaires t’attendent dans « Pour toi ».'))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  sliver: SliverList.separated(
                    itemCount: s.posts.length + 1,
                    separatorBuilder: (context, i) {
                      if (i == 0 && s.wish != null) return Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: _GroupPlan(wish: s.wish!));
                      if (i == 1 && s.events.isNotEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: _EventGoing(event: s.events.first));
                      return const SizedBox(height: 28);
                    },
                    itemBuilder: (context, i) {
                      if (i == s.posts.length) return const _EndOfFeed();
                      final p = s.posts[i];
                      final place = Demo.placeById(p.placeId);
                      return TicketPostCard(
                        post: p,
                        place: place,
                        saved: s.saved.contains(p.id),
                        action: _actionFor(context, s, p, place),
                        onLike: () => cubit.toggleLike(p.id),
                        onSave: () => cubit.toggleSave(p.id),
                        onDelivery: place.delivers ? () => context.push('/menu/${place.businessId}') : null,
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Billet si un événement du lieu est en vente ; Refaire pour la sortie
  /// d'un ami (RG-65) ; sinon Y aller.
  static TicketAction _actionFor(BuildContext context, FeedState s, Post p, Place place) {
    WamiEvent? event;
    for (final e in s.events) {
      if (e.placeId == place.id) {
        event = e;
        break;
      }
    }
    if (event != null) {
      final id = event.id;
      return TicketAction('Billet', () => context.push('/evenement/$id'));
    }
    if (s.tab == FeedTab.friends) return TicketAction('Refaire', () => context.push('/refaire/${p.id}'));
    return TicketAction('Y aller', () => goToPlace(context, place.id));
  }
}

class _TabPills extends StatelessWidget {
  const _TabPills({required this.selected, required this.onSelect});
  final FeedTab selected;
  final ValueChanged<FeedTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          for (final t in FeedTab.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(t.label),
                selected: t == selected,
                showCheckmark: false,
                onSelected: (_) => onSelect(t),
                shape: const StadiumBorder(),
                side: BorderSide(color: t == selected ? WamiColors.nuit : c.line),
                backgroundColor: c.card,
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: t == selected ? Colors.white : c.ink),
              ),
            ),
        ],
      ),
    );
  }
}

/// RG-69 : « Hier, tu étais à … » après une course terminée, une seule fois.
class _ShareBanner extends StatelessWidget {
  const _ShareBanner({required this.place, required this.onDismiss});
  final Place place;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
      decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: context.isDark ? 0.16 : 0.12), borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 46, height: 46, child: SceneImage(place.scene))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hier, tu étais à ${place.name}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.ink)),
            Text('Partage ta sortie · visite confirmée · +10 points', style: TextStyle(fontSize: 12, color: c.muted)),
          ]),
        ),
        FilledButton(
          onPressed: () {
            onDismiss();
            context.push('/partager?lieu=${place.id}');
          },
          style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 40)),
          child: const Text('Partager', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        IconButton(tooltip: 'Plus tard', onPressed: onDismiss, icon: WamiIcon(WamiIcons.x, size: 16, color: c.muted)),
      ]),
    );
  }
}

/// Pouls de la ville : cartes photo verticales, affluence et amis présents (RG-68).
class _Pulse extends StatelessWidget {
  const _Pulse({required this.places});
  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: SectionTitle('Le pouls de Cotonou', action: 'Carte', onAction: () => context.go('/carte')),
        ),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 16),
            itemCount: places.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final p = places[i];
              final friends = Demo.posts.where((x) => x.placeId == p.id).map((x) => x.author).toList();
              return Semantics(
                button: true,
                label: '${p.name}, ${p.crowdAt(hour).label}${friends.isEmpty ? '' : ', ${friends.length} personnes que tu suis'}',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => context.push('/lieu/${p.id}'),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      width: 132,
                      child: Stack(fit: StackFit.expand, children: [
                        SceneImage(p.scene),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000B1020), Color(0xDB0B1020)], stops: [0.35, 1]),
                          ),
                        ),
                        if (friends.isNotEmpty)
                          Positioned(
                            left: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(3, 3, 8, 3),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(13)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                AvatarStack(friends.take(2).toList(), size: 20),
                                const SizedBox(width: 4),
                                Text(friends.length == 1 ? friends.first.name.split(' ').first : '${friends.length} amis',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: WamiColors.nuit)),
                              ]),
                            ),
                          ),
                        Positioned(
                          left: 12,
                          right: 10,
                          bottom: 10,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Row(children: [
                              CrowdBars(level: p.crowdLevelAt(hour), onPhoto: true),
                              const SizedBox(width: 4),
                              Text(p.crowdAt(hour).label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Sortie de groupe à rejoindre (organisateur, lieu, places, part estimée).
class _GroupPlan extends StatelessWidget {
  const _GroupPlan({required this.wish});
  final (Person, Place) wish;

  @override
  Widget build(BuildContext context) {
    final (person, place) = wish;
    return Material(
      color: WamiColors.nuit,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.push('/invitation/g1'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 64, height: 64, child: SceneImage(place.scene))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${person.name.split(' ').first} organise', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFFFB273))),
                Text('${place.name} · dim. 9 h', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('3 / 6 places · prix divisé à l’arrivée', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.82))),
              ]),
            ),
            const SizedBox(width: 8),
            const DecoratedBox(
              decoration: ShapeDecoration(color: WamiColors.accent, shape: StadiumBorder()),
              child: Padding(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: Text('Rejoindre', style: TextStyle(fontWeight: FontWeight.w800, color: WamiColors.nuit))),
            ),
          ]),
        ),
      ),
    );
  }
}

/// « 8 personnes que tu suis vont à … » avec le billet.
class _EventGoing extends StatelessWidget {
  const _EventGoing({required this.event});
  final WamiEvent event;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final cheapest = event.tickets.map((t) => t.price).reduce((a, b) => a < b ? a : b);
    final friends = Demo.people.where((p) => p.id != Demo.me.id).toList();
    return WamiCard(
      onTap: () => context.push('/evenement/${event.id}'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 56, height: 56, child: SceneImage(event.scene))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.kind, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.muted)),
              Text('${friends.length} personnes que tu suis vont à ${event.name}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.ink)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          AvatarStack(friends.take(4).toList(), size: 28),
          const Spacer(),
          FilledButton(
            onPressed: () => context.push('/evenement/${event.id}'),
            style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 40)),
            child: Text('Billet · dès ${Fmt.fcfa(cheapest)}', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ]),
      ]),
    );
  }
}

class _EndOfFeed extends StatelessWidget {
  const _EndOfFeed();

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Column(children: [
        const WamiIcon(WamiIcons.pin, size: 40, color: WamiColors.orange),
        const SizedBox(height: 8),
        Text('Tu es à jour', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
        const SizedBox(height: 4),
        Text('Découvre ce qui se passe plus loin, ou propose un lieu que personne ne connaît encore.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.muted)),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.go('/carte'),
          style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: BorderSide(color: c.line)),
          child: Text('Voir la carte', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
