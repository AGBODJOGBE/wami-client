import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// 4.2 Y aller : destination déjà remplie, choix du véhicule, seul ou à
/// plusieurs. Le paiement se fait à l'arrivée, jamais avant le départ.
class GoPage extends StatefulWidget {
  const GoPage({super.key, required this.placeId});
  final String placeId;

  @override
  State<GoPage> createState() => _GoPageState();
}

class _GoPageState extends State<GoPage> {
  final _repo = GetIt.I<MobilityRepository>();
  late final Place _place = Demo.placeById(widget.placeId);
  List<RideOption> _options = const [];
  RideOption? _selected;
  bool _group = false;

  static const route = [Offset(.46, .55), Offset(.4, .62), Offset(.3, .66), Offset(.22, .72)];

  @override
  void initState() {
    super.initState();
    _repo.estimate(_place).then((r) {
      if (!mounted) return;
      final list = r.valueOrNull ?? const <RideOption>[];
      setState(() {
        _options = list;
        _selected = list.isEmpty ? null : list.first;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final sel = _selected;
    return WamiPage(
      title: 'Y aller',
      padBody: false,
      body: ListView(
        children: [
          SizedBox(
            height: 200,
            child: CityMap(route: route, children: [
              const MapMarker(at: Offset(.46, .55), child: MeDot()),
              MapMarker(at: route.last, size: const Size(30, 30), child: const WamiIcon(WamiIcons.pin, size: 30, color: WamiColors.orange)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WamiCard(
                  child: Column(children: [
                    const InfoRow(icon: WamiIcons.pin, text: 'Ma position · Cadjèhoun'),
                    const Divider(),
                    InfoRow(icon: WamiIcons.flag, text: '${_place.name} · ${Fmt.minutes(_place.minutes)}'),
                  ]),
                ),
                const SizedBox(height: 14),
                WamiSegmented<bool>(values: const [false, true], labels: const ['Seul', 'À plusieurs'], selected: _group, onChanged: (v) {
                  if (v) {
                    context.push('/groupe', extra: _place.id);
                  } else {
                    setState(() => _group = v);
                  }
                }),
                const SizedBox(height: 14),
                if (_options.isEmpty) const Loading(),
                for (final o in _options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _OptionTile(option: o, selected: sel == o, onTap: () {
                      WamiHaptics.tap(context);
                      setState(() => _selected = o);
                    }),
                  ),
                const SizedBox(height: 6),
                Row(children: [
                  WamiIcon(WamiIcons.wallet, size: 18, color: c.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Vous payez à l’arrivée : Mobile Money, portefeuille ou espèces.', style: TextStyle(fontSize: 13, color: c.muted))),
                ]),
              ],
            ),
          ),
        ],
      ),
      bottom: WamiButton(
        label: sel == null ? 'Commander' : 'Commander · ${sel.vehicle.label} · ${Fmt.fcfa(sel.price)}',
        onPressed: sel == null ? null : () => context.push('/recherche-chauffeur', extra: RideDraft(place: _place, option: sel, participants: const [Demo.me])),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.selected, required this.onTap});
  final RideOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? WamiColors.orange.withValues(alpha: context.isDark ? 0.2 : 0.08) : c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: selected ? WamiColors.accent : c.line, width: 1.5)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                WamiIcon(option.vehicle == Vehicle.moto ? WamiIcons.moto : (option.vehicle == Vehicle.van ? WamiIcons.van : WamiIcons.car), size: 28, color: c.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.vehicle.label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                      Text('Arrive dans ${option.pickupMinutes} min · ${option.vehicle.seats} place${option.vehicle.seats > 1 ? 's' : ''}', style: TextStyle(fontSize: 13, color: c.muted)),
                    ],
                  ),
                ),
                Text(Fmt.fcfa(option.price), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: c.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
