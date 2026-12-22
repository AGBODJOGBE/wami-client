import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/stagger.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import 'feed_cubit.dart';
import 'go_to_place.dart';
import 'widgets/go_button.dart';
import 'widgets/post_card.dart';
import 'widgets/story_ring.dart';

/// 2.1 Découvrir. Fixe : barre du haut (grand titre réduit au défilement) et
/// puces d'envies collées dessous. Tout le reste défile. La barre d'onglets
/// se réduit quand on descend (voir WamiTabShell).
class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  static const moods = ['Ce soir', 'Petit budget', 'Plage', 'Maquis', 'Concerts', 'En famille'];

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, s) {
        final cubit = context.read<FeedCubit>();
        return Scaffold(
          backgroundColor: c.bg,
          body: WamiLargeTitlePage(
            title: 'Découvrir',
            subtitle: GestureDetector(
              onTap: () => context.push('/recherche'),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Cotonou · ce soir'), SizedBox(width: 4), Icon(Icons.expand_more, size: 18)]),
            ),
            actions: [
              WamiBarAction(icon: WamiIcons.search, label: 'Rechercher', onTap: () => context.push('/recherche')),
              WamiBarAction(icon: WamiIcons.bell, label: 'Notifications, nouvelles', badge: true, onTap: () => context.push('/notifications')),
              WamiBarAction(icon: WamiIcons.send, label: 'Messages, 2 non lus', badge: true, onTap: () => context.push('/messages')),
            ],
            onRefresh: cubit.load,
            pinned: _MoodChips(selected: s.mood, onSelect: cubit.setMood),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: StaggerIn(
                    spacing: 16,
                    children: [
                      WamiSegmented<bool>(
                        values: const [false, true],
                        labels: const ['Pour vous', 'Abonnements'],
                        selected: s.following,
                        onChanged: cubit.setFollowing,
                      ),
                      SizedBox(
                        height: 92,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          children: [
                            StoryRing(label: 'Votre sortie', isAdd: true, onTap: () => context.push('/partager')),
                            for (final st in s.stories)
                              Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: StoryRing(label: st.label, scene: st.scene, seen: st.seen, onTap: () => context.push('/immersif/${st.postIds.first}')),
                              ),
                          ],
                        ),
                      ),
                      if (s.events.isNotEmpty) _FeaturedEvent(event: s.events.first),
                    ],
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), sliver: SliverToBoxAdapter(child: SectionTitle('Pour vous'))),
              if (s.loading && s.posts.isEmpty)
                const SliverToBoxAdapter(child: Loading())
              else if (s.error != null)
                SliverToBoxAdapter(child: EmptyState(text: s.error!, action: 'Réessayer', onAction: cubit.load))
              else if (s.posts.isEmpty)
                const SliverToBoxAdapter(child: EmptyState(text: 'Rien pour ce filtre pour l’instant. Essayez une autre envie.'))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: s.posts.length,
                    separatorBuilder: (context, i) => i == 0 && s.wish != null
                        ? Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: _SharedWish(wish: s.wish!))
                        : i == 1
                            ? const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: _NearYou())
                            : const SizedBox(height: 16),
                    itemBuilder: (context, i) {
                      final p = s.posts[i];
                      return PostCard(post: p, onLike: () => cubit.toggleLike(p.id), onGo: () => goToPlace(context, p.placeId));
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MoodChips extends StatelessWidget {
  const _MoodChips({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        itemCount: DiscoverPage.moods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = DiscoverPage.moods[i];
          final on = m == selected;
          return ChoiceChip(
            label: Text(m),
            selected: on,
            showCheckmark: false,
            onSelected: (_) => onSelect(m),
            shape: const StadiumBorder(),
            side: BorderSide.none,
            backgroundColor: c.glassFill,
            selectedColor: c.ink,
            labelStyle: TextStyle(fontWeight: FontWeight.w600, color: on ? c.bg : c.ink),
          );
        },
      ),
    );
  }
}

class _FeaturedEvent extends StatelessWidget {
  const _FeaturedEvent({required this.event});
  final WamiEvent event;

  @override
  Widget build(BuildContext context) {
    final place = Demo.placeById(event.placeId);
    return GestureDetector(
      onTap: () => context.push('/evenement/${event.id}'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: 228,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SceneImage(event.scene, alignment: const Alignment(0, -0.6)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x0D000000), Color(0xB8000000)], stops: [0.3, 1]),
                ),
              ),
              Positioned(left: 14, top: 14, child: Tag('Sélection WAMI · ${event.kind.toLowerCase()}', onPhoto: true)),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(event.name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${Fmt.range(event.start, event.end)} · ${place.name} · ${Fmt.minutes(place.minutes)}', style: const TextStyle(color: Colors.white, fontSize: 13.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GoButton(price: place.rideFrom, onTap: () => goToPlace(context, place.id)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Kevin a la même envie que vous » → organiser une sortie de groupe.
class _SharedWish extends StatelessWidget {
  const _SharedWish({required this.wish});
  final (Person, Place) wish;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final (person, place) = wish;
    return WamiCard(
      child: Row(
        children: [
          AvatarStack([Demo.me, person], size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${person.name.split(' ').first} a la même envie que vous', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
                Text('${place.name} · un samedi matin ?', style: TextStyle(fontSize: 13, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => context.push('/groupe', extra: place.id),
            style: FilledButton.styleFrom(backgroundColor: c.ink, foregroundColor: c.bg, shape: const StadiumBorder()),
            child: const Text('Organiser', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _NearYou extends StatelessWidget {
  const _NearYou();

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final near = [...Demo.places]..sort((a, b) => a.minutes.compareTo(b.minutes));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Près de vous', action: 'Carte', onAction: () => context.go('/carte')),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final p = near[i];
              final crowd = p.crowdAt(DateTime.now().hour);
              return GestureDetector(
                onTap: () => context.push('/lieu/${p.id}'),
                child: SizedBox(
                  width: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(20), child: SizedBox(height: 132, width: 132, child: SceneImage(p.scene))),
                      const SizedBox(height: 6),
                      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.ink)),
                      Text('${crowd.label} · ${Fmt.minutes(p.minutes)}', style: TextStyle(fontSize: 12.5, color: crowd == Crowd.calm ? c.muted : WamiColors.orange)),
                    ],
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
