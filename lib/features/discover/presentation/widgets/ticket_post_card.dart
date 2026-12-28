import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/crowd_bars.dart';
import '../../../../core/widgets/route_line.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../../../shared/domain/entities.dart';

/// Action principale du talon : Y aller, Refaire ou Billet.
class TicketAction {
  const TicketAction(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;
}

/// Publication « ticket de sortie » (Fil v4) : photo avec le moment, ligne
/// détachable, talon avec le lieu, l'affluence, la ligne de trajet et l'action.
/// Sous la carte : J'aime, Commenter, Envoyer, Enregistrer, légende.
class TicketPostCard extends StatelessWidget {
  const TicketPostCard({
    super.key,
    required this.post,
    required this.place,
    required this.action,
    required this.saved,
    required this.onLike,
    required this.onSave,
    this.onDelivery,
  });

  final Post post;
  final Place place;
  final TicketAction action;
  final bool saved;
  final VoidCallback onLike;
  final VoidCallback onSave;

  /// « Ou se faire livrer » quand le lieu livre (RG-67).
  final VoidCallback? onDelivery;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final hour = DateTime.now().hour;
    final crowd = place.crowdAt(hour);
    final moment = post.when.replaceFirst('Y était ', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Auteur.
        InkWell(
          onTap: () => context.push('/u/${post.author.id}'),
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              Avatar(post.author, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(child: Text(post.author.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink))),
                      const SizedBox(width: 5),
                      // RG-05 : visite confirmée par une course WAMI.
                      const Tooltip(message: 'Visite confirmée', child: WamiIcon(WamiIcons.verified, size: 15, color: Color(0xFF1B6E45))),
                    ]),
                    Text('${place.name} · $moment', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.muted)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Plus d’options',
                onPressed: () => context.push('/signaler', extra: 'publication de ${post.author.name}'),
                icon: WamiIcon(WamiIcons.dots, size: 20, color: c.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Ticket : photo + talon.
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.line, width: 0.5),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: context.isDark ? 0 : 0.06), blurRadius: 26, offset: const Offset(0, 10))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => context.push('/publication/${post.id}'),
                  onDoubleTap: () {
                    if (!post.liked) {
                      WamiHaptics.tap(context);
                      onLike();
                    }
                  },
                  child: AspectRatio(
                    aspectRatio: 1.24,
                    child: Stack(fit: StackFit.expand, children: [
                      SceneImage(post.scene),
                      Positioned(left: 12, top: 12, child: _MomentPill(moment)),
                    ]),
                  ),
                ),
                _Perforation(color: c.line, notch: c.bg),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => context.push('/lieu/${place.id}'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: c.ink)),
                                  const SizedBox(height: 3),
                                  Row(children: [
                                    CrowdBars(level: place.crowdLevelAt(hour)),
                                    const SizedBox(width: 4),
                                    Text(crowd.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.ink)),
                                    if (place.entry != null)
                                      Flexible(child: Text(' · ${place.entry}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: c.muted))),
                                  ]),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ActionButton(action: action),
                        ],
                      ),
                      const SizedBox(height: 10),
                      RouteLine(icon: WamiIcons.moto, meta: '${Fmt.minutes(place.minutes)} · ≈ ${Fmt.fcfa(place.rideFrom)}', to: place.name),
                      if (onDelivery != null) ...[
                        const SizedBox(height: 10),
                        Divider(height: 1, color: c.line),
                        InkWell(
                          onTap: onDelivery,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(children: [
                              const WamiIcon(WamiIcons.food, size: 18, color: WamiColors.orange),
                              const SizedBox(width: 8),
                              const Expanded(child: Text('Ou se faire livrer', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: WamiColors.orange))),
                              WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
                            ]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Actions sociales.
        Row(
          children: [
            IconButton(
              tooltip: post.liked ? 'Je n’aime plus' : 'J’aime',
              onPressed: () {
                WamiHaptics.tap(context);
                onLike();
              },
              icon: AnimatedSwitcher(
                duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
                transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
                child: post.liked
                    ? const Icon(Icons.favorite, key: ValueKey('on'), color: Color(0xFFE5484D))
                    : WamiIcon(WamiIcons.heart, key: const ValueKey('off'), color: c.ink),
              ),
            ),
            Text(Fmt.thousands(post.likes), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.ink)),
            IconButton(tooltip: 'Commenter', onPressed: () => context.push('/publication/${post.id}'), icon: WamiIcon(WamiIcons.comment, color: c.ink)),
            if (post.comments.isNotEmpty) Text('${post.comments.length}', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.ink)),
            IconButton(tooltip: 'Envoyer à un ami', onPressed: () => context.push('/messages'), icon: WamiIcon(WamiIcons.send, color: c.ink)),
            const Spacer(),
            IconButton(
              tooltip: saved ? 'Retirer de mes envies' : 'Ajouter à mes envies',
              onPressed: () {
                WamiHaptics.tap(context);
                onSave();
              },
              icon: WamiIcon(WamiIcons.star, color: saved ? WamiColors.orange : c.ink),
            ),
          ],
        ),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: '${post.author.name} ', style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: post.caption),
          ]),
          style: TextStyle(fontSize: 14, color: c.ink, height: 1.35),
        ),
        if (post.followedBy != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Suivi par ${post.followedBy}', style: TextStyle(fontSize: 12.5, color: c.muted)),
          ),
      ],
    );
  }
}

class _MomentPill extends StatelessWidget {
  const _MomentPill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const WamiIcon(WamiIcons.clock, size: 13, color: WamiColors.nuit),
        const SizedBox(width: 5),
        Text(text[0].toUpperCase() + text.substring(1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: WamiColors.nuit)),
      ]),
    );
  }
}

/// Ligne pointillée détachable, avec deux encoches sur les bords.
class _Perforation extends StatelessWidget {
  const _Perforation({required this.color, required this.notch});
  final Color color;
  final Color notch;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: LayoutBuilder(builder: (context, box) {
              final n = (box.maxWidth / 9).floor().clamp(1, 60);
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (var i = 0; i < n; i++) Container(width: 5, height: 2, color: color)],
              );
            }),
          ),
          Positioned(left: -10, child: _Notch(notch)),
          Positioned(right: -10, child: _Notch(notch)),
        ],
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(width: 20, height: 20, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action});
  final TicketAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WamiColors.accent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          WamiHaptics.confirm(context);
          action.onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Text(action.label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: WamiColors.nuit)),
          ),
        ),
      ),
    );
  }
}
