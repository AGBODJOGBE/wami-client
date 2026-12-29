import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';

/// 2.7 Publier une sortie : lieu et visite confirmée, photos, légende,
/// amis identifiés, visibilité (public, abonnés, amis proches).
/// La position exacte n'est jamais publiée, seulement le lieu.
class SharePage extends StatefulWidget {
  const SharePage({super.key, this.placeId});
  final String? placeId;

  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  final _caption = TextEditingController();
  final Set<int> _picked = {0, 1};
  final List<Person> _tagged = [Demo.kevin, Demo.sena];
  String _audience = 'public';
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
    showWamiToast(context, 'Publié ! +10 points. Tes amis le verront dans leur fil.');
    context.go('/fil');
  }

  Future<void> _changePlace() async {
    final id = await showWamiActionSheet<String>(context, title: 'Lieu', actions: [for (final p in Demo.places) WamiDialogAction(label: p.name, value: p.id, isDefault: p.id == _placeId)]);
    if (id != null) setState(() => _placeId = id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final place = Demo.placeById(_placeId);
    final picked = _picked.toList()..sort();
    return WamiPage(
      title: 'Partager ta sortie',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          // Le lieu vient de la course terminée : la visite est confirmée (RG-05).
          WamiCard(
            onTap: _changePlace,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hier · 6 h 40', style: TextStyle(fontSize: 12.5, color: c.muted)),
                    Text(place.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.ink)),
                  ]),
                ),
                const Tag('Visite confirmée', icon: WamiIcons.verified, color: Color(0xFF1B6E45)),
              ]),
              const SizedBox(height: 10),
              RouteLine(icon: WamiIcons.car, meta: '${Fmt.minutes(place.minutes)} · à 3', to: place.name),
            ]),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _roll.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final n = picked.indexOf(i) + 1;
                return Semantics(
                  button: true,
                  selected: n > 0,
                  label: n > 0 ? 'Photo ${i + 1}, choisie en $n' : 'Photo ${i + 1}',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i)),
                    child: SizedBox(
                      width: 96,
                      child: Stack(fit: StackFit.expand, children: [
                        ClipRRect(borderRadius: BorderRadius.circular(16), child: SceneImage(_roll[i])),
                        if (n > 0) DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: WamiColors.accent, width: 3))),
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: n > 0 ? WamiColors.accent : Colors.black26, border: Border.all(color: Colors.white, width: 2)),
                            child: n > 0 ? Center(child: Text('$n', style: const TextStyle(color: WamiColors.nuit, fontSize: 12, fontWeight: FontWeight.w800))) : null,
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _caption,
            maxLines: 3,
            maxLength: 280,
            decoration: InputDecoration(
              hintText: 'Raconte ta sortie…',
              filled: true,
              fillColor: c.bg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 6, children: [
            Padding(padding: const EdgeInsets.only(right: 4), child: Text('Avec', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink))),
            for (final p in _tagged)
              Padding(
                padding: EdgeInsets.zero,
                child: InputChip(
                  avatar: Avatar(p, size: 22),
                  label: Text(p.name.split(' ').first),
                  onDeleted: () => setState(() => _tagged.remove(p)),
                  shape: const StadiumBorder(),
                ),
              ),
            ActionChip(
              avatar: WamiIcon(WamiIcons.plus, size: 14, color: c.ink),
              label: const Text('Identifier'),
              shape: const StadiumBorder(),
              onPressed: () async {
                final id = await showWamiActionSheet<String>(context, title: 'Identifier', actions: [
                  for (final p in const [Demo.kevin, Demo.sena, Demo.joel, Demo.aicha])
                    if (!_tagged.contains(p)) WamiDialogAction(label: p.name, value: p.id),
                ]);
                if (id != null) setState(() => _tagged.add(Demo.people.firstWhere((p) => p.id == id)));
              },
            ),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final (v, l) in const [('public', 'Public'), ('followers', 'Abonnés'), ('close', 'Amis proches')])
              ChoiceChip(
                label: Text(l),
                selected: _audience == v,
                showCheckmark: false,
                onSelected: (_) => setState(() => _audience = v),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _audience == v ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            WamiIcon(WamiIcons.lock, size: 15, color: c.muted),
            const SizedBox(width: 6),
            Expanded(child: Text('Publié après la sortie : ta position n’est jamais montrée en direct.', style: TextStyle(fontSize: 13, color: c.muted))),
          ]),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Publier · +10 points', loading: _sending, onPressed: _picked.isEmpty ? null : _publish),
    );
  }
}
