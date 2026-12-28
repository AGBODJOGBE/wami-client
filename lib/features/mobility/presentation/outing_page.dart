import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// 4.7 Sortie planifiée : destination, date et heure, budget, véhicule.
class OutingPage extends StatefulWidget {
  const OutingPage({super.key});

  @override
  State<OutingPage> createState() => _OutingPageState();
}

class _OutingPageState extends State<OutingPage> {
  final _repo = GetIt.I<MobilityRepository>();
  Place _place = Demo.placeById('fidjrosse');
  DateTime _when = DateTime.now().add(const Duration(hours: 3));
  int? _budget;
  List<RideOption> _options = const [];
  RideOption? _option;
  bool _saving = false;

  static const _budgets = [1000, 3000, 5000];

  @override
  void initState() {
    super.initState();
    _estimate();
  }

  Future<void> _estimate() async {
    final r = await _repo.estimate(_place);
    if (!mounted) return;
    final list = r.valueOrNull ?? const <RideOption>[];
    setState(() {
      _options = list;
      _option = list.isEmpty ? null : list.first;
    });
  }

  Future<void> _save() async {
    final o = _option;
    if (o == null) return;
    setState(() => _saving = true);
    final r = await _repo.scheduleOuting(_place, _when, o);
    if (!mounted) return;
    setState(() => _saving = false);
    await r.fold(
      (f) async => showWamiToast(context, f.message),
      (_) async {
        WamiHaptics.success(context);
        await showWamiAlert<void>(context, title: 'Sortie programmée', message: '${Fmt.day(_when)} à ${Fmt.hour(_when)} vers ${_place.name}. Un chauffeur sera confirmé 30 minutes avant.', actions: const [
          WamiDialogAction(label: 'OK', value: null, isDefault: true),
        ]);
        if (mounted) context.go('/activites');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final o = _option;
    return WamiPage(
      title: 'Sortie planifiée',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            onTap: () async {
              final id = await showWamiActionSheet<String>(context, title: 'Destination', actions: [for (final p in Demo.places) WamiDialogAction(label: p.name, value: p.id)]);
              if (id == null) return;
              setState(() => _place = Demo.placeById(id));
              await _estimate();
            },
            child: InfoRow(icon: WamiIcons.flag, text: _place.name, trailing: Text('Changer', style: TextStyle(color: c.tint))),
          ),
          const SizedBox(height: 10),
          WamiCard(
            onTap: () async {
              final d = await pickWamiDateTime(context, initial: _when);
              if (d != null) setState(() => _when = d);
            },
            child: InfoRow(icon: WamiIcons.cal, text: '${Fmt.day(_when)} · ${Fmt.hour(_when)}', trailing: Text('Modifier', style: TextStyle(color: c.tint))),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Budget'),
          Wrap(spacing: 8, children: [
            for (final b in _budgets)
              ChoiceChip(
                label: Text(Fmt.fcfa(b)),
                selected: _budget == b,
                showCheckmark: false,
                onSelected: (_) => setState(() => _budget = _budget == b ? null : b),
                shape: const StadiumBorder(),
                selectedColor: c.ink,
                labelStyle: TextStyle(color: _budget == b ? c.bg : c.ink, fontWeight: FontWeight.w600),
              ),
          ]),
          const SizedBox(height: 16),
          const SectionTitle('Véhicule'),
          for (final opt in _options.where((x) => _budget == null || x.price <= _budget!))
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: opt == o,
              onTap: () => setState(() => _option = opt),
              leading: Icon(opt == o ? Icons.check_circle : Icons.circle_outlined, color: opt == o ? c.tint : c.muted),
              title: Text(opt.vehicle.label, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
              trailing: Text(Fmt.fcfa(opt.price), style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
            ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(
        label: o == null ? 'Programmer' : 'Programmer · ${o.vehicle.label} · ${Fmt.fcfa(o.price)}',
        loading: _saving,
        onPressed: o == null ? null : _save,
      ),
    );
  }
}
