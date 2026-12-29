import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../domain/lodging.dart';

/// 9.2 Résultats sur la carte : un prix par logement ; toucher un prix
/// met sa carte en avant dans la liste du bas.
class StaysMapPage extends StatefulWidget {
  const StaysMapPage({super.key, required this.kind, this.city = 'Cotonou'});
  final StayKind kind;
  final String city;

  @override
  State<StaysMapPage> createState() => _StaysMapPageState();
}

class _StaysMapPageState extends State<StaysMapPage> {
  final _list = PageController(viewportFraction: .86);
  List<Stay>? _stays;
  int _selected = 0;

  // Positions de démonstration sur la carte stylisée (fractions).
  static const _spots = [Offset(.32, .36), Offset(.62, .3), Offset(.5, .55), Offset(.24, .62), Offset(.74, .58), Offset(.44, .22)];

  @override
  void initState() {
    super.initState();
    GetIt.I<LodgingRepository>().search(city: widget.city, kind: widget.kind).then((r) {
      if (mounted) setState(() => _stays = r.valueOrNull ?? const []);
    });
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  void _select(int i) {
    setState(() => _selected = i);
    _list.animateToPage(i, duration: context.reduceMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final stays = _stays;
    final shown = stays ?? const <Stay>[];
    final unit = widget.kind == StayKind.hotel ? 'la nuit' : 'par mois';
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(children: [
        Positioned.fill(
          child: CityMap(children: [
            for (var i = 0; i < shown.length && i < _spots.length; i++)
              MapMarker(
                at: _spots[i],
                size: const Size(84, 34),
                child: Semantics(
                  button: true,
                  label: '${shown[i].name}, ${Fmt.fcfa(shown[i].pricePerNight)} $unit',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => _select(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == _selected ? WamiColors.nuit : c.card,
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: const [BoxShadow(color: Color(0x3314213D), blurRadius: 10, offset: Offset(0, 3))],
                      ),
                      child: Text(Fmt.fcfa(shown[i].pricePerNight), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: i == _selected ? Colors.white : c.ink)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              const WamiBackButton(),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(23), boxShadow: const [BoxShadow(color: Color(0x2214213D), blurRadius: 12)]),
                  child: Text(
                    stays == null ? widget.city : '${widget.city} · ${stays.length} logement${stays.length > 1 ? 's' : ''}',
                    style: TextStyle(fontWeight: FontWeight.w700, color: c.ink),
                  ),
                ),
              ),
            ]),
          ),
        ),
        if (stays == null)
          const Center(child: Loading())
        else if (stays.isEmpty)
          const Align(alignment: Alignment.bottomCenter, child: Padding(padding: EdgeInsets.all(24), child: EmptyState(text: 'Aucun logement ici pour l’instant. Essaie une autre ville.')))
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
            height: 128,
            child: PageView.builder(
              controller: _list,
              itemCount: stays.length,
              onPageChanged: (i) => setState(() => _selected = i),
              itemBuilder: (context, i) {
                final s = shown[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: WamiCard(
                    padding: const EdgeInsets.all(10),
                    onTap: () => context.push('/hebergement/${s.id}'),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 100, height: 106, child: SceneImage(s.scenes.first))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(s.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                          Text('${s.area} · ★ ${s.rating}', style: TextStyle(fontSize: 12.5, color: c.muted)),
                          const SizedBox(height: 6),
                          Text.rich(TextSpan(children: [
                            TextSpan(text: Fmt.fcfa(s.pricePerNight), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: c.ink)),
                            TextSpan(text: ' $unit', style: TextStyle(fontSize: 12.5, color: c.muted)),
                          ])),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
      ]),
    );
  }
}
