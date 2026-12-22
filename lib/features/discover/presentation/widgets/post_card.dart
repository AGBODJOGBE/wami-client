import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../../../shared/data/fake_catalog.dart';
import '../../../../shared/domain/entities.dart';
import 'go_button.dart';

/// Publication dans le fil : auteur, photo, lieu, « Y aller · prix », actions.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onLike, required this.onGo});
  final Post post;
  final VoidCallback onLike;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final place = Demo.placeById(post.placeId);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line, width: 0.5),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: context.isDark ? 0 : 0.05), blurRadius: 24, offset: const Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.push('/u/${post.author.id}'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Row(
                children: [
                  Avatar(post.author),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.author.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
                        Text(post.followedBy == null ? post.when : '${post.when} · suivi par ${post.followedBy}', style: TextStyle(fontSize: 13, color: c.muted)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Plus d’options',
                    onPressed: () => context.push('/signaler', extra: 'publication de ${post.author.name}'),
                    icon: WamiIcon(WamiIcons.dots, size: 20, color: c.ink),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/immersif/${post.id}'),
            onDoubleTap: () {
              if (!post.liked) {
                WamiHaptics.tap(context);
                onLike();
              }
            },
            child: AspectRatio(aspectRatio: 1.15, child: SceneImage(post.scene)),
          ),
          InkWell(
            onTap: () => context.push('/lieu/${place.id}'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.ink)),
                        Text('${place.kind.label} · ${Fmt.minutes(place.minutes)}', style: TextStyle(fontSize: 13, color: c.muted)),
                      ],
                    ),
                  ),
                  GoButton(price: place.rideFrom, onTap: onGo),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 14, 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: post.liked ? 'Je n’aime plus' : 'J’aime',
                  onPressed: () {
                    WamiHaptics.tap(context);
                    onLike();
                  },
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
                    child: post.liked
                        ? const Icon(Icons.favorite, key: ValueKey('on'), color: Color(0xFFE0482A))
                        : WamiIcon(WamiIcons.heart, key: const ValueKey('off'), color: c.ink),
                  ),
                ),
                IconButton(tooltip: 'Commenter', onPressed: () => context.push('/publication/${post.id}'), icon: WamiIcon(WamiIcons.comment, color: c.ink)),
                IconButton(tooltip: 'Partager', onPressed: () {}, icon: WamiIcon(WamiIcons.share, color: c.ink)),
                const Spacer(),
                Text('${Fmt.thousands(post.likes)} j’aime', style: TextStyle(fontSize: 13, color: c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
