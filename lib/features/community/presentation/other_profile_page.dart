import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';
import '../domain/community.dart';

/// 2.3 Profil d'une personne : message, suivre, chiffres, envie commune
/// (« Sortir ensemble »), sorties et lieux.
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
  int _followers = 1204;
  int _tab = 0;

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
    if (choice == 'block') showWamiToast(context, '${p.name} est bloqué. Il ne peut plus t’écrire.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final p = _p;
    if (p == null) return const WamiPage(title: 'Profil', body: Loading());
    final first = p.name.split(' ').first;
    final places = {for (final post in _posts) post.placeId}.map(Demo.placeById).toList();
    return WamiPage(
      title: 'Profil de $first',
      actions: [WamiBarAction(icon: WamiIcons.dots, label: 'Plus d’options', onTap: () => _more(p))],
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Avatar(p, size: 84),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => context.push('/messages/${p.id}'),
              icon: WamiIcon(WamiIcons.msg, size: 16, color: c.ink),
              label: Text('Message', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 40), side: BorderSide(color: c.line)),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _follow,
              style: FilledButton.styleFrom(
                backgroundColor: _following ? c.bg2 : WamiColors.nuit,
                foregroundColor: _following ? c.ink : Colors.white,
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 40),
              ),
              child: Text(_following ? 'Abonné' : 'Suivre', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Flexible(child: Text(p.name, style: WamiText.title2.copyWith(color: c.ink))),
            if (p.verified) ...[const SizedBox(width: 6), const WamiIcon(WamiIcons.verified, size: 18, color: WamiColors.orange, semanticLabel: 'Profil vérifié')],
          ]),
          Text('@${p.handle ?? p.id} · Cotonou · suivi par Sena et 11 autres', style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: c.line))),
            child: Row(children: [
              _Stat('${_posts.length}', 'sorties'),
              _Stat('${places.length}', 'lieux'),
              _Stat(Fmt.thousands(_followers), 'abonnés'),
            ]),
          ),
          const SizedBox(height: 14),
          Material(
            color: WamiColors.accent.withValues(alpha: context.isDark ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => context.push('/groupe', extra: 'ganvie'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  AvatarStack([Demo.me, p]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Vous aimez tous les deux Ganvié', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                      Text('$first y retourne dimanche à 9 h', style: TextStyle(fontSize: 12.5, color: c.muted)),
                    ]),
                  ),
                  const DecoratedBox(
                    decoration: ShapeDecoration(color: WamiColors.accent, shape: StadiumBorder()),
                    child: Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9), child: Text('Sortir ensemble', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: WamiColors.nuit))),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          WamiSegmented<int>(values: const [0, 1], labels: const ['Sorties', 'Lieux'], selected: _tab, onChanged: (v) => setState(() => _tab = v)),
          const SizedBox(height: 12),
          if (_tab == 0) ...[
            if (_posts.isEmpty) const EmptyState(text: 'Pas encore de sortie publiée.'),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final post in _posts)
                  GestureDetector(onTap: () => context.push('/publication/${post.id}'), child: ClipRRect(borderRadius: BorderRadius.circular(14), child: SceneImage(post.scene))),
              ],
            ),
          ] else
            for (final pl in places)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 48, height: 48, child: SceneImage(pl.scene))),
                title: Text(pl.name, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
                subtitle: Text('${pl.kind.label} · ${Fmt.minutes(pl.minutes)}'),
                onTap: () => context.push('/lieu/${pl.id}'),
              ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Expanded(
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: c.ink)),
        Text(label, style: TextStyle(fontSize: 12.5, color: c.muted)),
      ]),
    );
  }
}
