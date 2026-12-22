import 'package:flutter/material.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/check_row.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/glass.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/moto_loader.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';

/// Galerie (développement) : chaque composant adaptatif, à comparer en
/// passant de « iPhone » à « Android » dans Réglages › Développement.
class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _field = TextEditingController();
  int _seg = 0;
  bool _check = true;
  bool _switch = false;
  bool _loading = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    Widget title(String t) => Padding(padding: const EdgeInsets.fromLTRB(0, 24, 0, 10), child: Text(t, style: WamiText.headline.copyWith(color: c.ink)));

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(leading: const WamiBackButton(), title: Text(context.isCupertino ? 'Galerie · iPhone' : 'Galerie · Android')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        children: [
          title('Boutons'),
          WamiButton(label: 'Principal', onPressed: () => setState(() => _loading = !_loading), loading: _loading),
          const SizedBox(height: 8),
          const WamiButton(label: 'Désactivé', onPressed: null),
          const SizedBox(height: 8),
          WamiButton.secondary(label: 'Secondaire', onPressed: () {}),
          WamiTextLink(label: 'Lien texte', onPressed: () {}),
          title('Segments, case, interrupteur'),
          WamiSegmented<int>(values: const [0, 1, 2], labels: const ['Clair', 'Sombre', 'Auto'], selected: _seg, onChanged: (v) => setState(() => _seg = v)),
          const SizedBox(height: 8),
          WamiCheckRow(value: _check, onChanged: (v) => setState(() => _check = v), child: const Text('J’ai 18 ans ou plus.')),
          Row(children: [const Expanded(child: Text('Retrouver mes amis')), Switch.adaptive(value: _switch, onChanged: (v) => setState(() => _switch = v), activeTrackColor: WamiColors.orange)]),
          title('Fenêtres'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
              onPressed: () => showWamiAlert<bool>(context, title: 'Annuler la course ?', message: 'Des frais de 300 F peuvent s’appliquer.', actions: const [
                WamiDialogAction(label: 'Garder', value: false, isDefault: true),
                WamiDialogAction(label: 'Annuler la course', value: true, isDestructive: true),
              ]),
              child: const Text('Alerte'),
            ),
            OutlinedButton(
              onPressed: () => showWamiActionSheet<String>(context, title: 'Votre ville', actions: const [
                WamiDialogAction(label: 'Cotonou', value: 'cotonou', isDefault: true),
                WamiDialogAction(label: 'Porto-Novo', value: 'porto-novo'),
                WamiDialogAction(label: 'Ouidah', value: 'ouidah'),
              ]),
              child: const Text('Menu d’actions'),
            ),
            OutlinedButton(onPressed: () => showWamiToast(context, 'Lien copié'), child: const Text('Message bref')),
          ]),
          title('Champ'),
          WamiField(controller: _field, prefix: WamiIcon(WamiIcons.user, size: 20, color: c.ink), hint: 'Votre prénom'),
          title('Verre (iPhone) / surface opaque (Android)'),
          SizedBox(
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(20), child: const SceneImage(Scene.beach)),
                Center(
                  child: WamiGlass(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      WamiRoundButton(action: WamiBarAction(icon: WamiIcons.search, label: 'Rechercher', onTap: () {})),
                      const SizedBox(width: 8),
                      WamiRoundButton(action: WamiBarAction(icon: WamiIcons.bell, label: 'Notifications', badge: true, onTap: () {})),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          title('Attente'),
          const Center(child: MotoRunning(accessory: MotoAccessory.sms)),
          const Center(child: MotoRunning(accessory: MotoAccessory.pin, width: 160)),
          title('Icônes WAMI'),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final n in const [WamiIcons.compass, WamiIcons.map, WamiIcons.ticket, WamiIcons.user, WamiIcons.go, WamiIcons.bell, WamiIcons.send, WamiIcons.search, WamiIcons.pin, WamiIcons.heart, WamiIcons.share, WamiIcons.wallet])
                WamiIcon(n, color: c.ink),
            ],
          ),
        ],
      ),
    );
  }
}
