import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/glass.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../../discover/presentation/go_to_place.dart';
import '../../discover/presentation/widgets/go_button.dart';

/// 3.1 Carte vivante : lieux autour de soi, halo d'affluence selon l'heure
/// choisie (maintenant, 20 h, 22 h), fiche courte du lieu sélectionné.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _moods = ['Ce soir', 'Petit budget', 'Plage', 'Maquis'];
  String _mood = 'Ce soir';
  int _when = 0; // 0 maintenant, 20, 22
  Place _selected = Demo.places.first;

  // Positions sur la carte stylisée (fractions), en attendant le vrai fond de carte.
  static const _pos = {
    'fidjrosse': Offset(.22, .72),
    'ganvie': Offset(.78, .12),
    'dantokpa': Offset(.62, .56),
    'saveurs': Offset(.42, .5),
    'amazone': Offset(.5, .62),
    'ouidah': Offset(.06, .78),
  };

  int get _hour => _when == 0 ? DateTime.now().hour : _when;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final top = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final crowd = _selected.crowdAt(_hour);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CityMap(children: [
              const MapMarker(at: Offset(.46, .55), size: Size(44, 44), child: MeDot()),
              for (final p in Demo.places)
                MapMarker(
                  at: _pos[p.id] ?? const Offset(.5, .5),
                  size: const Size(54, 54),
                  child: PlacePin(
                    label: '${p.name}, ${p.crowdAt(_hour).label}',
                    selected: p.id == _selected.id,
                    halo: crowdColor(p.crowdAt(_hour)),
                    onTap: () => setState(() => _selected = p),
                    child: SceneImage(p.scene),
                  ),
                ),
            ]),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: top + 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => context.push('/recherche'),
                  child: WamiGlass(
                    borderRadius: BorderRadius.circular(26),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(children: [
                      WamiIcon(WamiIcons.search, size: 20, color: c.muted),
                      const SizedBox(width: 10),
                      Text('Chercher un lieu, un événement…', style: TextStyle(color: c.muted, fontSize: 15.5)),
                    ]),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      for (final m in _moods)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(m),
                            selected: m == _mood,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _mood = m),
                            shape: const StadiumBorder(),
                            side: BorderSide(color: c.line),
                            backgroundColor: c.card,
                            selectedColor: c.ink,
                            labelStyle: TextStyle(fontWeight: FontWeight.w600, color: m == _mood ? c.bg : c.ink),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 260,
                  child: WamiSegmented<int>(
                    values: const [0, 20, 22],
                    labels: const ['Maintenant', '20 h', '22 h'],
                    selected: _when,
                    onChanged: (v) => setState(() => _when = v),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomPad + 12,
            child: WamiCard(
              onTap: () => context.push('/lieu/${_selected.id}'),
              child: Row(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 84, height: 84, child: SceneImage(_selected.scene))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selected.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.ink)),
                        Text('${_selected.kind.label} · ${_selected.entry ?? ''} · ${Fmt.minutes(_selected.minutes)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: c.muted)),
                        const SizedBox(height: 4),
                        Text(
                          '${crowd.label} ${_when == 0 ? 'maintenant' : 'vers ${_when}h'} · ${Fmt.thousands(_selected.visitedBy)} y sont allés',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: crowdColor(crowd)),
                        ),
                        const SizedBox(height: 8),
                        GoButton(price: _selected.rideFrom, onTap: () => goToPlace(context, _selected.id, returnTo: '/carte')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
