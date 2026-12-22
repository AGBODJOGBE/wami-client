import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/stagger.dart';
import '../../../core/widgets/wami_icon.dart';

/// Découvrir — APERÇU du lot 2 : grand titre qui se réduit, puces d'envies
/// collantes, carte à la une. Le fil complet (stories, publications,
/// plein écran) arrive au lot 2.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String _tab = 'for-you';
  String _mood = 'Ce soir';
  static const _moods = ['Ce soir', 'Petit budget', 'Plage', 'Maquis', 'Concerts', 'En famille'];

  void _soon(String what) => showWamiToast(context, '$what arrive au lot suivant.');

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Scaffold(
      backgroundColor: c.bg,
      body: WamiLargeTitlePage(
        title: 'Découvrir',
        subtitle: GestureDetector(
          onTap: () => _soon('Le choix de la ville'),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Cotonou · ce soir'), SizedBox(width: 4), Icon(Icons.expand_more, size: 18)]),
        ),
        actions: [
          WamiBarAction(icon: WamiIcons.search, label: 'Rechercher', onTap: () => _soon('La recherche')),
          WamiBarAction(icon: WamiIcons.bell, label: 'Notifications, nouvelles', badge: true, onTap: () => _soon('Les notifications')),
          WamiBarAction(icon: WamiIcons.send, label: 'Messages, 2 non lus', badge: true, onTap: () => _soon('La messagerie')),
        ],
        onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 900)),
        pinned: SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            itemCount: _moods.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final on = _moods[i] == _mood;
              return ChoiceChip(
                label: Text(_moods[i]),
                selected: on,
                showCheckmark: false,
                onSelected: (_) => setState(() => _mood = _moods[i]),
                shape: const StadiumBorder(),
                side: BorderSide.none,
                backgroundColor: c.glassFill,
                selectedColor: c.ink,
                labelStyle: TextStyle(fontWeight: FontWeight.w600, color: on ? c.bg : c.ink),
              );
            },
          ),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: StaggerIn(
                spacing: 16,
                children: [
                  WamiSegmented<String>(
                    values: const ['for-you', 'following'],
                    labels: const ['Pour vous', 'Abonnements'],
                    selected: _tab,
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  _FeaturedCard(onGo: () async {
                    if (await requireAccount(context, returnTo: '/decouvrir') && context.mounted) {
                      _soon('La commande de course');
                    }
                  }),
                  Container(
                    height: 220,
                    decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(24)),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24),
                    child: Text('Le fil « Pour vous » arrive au lot 2.', textAlign: TextAlign.center, style: TextStyle(color: c.muted)),
                  ),
                  const SizedBox(height: 600),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.onGo});
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox(
        height: 228,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SceneImage(Scene.stage, alignment: Alignment(0, -0.6)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0D000000), Color(0xB8000000)],
                  stops: [0.3, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 0.5)),
                child: const Text('Sélection WAMI · festival', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('WeLovEya 2026', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                        SizedBox(height: 2),
                        Text('26-27 déc. · Place de l’Amazone · 9 min', style: TextStyle(color: Colors.white, fontSize: 13.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: onGo,
                    style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 40)),
                    child: const Text('Y aller · 700 F', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Onglets des lots suivants : même page à grand titre, message d'attente.
class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.title, required this.lot, this.actions = const []});
  final String title;
  final String lot;
  final List<WamiBarAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Scaffold(
      backgroundColor: c.bg,
      body: WamiLargeTitlePage(
        title: title,
        actions: actions,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Cet onglet arrive au $lot.', textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Profil — aperçu : accès aux réglages (affichage) et à la galerie.
class ProfilePreviewTab extends StatelessWidget {
  const ProfilePreviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ComingSoonTab(
      title: 'Profil',
      lot: 'lot 6',
      actions: [WamiBarAction(icon: WamiIcons.gear, label: 'Réglages', onTap: () => context.push('/reglages'))],
    );
  }
}
