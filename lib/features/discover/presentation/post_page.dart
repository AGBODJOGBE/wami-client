import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/haptics.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/load_cubit.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';
import 'go_to_place.dart';
import 'widgets/go_button.dart';

/// 2.3 Publication : photo, légende, lieu, commentaires.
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
        return WamiPage(
          title: 'Publication',
          padBody: false,
          body: ListView(
            children: [
              ListTile(
                leading: Avatar(post.author),
                title: Text(post.author.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(post.when),
                onTap: () => context.push('/u/${post.author.id}'),
              ),
              AspectRatio(aspectRatio: 1.1, child: SceneImage(post.scene)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/lieu/${place.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(place.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.ink)),
                            Text('${place.kind.label} · ${Fmt.minutes(place.minutes)}', style: TextStyle(color: c.muted)),
                          ],
                        ),
                      ),
                    ),
                    GoButton(price: place.rideFrom, onTap: () => goToPlace(context, place.id)),
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: Text(post.caption, style: TextStyle(fontSize: 15.5, height: 1.4, color: c.ink))),
              Row(
                children: [
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'J’aime',
                    onPressed: () => _like(post),
                    icon: post.liked ? const Icon(Icons.favorite, color: Color(0xFFE0482A)) : WamiIcon(WamiIcons.heart, color: c.ink),
                  ),
                  Text('${Fmt.thousands(post.likes)} j’aime', style: TextStyle(color: c.muted)),
                ],
              ),
              const Divider(),
              Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text('Commentaires', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink))),
              if (post.comments.isEmpty) const EmptyState(text: 'Soyez le premier à commenter.'),
              for (final cm in post.comments)
                ListTile(
                  leading: Avatar(cm.author, size: 32),
                  title: Text.rich(TextSpan(children: [
                    TextSpan(text: '${cm.author.name}  ', style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(text: cm.text),
                  ])),
                  subtitle: Text(cm.when),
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
                    hintText: 'Ajouter un commentaire…',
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
