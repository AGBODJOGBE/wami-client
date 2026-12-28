import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/session/session_cubit.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';

/// 10.4 Moi (onglet) : identité, chiffres, badges de sortie, sorties, envies,
/// lieux visités. Sans compte : invitation à se connecter (RG-61).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _tab = 'posts';
  List<Post> _posts = const [];

  @override
  void initState() {
    super.initState();
    GetIt.I<CatalogRepository>().postsBy('me').then((r) {
      if (mounted) setState(() => _posts = r.valueOrNull ?? const []);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final session = context.watch<SessionCubit>().state;
    final dark = context.isDark;
    final me = Demo.me;
    return Scaffold(
      backgroundColor: c.bg,
      body: WamiLargeTitlePage(
        title: 'Moi',
        subtitle: session.isSignedIn ? Text('@${me.handle} · Cotonou') : null,
        bottomInset: 120,
        actions: [
          WamiBarAction(icon: WamiIcons.wallet, label: 'Portefeuille', onTap: () => context.push('/portefeuille')),
          WamiBarAction(icon: dark ? WamiIcons.sun : WamiIcons.moon, label: dark ? 'Passer en mode clair' : 'Passer en mode sombre', onTap: () => context.read<ThemeCubit>().toggle()),
          WamiBarAction(icon: WamiIcons.gear, label: 'Réglages', onTap: () => context.push('/reglages')),
        ],
        slivers: [
          if (!session.isSignedIn)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(text: 'Connecte-toi pour publier tes sorties, suivre tes amis et retrouver tes billets.', action: 'Se connecter', onAction: () => context.push('/connexion', extra: '/profil')),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.list(children: [
                Row(children: [
                  Avatar(me, size: 76),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(session.firstName ?? me.name, style: WamiText.title2.copyWith(color: c.ink)),
                        const SizedBox(width: 6),
                        const WamiIcon(WamiIcons.verified, size: 18, color: WamiColors.orange, semanticLabel: 'Profil vérifié'),
                      ]),
                      Text('Plage le samedi, maquis le vendredi, Ganvié quand il fait beau.', style: TextStyle(color: c.muted)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                Row(children: const [_Stat('23', 'sorties'), _Stat('41', 'lieux'), _Stat('312', 'abonnés')]),
                const SizedBox(height: 14),
                // Badges de sortie : gagnés par les visites confirmées par une course (RG-05).
                Row(children: const [
                  _Badge(WamiIcons.pin, 'Exploratrice', '41 lieux'),
                  SizedBox(width: 8),
                  _Badge(WamiIcons.ticket, 'Fan de live', '12 concerts'),
                  SizedBox(width: 8),
                  _Badge(WamiIcons.users, 'Organisatrice', '8 sorties'),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push('/verification'),
                      style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                      child: const Text('Modifier le profil'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push('/messages'),
                      icon: const WamiIcon(WamiIcons.share, size: 16, color: Colors.white),
                      label: const Text('Partager mon profil', style: TextStyle(fontWeight: FontWeight.w700)),
                      style: FilledButton.styleFrom(backgroundColor: WamiColors.nuit, foregroundColor: Colors.white, shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                WamiSegmented<String>(values: const ['posts', 'wishes', 'places'], labels: const ['Sorties', 'Envies', 'Lieux'], selected: _tab, onChanged: (v) => setState(() => _tab = v)),
                const SizedBox(height: 12),
              ]),
            ),
            if (_tab == 'posts')
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.count(crossAxisCount: 3, mainAxisSpacing: 4, crossAxisSpacing: 4, children: [
                  for (final p in _posts)
                    GestureDetector(onTap: () => context.push('/immersif/${p.id}'), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: SceneImage(p.scene))),
                ]),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.list(children: [
                  if (_tab == 'wishes')
                    WamiCard(
                      onTap: () => context.push('/groupe', extra: 'ganvie'),
                      child: Row(children: [
                        AvatarStack([me, Demo.kevin]),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Kevin a la même envie que toi : Ganvié', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600))),
                      ]),
                    ),
                  for (final pl in Demo.places.take(_tab == 'wishes' ? 2 : 4))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 48, height: 48, child: SceneImage(pl.scene))),
                      title: Text(pl.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${pl.kind.label} · ${Fmt.minutes(pl.minutes)}'),
                      onTap: () => context.push('/lieu/${pl.id}'),
                    ),
                ]),
              ),
          ],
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
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.ink)),
        Text(label, style: TextStyle(fontSize: 12.5, color: c.muted)),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.title, this.sub);
  final String icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Expanded(
      child: Semantics(
        label: 'Badge $title, $sub',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.line, width: 0.5)),
          child: Column(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: Center(child: WamiIcon(icon, size: 20, color: WamiColors.orange)),
            ),
            const SizedBox(height: 6),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.ink)),
            Text(sub, style: TextStyle(fontSize: 11.5, color: c.muted)),
          ]),
        ),
      ),
    );
  }
}
