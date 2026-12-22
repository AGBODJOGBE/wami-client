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

/// 6.1 Mon profil : identité, chiffres, publications, envies, lieux visités.
/// Sans compte : invitation à se connecter (RG-61).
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
        title: session.isSignedIn ? '@${me.handle}' : 'Profil',
        actions: [
          WamiBarAction(icon: dark ? WamiIcons.sun : WamiIcons.moon, label: dark ? 'Passer en mode clair' : 'Passer en mode sombre', onTap: () => context.read<ThemeCubit>().toggle()),
          WamiBarAction(icon: WamiIcons.gear, label: 'Réglages', onTap: () => context.push('/reglages')),
        ],
        slivers: [
          if (!session.isSignedIn)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(text: 'Connectez-vous pour publier vos sorties, suivre vos amis et retrouver vos billets.', action: 'Se connecter', onAction: () => context.push('/connexion', extra: '/profil')),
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
                      Text('Toujours partante pour un maquis ou une plage. Cotonou.', style: TextStyle(color: c.muted)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                Row(children: const [_Stat('34', 'sorties'), _Stat('412', 'abonnés'), _Stat('188', 'abonnements')]),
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
                    child: FilledButton(
                      onPressed: () => context.push('/portefeuille'),
                      style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                      child: const Text('320 points', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                WamiSegmented<String>(values: const ['posts', 'wishes', 'places'], labels: const ['Publications', 'Envies', 'Lieux visités'], selected: _tab, onChanged: (v) => setState(() => _tab = v)),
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
                        Expanded(child: Text('Kevin a la même envie que vous : Ganvié', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600))),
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
