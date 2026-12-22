import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session_cubit.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/wami_text.dart';

/// Réglages — partie Affichage (le reste arrive au lot 7), plus les outils
/// de développement quand `WAMI_DEV_TOOLS` est actif.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final config = GetIt.I<AppConfig>();
    final theme = context.watch<ThemeCubit>();
    final session = context.watch<SessionCubit>();

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(leading: const WamiBackButton(), title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Section(title: 'Affichage', children: [
            WamiSegmented<DisplayMode>(
              values: DisplayMode.values,
              labels: const ['Clair', 'Sombre', 'Automatique'],
              selected: theme.state.mode,
              onChanged: theme.setMode,
            ),
            const SizedBox(height: 8),
            Text('Automatique : sombre de 18 h 30 à 6 h 30.', style: WamiText.footnote.copyWith(color: c.muted)),
          ]),
          if (config.showDevTools)
            _Section(title: 'Développement', children: [
              Text('Rendu', style: WamiText.footnote.copyWith(color: c.muted)),
              const SizedBox(height: 6),
              WamiSegmented<String>(
                values: const ['system', 'ios', 'android'],
                labels: const ['Système', 'iPhone', 'Android'],
                selected: switch (theme.state.platformOverride) {
                  TargetPlatform.iOS => 'ios',
                  TargetPlatform.android => 'android',
                  _ => 'system',
                },
                onChanged: (v) => theme.setPlatformOverride(switch (v) {
                  'ios' => TargetPlatform.iOS,
                  'android' => TargetPlatform.android,
                  _ => null,
                }),
              ),
              const SizedBox(height: 4),
              ListTile(contentPadding: EdgeInsets.zero, title: const Text('Galerie des composants'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/galerie')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rejouer l’intro'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await GetIt.I<KeyValueStore>().remove(StoreKeys.introSeen);
                  if (context.mounted) context.go('/intro');
                },
              ),
            ]),
          if (session.state.isSignedIn)
            _Section(title: 'Compte', children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Se déconnecter', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                onTap: () async {
                  final ok = await showWamiAlert<bool>(
                    context,
                    title: 'Se déconnecter ?',
                    message: 'Vous pourrez revenir avec votre numéro.',
                    actions: const [
                      WamiDialogAction(label: 'Annuler', value: false),
                      WamiDialogAction(label: 'Se déconnecter', value: true, isDestructive: true),
                    ],
                  );
                  if (ok == true && context.mounted) {
                    await context.read<SessionCubit>().signOut();
                    if (context.mounted) context.go('/bienvenue');
                  }
                },
              ),
            ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title, style: WamiText.footnote.copyWith(color: c.muted, fontWeight: FontWeight.w600)),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ],
      ),
    );
  }
}
