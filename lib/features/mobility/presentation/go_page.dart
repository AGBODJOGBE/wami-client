import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/dialogs.dart';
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

/// 4.2 Choisir le véhicule : destination déjà remplie, cinq gammes (moto à
/// VIP), moyen de paiement. Le paiement se fait à l'arrivée.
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
  String _payment = 'Espèces';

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

  Future<void> _choosePayment() async {
    final m = await showWamiActionSheet<String>(context, title: 'Paiement à l’arrivée', actions: const [
      WamiDialogAction(label: 'Espèces', value: 'Espèces'),
      WamiDialogAction(label: 'MTN MoMo', value: 'MTN MoMo'),
      WamiDialogAction(label: 'Moov Money', value: 'Moov Money'),
      WamiDialogAction(label: 'Solde WAMI', value: 'Solde WAMI'),
    ]);
    if (m != null) setState(() => _payment = m);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final sel = _selected;
    return WamiPage(
      title: 'Choisir le véhicule',
      padBody: false,
      body: ListView(
        children: [
          SizedBox(
            height: 190,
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
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  child: Row(children: [
                    Column(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 2))),
                      Container(width: 2, height: 22, color: c.line),
                      const WamiIcon(WamiIcons.pin, size: 14, color: WamiColors.orange),
                    ]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Ma position · Vèdoko', style: TextStyle(fontSize: 13, color: c.muted)),
                        const SizedBox(height: 10),
                        Text('${_place.name}, ${_place.area.split(', ').last}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                      ]),
                    ),
                    ActionChip(
                      avatar: WamiIcon(WamiIcons.clock, size: 14, color: c.ink),
                      label: const Text('Maintenant'),
                      shape: const StadiumBorder(),
                      onPressed: () => context.push('/sortie'),
                    ),
                  ]),
                ),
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
                const SizedBox(height: 4),
                InkWell(
                  onTap: _choosePayment,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(children: [
                      WamiIcon(WamiIcons.wallet, size: 18, color: c.ink),
                      const SizedBox(width: 8),
                      Text('Paiement', style: TextStyle(color: c.muted)),
                      const Spacer(),
                      Text(_payment, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                      const SizedBox(width: 4),
                      WamiIcon(WamiIcons.chev, size: 14, color: c.muted),
                    ]),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/groupe', extra: _place.id),
                  icon: WamiIcon(WamiIcons.users, size: 16, color: c.tint),
                  label: Text('Y aller à plusieurs · prix divisé', style: TextStyle(color: c.tint, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: WamiButton(
        label: sel == null ? 'Commander' : 'Commander · ${Fmt.fcfa(sel.price)}',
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
                WamiIcon(switch (option.vehicle) { Vehicle.moto || Vehicle.tricycle => WamiIcons.moto, Vehicle.van => WamiIcons.van, _ => WamiIcons.car }, size: 28, color: c.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.vehicle.label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                      Text('${option.pickupMinutes} min · ${option.vehicle.seats} place${option.vehicle.seats > 1 ? 's' : ''}${option.vehicle.extra == null ? '' : ' · ${option.vehicle.extra}'}', style: TextStyle(fontSize: 13, color: c.muted)),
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
