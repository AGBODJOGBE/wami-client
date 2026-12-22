import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';

/// 4.6 Partager la sortie : photos, légende, lieu identifié, visibilité.
/// La position exacte n'est jamais publiée, seulement le lieu.
class SharePage extends StatefulWidget {
  const SharePage({super.key, this.placeId});
  final String? placeId;

  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  final _caption = TextEditingController();
  final Set<int> _picked = {0};
  bool _public = true;
  bool _sending = false;
  late String _placeId = widget.placeId ?? Demo.places.first.id;

  // Démo : pellicule simulée. À brancher : sélecteur de photos du système.
  static const _roll = [Scene.beach, Scene.lagoon, Scene.maquis, Scene.stage, Scene.market, Scene.beach];

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    WamiHaptics.success(context);
    showWamiToast(context, 'Publié ! Vos amis le verront dans leur fil.');
    context.go('/decouvrir');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final place = Demo.placeById(_placeId);
    return WamiPage(
      title: 'Partager la sortie',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (var i = 0; i < _roll.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i)),
                  child: Stack(fit: StackFit.expand, children: [
                    ClipRRect(borderRadius: BorderRadius.circular(10), child: SceneImage(_roll[i])),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _picked.contains(i) ? WamiColors.orange : Colors.black26,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: _picked.contains(i)
                            ? Center(child: Text('${_picked.toList().indexOf(i) + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)))
                            : null,
                      ),
                    ),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _caption,
            maxLines: 3,
            maxLength: 280,
            decoration: InputDecoration(
              hintText: 'Racontez votre sortie…',
              filled: true,
              fillColor: c.bg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          WamiCard(
            onTap: () async {
              final id = await showWamiActionSheet<String>(context, title: 'Lieu', actions: [for (final p in Demo.places) WamiDialogAction(label: p.name, value: p.id, isDefault: p.id == _placeId)]);
              if (id != null) setState(() => _placeId = id);
            },
            child: Row(children: [
              const WamiIcon(WamiIcons.pin, color: WamiColors.orange),
              const SizedBox(width: 10),
              Expanded(child: Text(place.name, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink))),
              Text('Changer', style: TextStyle(color: c.tint)),
            ]),
          ),
          const SizedBox(height: 14),
          WamiSegmented<bool>(values: const [true, false], labels: const ['Public', 'Mes amis'], selected: _public, onChanged: (v) => setState(() => _public = v)),
          const SizedBox(height: 8),
          Text('Votre position exacte n’est jamais publiée, seulement le lieu.', style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Publier', loading: _sending, onPressed: _picked.isEmpty ? null : _publish),
    );
  }
}
