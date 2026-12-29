import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/load_cubit.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/crowd_bars.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';

/// 2.2 Publication : auteur et visite confirmée, photo, lieu et trajet,
/// « Refaire cette sortie » (RG-65), commentaires avec réponse.
class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final _comment = TextEditingController();
  final _repo = GetIt.I<CatalogRepository>();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send(Post post) async {
    if (!await requireAccount(context, returnTo: '/publication/${post.id}')) return;
    final r = await _repo.comment(post.id, _comment.text);
    if (!mounted) return;
    r.fold((_) {}, (p) {
      _comment.clear();
      context.read<LoadCubit<Post>>().replace(p);
    });
  }

  Future<void> _like(Post post) async {
    if (!await requireAccount(context, returnTo: '/publication/${post.id}')) return;
    if (!mounted) return;
    WamiHaptics.tap(context);
    final r = await _repo.toggleLike(post.id);
    if (!mounted) return;
    r.fold((_) {}, (p) => context.read<LoadCubit<Post>>().replace(p));
  }

  Future<void> _follow(Post post) async {
    final name = post.author.name;
    if (!await requireAccount(context, returnTo: '/publication/${post.id}')) return;
    if (mounted) showWamiToast(context, 'Tu suis maintenant ${name.split(' ').first}');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<LoadCubit<Post>, LoadState<Post>>(
      builder: (context, s) {
        final post = s.value;
        if (post == null) {
          return WamiPage(title: 'Publication', body: s.error == null ? const Loading() : EmptyState(text: s.error!));
        }
        final place = Demo.placeById(post.placeId);
        final hour = DateTime.now().hour;
        final first = post.author.name.split(' ').first;
        return WamiPage(
          title: 'Publication',
          padBody: false,
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              const SizedBox(height: 4),
              Row(children: [
                GestureDetector(onTap: () => context.push('/u/${post.author.id}'), child: Avatar(post.author, size: 44)),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/u/${post.author.id}'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(post.author.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: c.ink)),
                      Row(children: [
                        const WamiIcon(WamiIcons.verified, size: 14, color: Color(0xFF1B6E45)),
                        const SizedBox(width: 4),
                        Flexible(child: Text('Visite confirmée · ${post.when.replaceFirst('Y était ', '')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.muted))),
                      ]),
                    ]),
                  ),
                ),
                if (post.author.id != Demo.me.id)
                  OutlinedButton(
                    onPressed: () => _follow(post),
                    style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 36), side: BorderSide(color: c.line)),
                    child: Text('Suivre', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
                  ),
              ]),
              const SizedBox(height: 12),
              GestureDetector(
                onDoubleTap: post.liked ? null : () => _like(post),
                child: ClipRRect(borderRadius: BorderRadius.circular(24), child: AspectRatio(aspectRatio: 1.15, child: SceneImage(post.scene))),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => context.push('/lieu/${place.id}'),
                child: Row(children: [
                  Expanded(child: Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.ink))),
                  CrowdBars(level: place.crowdLevelAt(hour)),
                  const SizedBox(width: 4),
                  Text(place.crowdAt(hour).label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.ink)),
                ]),
              ),
              const SizedBox(height: 8),
              RouteLine(icon: WamiIcons.moto, meta: '${Fmt.minutes(place.minutes)} · ≈ ${Fmt.fcfa(place.rideFrom)}', to: place.name),
              const SizedBox(height: 12),
              Text(post.caption, style: TextStyle(fontSize: 15.5, height: 1.4, color: c.ink)),
              Row(children: [
                IconButton(
                  tooltip: post.liked ? 'Je n’aime plus' : 'J’aime',
                  onPressed: () => _like(post),
                  icon: post.liked ? const Icon(Icons.favorite, color: Color(0xFFE5484D)) : WamiIcon(WamiIcons.heart, color: c.ink),
                ),
                Text(Fmt.thousands(post.likes), style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                const SizedBox(width: 8),
                WamiIcon(WamiIcons.comment, color: c.ink),
                const SizedBox(width: 6),
                Text('${post.comments.length}', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => showWamiToast(context, 'Ajouté à tes envies'),
                  icon: WamiIcon(WamiIcons.star, size: 18, color: c.ink),
                  label: Text('Envie', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
                ),
              ]),
              // RG-65 : refaire la même sortie, même jour, prix recalculé.
              Material(
                color: WamiColors.accent.withValues(alpha: context.isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => context.push('/refaire/${post.id}'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Refaire cette sortie', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                          Text('${post.when.replaceFirst('Y était ', '')} · moto ≈ ${Fmt.fcfa(place.rideFrom)} · $first y retourne', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.muted)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      const DecoratedBox(
                        decoration: ShapeDecoration(color: WamiColors.accent, shape: StadiumBorder()),
                        child: Padding(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: Text('Refaire', style: TextStyle(fontWeight: FontWeight.w800, color: WamiColors.nuit))),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(post.comments.isEmpty ? 'Commentaires' : '${post.comments.length} commentaire${post.comments.length > 1 ? 's' : ''}', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              if (post.comments.isEmpty) const EmptyState(text: 'Sois le premier à commenter.'),
              for (final cm in post.comments)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GestureDetector(onTap: () => context.push('/u/${cm.author.id}'), child: Avatar(cm.author, size: 34)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: '${cm.author.name}  ', style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: cm.text),
                        ]), style: TextStyle(color: c.ink, height: 1.35)),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: () {
                            _comment.text = '@${cm.author.handle ?? cm.author.name.split(' ').first} ';
                            _comment.selection = TextSelection.collapsed(offset: _comment.text.length);
                          },
                          child: Text('${cm.when} · Répondre', style: TextStyle(fontSize: 12.5, color: c.muted, fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ),
                  ]),
                ),
              const SizedBox(height: 90),
            ],
          ),
          bottom: Row(
            children: [
              const Avatar(Demo.me, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _comment,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(post),
                  decoration: InputDecoration(
                    hintText: 'Ajoute un commentaire…',
                    isDense: true,
                    filled: true,
                    fillColor: c.bg2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                ),
              ),
              IconButton(tooltip: 'Envoyer', onPressed: () => _send(post), icon: const WamiIcon(WamiIcons.send, color: WamiColors.orange)),
            ],
          ),
        );
      },
    );
  }
}
