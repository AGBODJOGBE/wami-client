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
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';

/// 10.5 Réglages : apparence, confidentialité (profil public, « Ils y sont
/// allés », invitations), notifications, compte, aide et sécurité. Outils de
/// développement quand `WAMI_DEV_TOOLS` est actif.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _inviters = 'Abonnés que je suis aussi';

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final config = GetIt.I<AppConfig>();
    final theme = context.watch<ThemeCubit>();
    final session = context.watch<SessionCubit>();

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(leading: const WamiBackButton(), title: const Text('Réglages'), backgroundColor: c.bg, surfaceTintColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Section(title: 'Apparence', children: [
            WamiSegmented<DisplayMode>(
              values: DisplayMode.values,
              labels: const ['Clair', 'Sombre', 'Auto'],
              selected: theme.state.mode,
              onChanged: theme.setMode,
            ),
            const SizedBox(height: 8),
            Text('Auto : sombre de 18 h 30 à 6 h 30.', style: WamiText.footnote.copyWith(color: c.muted)),
          ]),
          _Section(title: 'Confidentialité', children: [
            const _Toggle('Profil public', true, detail: 'Tout le monde voit tes sorties publiques'),
            const _Toggle('Apparaître dans « Ils y sont allés »', true, detail: 'Sur les pages des lieux, pour tes abonnés'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Qui peut m’inviter'),
              subtitle: Text(_inviters),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showWamiActionSheet<String>(context, title: 'Qui peut m’inviter', actions: const [
                WamiDialogAction(label: 'Abonnés que je suis aussi', value: 'mutual', isDefault: true),
                WamiDialogAction(label: 'Tous mes abonnés', value: 'followers'),
                WamiDialogAction(label: 'Personne', value: 'none'),
              ]).then((v) {
                if (v != null && context.mounted) showWamiToast(context, 'Préférence enregistrée');
              }),
            ),
            const _Toggle('Les inconnus peuvent m’écrire (en demande)', true),
            const _Toggle('Retrouver mes amis avec mes contacts', false),
          ]),
          if (session.state.isSignedIn)
            _Section(title: 'Compte', children: [
              ListTile(contentPadding: EdgeInsets.zero, title: const Text('Numéro'), trailing: Text('+229 01 97 •• •• 38', style: TextStyle(color: c.muted))),
              _Link('Vérifier mon profil', () => context.push('/verification')),
              _Link('Portefeuille et points', () => context.push('/portefeuille')),
              _Link('Mes activités', () => context.go('/activites')),
            ]),
          const _Section(title: 'Notifications', children: [
            _Toggle('Invitations et messages', true),
            _Toggle('Événements de mes envies', true),
            _Toggle('Promotions', false),
          ]),
          const _Section(title: 'Données mobiles', children: [
            _Toggle('Vidéos en Wi-Fi seulement', true),
            _Toggle('Photos en qualité réduite', false),
          ]),
          _Section(title: 'Aide', children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aide et sécurité'),
              subtitle: const Text('Urgence, signaler, contacts de confiance'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/aide'),
            ),
            _Link('Conditions d’utilisation', () => showWamiToast(context, 'Texte fourni par le juriste (à venir)')),
            _Link('Politique de confidentialité (APDP)', () => showWamiToast(context, 'Texte fourni par le juriste (à venir)')),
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
                    message: 'Tu pourras revenir avec ton numéro.',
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
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Supprimer mon compte', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                subtitle: const Text('Effectif sous 30 jours (RG-03)'),
                onTap: () async {
                  final ok = await showWamiAlert<bool>(
                    context,
                    title: 'Supprimer ton compte ?',
                    message: 'Tes publications et ton profil disparaissent sous 30 jours. Tu peux annuler en te reconnectant avant.',
                    actions: const [
                      WamiDialogAction(label: 'Annuler', value: false, isDefault: true),
                      WamiDialogAction(label: 'Supprimer', value: true, isDestructive: true),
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

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(contentPadding: EdgeInsets.zero, title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: onTap);
  }
}

/// Interrupteur du système (iOS ou Material). Démo : état local ; à
/// enregistrer côté serveur (préférences de notification et de confidentialité).
class _Toggle extends StatefulWidget {
  const _Toggle(this.label, this.initial, {this.detail});
  final String label;
  final bool initial;
  final String? detail;

  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  late bool _on = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(widget.label),
      subtitle: widget.detail == null ? null : Text(widget.detail!),
      value: _on,
      activeTrackColor: WamiColors.orange,
      onChanged: (v) => setState(() => _on = v),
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
