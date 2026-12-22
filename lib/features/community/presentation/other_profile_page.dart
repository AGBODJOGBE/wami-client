import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';
import '../domain/community.dart';

/// 6.2 Profil d'une autre personne : suivre, écrire, envie commune, sorties.
class OtherProfilePage extends StatefulWidget {
  const OtherProfilePage({super.key, required this.personId});
  final String personId;

  @override
  State<OtherProfilePage> createState() => _OtherProfilePageState();
}

class _OtherProfilePageState extends State<OtherProfilePage> {
  final _community = GetIt.I<CommunityRepository>();
  Person? _p;
  List<Post> _posts = const [];
  late bool _following = _community.isFollowing(widget.personId);
  int _followers = 688;

  @override
  void initState() {
    super.initState();
    final repo = GetIt.I<CatalogRepository>();
    repo.person(widget.personId).then((r) {
      if (mounted) setState(() => _p = r.valueOrNull);
    });
    repo.postsBy(widget.personId).then((r) {
      if (mounted) setState(() => _posts = r.valueOrNull ?? const []);
    });
  }

  Future<void> _follow() async {
    if (!await requireAccount(context, returnTo: '/u/${widget.personId}')) return;
    final r = await _community.toggleFollow(widget.personId);
    if (!mounted) return;
    WamiHaptics.tap(context);
    r.fold((_) {}, (v) => setState(() {
          _following = v;
          _followers += v ? 1 : -1;
        }));
  }

  Future<void> _more(Person p) async {
    final choice = await showWamiActionSheet<String>(context, actions: const [
      WamiDialogAction(label: 'Signaler', value: 'report', isDestructive: true),
      WamiDialogAction(label: 'Bloquer', value: 'block', isDestructive: true),
    ]);
    if (!mounted) return;
    if (choice == 'report') await context.push('/signaler', extra: 'profil de ${p.name}');
    if (choice == 'block') showWamiToast(context, '${p.name} est bloqué. Il ne peut plus vous écrire.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final p = _p;
    if (p == null) return const WamiPage(title: 'Profil', body: Loading());
    return WamiPage(
      title: '@${p.handle ?? p.id}',
      actions: [WamiBarAction(icon: WamiIcons.dots, label: 'Plus d’options', onTap: () => _more(p))],
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Row(children: [
            Avatar(p, size: 76),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(p.name, style: WamiText.title2.copyWith(color: c.ink))),
                  if (p.verified) ...[const SizedBox(width: 6), const WamiIcon(WamiIcons.verified, size: 18, color: WamiColors.orange, semanticLabel: 'Profil vérifié')],
                ]),
                Text('$_followers abonnés · ${_posts.length} sorties', style: TextStyle(color: c.muted)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: _follow,
                style: FilledButton.styleFrom(
                  backgroundColor: _following ? c.bg2 : WamiColors.orange,
                  foregroundColor: _following ? c.ink : Colors.white,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 44),
                ),
                child: Text(_following ? 'Abonné' : 'Suivre', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.push('/messages/${p.id}'),
                style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                child: const Text('Écrire'),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          WamiCard(
            onTap: () => context.push('/groupe', extra: 'ganvie'),
            child: Row(children: [
              AvatarStack([Demo.me, p]),
              const SizedBox(width: 10),
              Expanded(child: Text('Envie commune : Ganvié. Organiser une sortie ?', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600))),
              WamiIcon(WamiIcons.chev, color: c.muted),
            ]),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Ses sorties'),
          if (_posts.isEmpty) const EmptyState(text: 'Pas encore de publication.'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (final post in _posts)
                GestureDetector(onTap: () => context.push('/immersif/${post.id}'), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: SceneImage(post.scene))),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
