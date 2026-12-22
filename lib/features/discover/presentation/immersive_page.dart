import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';
import 'go_to_place.dart';
import 'widgets/go_button.dart';

/// 2.2 Plein écran façon story. Glisser vers le haut : publication suivante.
/// Toucher à gauche / à droite : précédente / suivante. 6 s par publication
/// (la barre s'arrête si le téléphone demande de réduire les animations).
class ImmersivePage extends StatefulWidget {
  const ImmersivePage({super.key, required this.startPostId});
  final String startPostId;

  @override
  State<ImmersivePage> createState() => _ImmersivePageState();
}

class _ImmersivePageState extends State<ImmersivePage> with SingleTickerProviderStateMixin {
  final _repo = GetIt.I<CatalogRepository>();
  late final PageController _pages;
  late final AnimationController _progress = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  List<Post> _posts = const [];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _posts = [...Demo.posts];
    final found = _posts.indexWhere((p) => p.id == widget.startPostId);
    _index = found < 0 ? 0 : found;
    _pages = PageController(initialPage: _index);
    _progress.addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.reduceMotion && !_progress.isAnimating) _progress.forward(from: 0);
  }

  void _next() {
    if (_index < _posts.length - 1) {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    } else {
      context.pop();
    }
  }

  void _prev() {
    if (_index > 0) _pages.previousPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _like() async {
    WamiHaptics.tap(context);
    final r = await _repo.toggleLike(_posts[_index].id);
    r.fold((_) {}, (p) => setState(() => _posts = [for (final x in _posts) x.id == p.id ? p : x]));
  }

  @override
  void dispose() {
    _progress.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: PageView.builder(
          controller: _pages,
          scrollDirection: Axis.vertical,
          itemCount: _posts.length,
          onPageChanged: (i) {
            setState(() => _index = i);
            if (!context.reduceMotion) _progress.forward(from: 0);
          },
          itemBuilder: (context, i) => _Slide(
            post: _posts[i],
            active: i == _index,
            progress: _progress,
            onLike: _like,
            onPrev: _prev,
            onNext: _next,
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.post, required this.active, required this.progress, required this.onLike, required this.onPrev, required this.onNext});
  final Post post;
  final bool active;
  final AnimationController progress;
  final VoidCallback onLike;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final place = Demo.placeById(post.placeId);
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    const white = TextStyle(color: Colors.white);
    return Stack(
      fit: StackFit.expand,
      children: [
        SceneImage(post.scene),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66000000), Color(0x00000000), Color(0x00000000), Color(0xCC000000)],
              stops: [0, 0.2, 0.55, 1],
            ),
          ),
        ),
        // Zones de toucher gauche / droite.
        Row(
          children: [
            Expanded(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: onPrev)),
            Expanded(flex: 2, child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: onNext, onDoubleTap: post.liked ? null : onLike)),
          ],
        ),
        Positioned(
          left: 12,
          right: 12,
          top: top + 8,
          child: Column(
            children: [
              AnimatedBuilder(
                animation: progress,
                builder: (context, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: active ? progress.value : 0,
                    minHeight: 3,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Avatar(post.author, size: 34),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.author.name, style: white.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                        Text(post.when, style: white.copyWith(fontSize: 12.5, color: Colors.white70)),
                      ],
                    ),
                  ),
                  const WamiBackButton(close: true),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          right: 10,
          bottom: bottom + 150,
          child: Column(
            children: [
              _SideAction(
                icon: post.liked ? const Icon(Icons.favorite, color: Color(0xFFE0482A), size: 30) : const WamiIcon(WamiIcons.heart, size: 30, color: Colors.white),
                label: Fmt.thousands(post.likes),
                semantics: post.liked ? 'Je n’aime plus' : 'J’aime',
                onTap: onLike,
              ),
              _SideAction(
                icon: const WamiIcon(WamiIcons.comment, size: 28, color: Colors.white),
                label: '${post.comments.length}',
                semantics: 'Commentaires',
                onTap: () => context.push('/publication/${post.id}'),
              ),
              _SideAction(icon: const WamiIcon(WamiIcons.star, size: 28, color: Colors.white), label: 'Envie', semantics: 'Ajouter à mes envies', onTap: () => WamiHaptics.tap(context)),
              _SideAction(icon: const WamiIcon(WamiIcons.share, size: 28, color: Colors.white), label: 'Partager', semantics: 'Partager', onTap: () {}),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 72,
          bottom: bottom + 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.push('/lieu/${place.id}'),
                child: Text(place.name, style: white.copyWith(fontSize: 24, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              Text(post.caption, style: white.copyWith(fontSize: 15, height: 1.35)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Tag(place.kind.label, onPhoto: true),
                  Tag(Fmt.minutes(place.minutes), icon: WamiIcons.clock, onPhoto: true),
                  Tag(place.crowdAt(DateTime.now().hour).label, onPhoto: true),
                  Tag('${Fmt.thousands(place.visitedBy)} y sont allés', onPhoto: true),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  GoButton(price: place.rideFrom, onTap: () => goToPlace(context, place.id, returnTo: '/immersif/${post.id}')),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => context.push('/groupe', extra: place.id),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70), shape: const StadiumBorder()),
                    child: const Text('Y aller à plusieurs', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SideAction extends StatelessWidget {
  const _SideAction({required this.icon, required this.label, required this.semantics, required this.onTap});
  final Widget icon;
  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: [icon, const SizedBox(height: 2), ExcludeSemantics(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)))]),
        ),
      ),
    );
  }
}
