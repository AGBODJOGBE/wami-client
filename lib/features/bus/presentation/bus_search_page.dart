import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/bus.dart';

/// 6.1 Bus entre villes : départ, arrivée, date, passagers ; destinations
/// hors du Bénin ; trajet récent. Les départs s'affichent à l'écran suivant.
class BusSearchPage extends StatefulWidget {
  const BusSearchPage({super.key});

  @override
  State<BusSearchPage> createState() => _BusSearchPageState();
}

class _BusSearchPageState extends State<BusSearchPage> {
  final _repo = GetIt.I<BusRepository>();
  String _from = 'Cotonou';
  String _to = 'Parakou';
  late DateTime _day = _today.add(const Duration(days: 1));
  int _passengers = 1;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickCity(bool from) async {
    final city = await showWamiActionSheet<String>(context, title: from ? 'Départ' : 'Arrivée', actions: [
      for (final c in _repo.cities()) WamiDialogAction(label: c, value: c, isDefault: c == (from ? _from : _to)),
    ]);
    if (city == null) return;
    setState(() => from ? _from = city : _to = city);
  }

  void _show() {
    if (_from == _to) {
      showWamiToast(context, 'Choisis deux villes différentes.');
      return;
    }
    context.push(Uri(path: '/bus/departs', queryParameters: {
      'de': _from,
      'a': _to,
      'jour': '${_day.millisecondsSinceEpoch}',
      'n': '$_passengers',
    }).toString());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final weekend = _today.add(Duration(days: (DateTime.saturday - _today.weekday) % 7 == 0 ? 7 : (DateTime.saturday - _today.weekday) % 7));
    final days = [('Aujourd’hui', _today), ('Demain', _today.add(const Duration(days: 1))), (Fmt.day(weekend), weekend)];
    final custom = !days.any((d) => _same(d.$2, _day));
    return WamiPage(
      title: 'Bus entre villes',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            child: Row(children: [
              Expanded(
                child: Column(children: [
                  _City(label: 'Départ', value: _from, onTap: () => _pickCity(true)),
                  Divider(height: 18, color: c.line),
                  _City(label: 'Arrivée', value: _to, onTap: () => _pickCity(false)),
                ]),
              ),
              IconButton.filledTonal(
                tooltip: 'Inverser départ et arrivée',
                onPressed: () => setState(() {
                  final t = _from;
                  _from = _to;
                  _to = t;
                }),
                icon: WamiIcon(WamiIcons.swap, color: c.ink),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('Quand ?'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (label, d) in days)
              ChoiceChip(
                label: Text(label),
                selected: _same(_day, d),
                showCheckmark: false,
                onSelected: (_) => setState(() => _day = d),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _same(_day, d) ? Colors.white : c.ink),
              ),
            ChoiceChip(
              avatar: WamiIcon(WamiIcons.cal, size: 16, color: custom ? Colors.white : c.ink),
              label: Text(custom ? Fmt.day(_day) : 'Autre date'),
              selected: custom,
              showCheckmark: false,
              onSelected: (_) async {
                final d = await pickWamiDateTime(context, initial: _day);
                if (d != null) setState(() => _day = DateTime(d.year, d.month, d.day));
              },
              shape: const StadiumBorder(),
              selectedColor: WamiColors.nuit,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: custom ? Colors.white : c.ink),
            ),
          ]),
          const SizedBox(height: 18),
          WamiCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Passagers', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  Text('Adultes et enfants de plus de 5 ans', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              QtyStepper(value: _passengers, max: 6, label: 'Passagers', onChanged: (v) => setState(() => _passengers = v < 1 ? 1 : v)),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('Aussi entre pays'),
          Wrap(spacing: 8, children: [
            for (final city in const ['Lomé', 'Lagos', 'Niamey'])
              ActionChip(
                avatar: WamiIcon(WamiIcons.globe, size: 15, color: c.ink),
                label: Text(city),
                shape: const StadiumBorder(),
                onPressed: () => setState(() => _to = city),
              ),
          ]),
          const SizedBox(height: 18),
          const SectionTitle('Récents'),
          WamiCard(
            onTap: () {
              setState(() {
                _from = 'Cotonou';
                _to = 'Parakou';
              });
              _show();
            },
            child: Row(children: [
              const WamiIcon(WamiIcons.bus, size: 26, color: WamiColors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Cotonou → Parakou', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  Text('Dès 8 000 F · environ 8 h de route', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            ]),
          ),
          const SizedBox(height: 14),
          Text('Trajets, places et billets fournis par Bus Bénin.', style: TextStyle(fontSize: 12.5, color: c.muted)),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Voir les départs', onPressed: _show),
    );
  }
}

class _City extends StatelessWidget {
  const _City({required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return InkWell(
      onTap: onTap,
      child: Row(children: [
        SizedBox(width: 64, child: Text(label, style: TextStyle(fontSize: 12.5, color: c.muted))),
        Expanded(child: Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: c.ink))),
      ]),
    );
  }
}
