import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/bus.dart';

/// 5.1 Bus Bénin : départ, arrivée, date, puis les trajets des compagnies.
class BusSearchPage extends StatefulWidget {
  const BusSearchPage({super.key});

  @override
  State<BusSearchPage> createState() => _BusSearchPageState();
}

class _BusSearchPageState extends State<BusSearchPage> {
  final _repo = GetIt.I<BusRepository>();
  String _from = 'Cotonou';
  String _to = 'Parakou';
  DateTime _day = DateTime.now().add(const Duration(days: 1));
  bool _cheapest = false;
  List<BusTrip>? _trips;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() {
      _trips = null;
      _error = null;
    });
    final r = await _repo.search(from: _from, to: _to, day: _day);
    if (!mounted) return;
    r.fold((f) => setState(() => _error = f.message), (list) => setState(() => _trips = list));
  }

  Future<void> _pickCity(bool from) async {
    final city = await showWamiActionSheet<String>(context, title: from ? 'Départ' : 'Arrivée', actions: [for (final c in _repo.cities()) WamiDialogAction(label: c, value: c, isDefault: c == (from ? _from : _to))]);
    if (city == null) return;
    setState(() {
      if (from) {
        _from = city;
      } else {
        _to = city;
      }
    });
    await _search();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final trips = [...?_trips]..sort((a, b) => _cheapest ? a.price.compareTo(b.price) : a.depart.compareTo(b.depart));
    final today = DateTime.now();
    return WamiPage(
      title: 'Bus Bénin',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(children: [
                    InkWell(onTap: () => _pickCity(true), child: InfoRow(icon: WamiIcons.pin, text: _from)),
                    const Divider(),
                    InkWell(onTap: () => _pickCity(false), child: InfoRow(icon: WamiIcons.flag, text: _to)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Inverser',
                  onPressed: () {
                    setState(() {
                      final t = _from;
                      _from = _to;
                      _to = t;
                    });
                    _search();
                  },
                  icon: WamiIcon(WamiIcons.swap, color: c.ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (final (label, d) in [('Aujourd’hui', today), ('Demain', today.add(const Duration(days: 1)))])
              ChoiceChip(
                label: Text(label),
                selected: _day.day == d.day && _day.month == d.month,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() => _day = d);
                  _search();
                },
                shape: const StadiumBorder(),
              ),
            ActionChip(
              avatar: WamiIcon(WamiIcons.cal, size: 16, color: c.ink),
              label: Text(Fmt.day(_day)),
              shape: const StadiumBorder(),
              onPressed: () async {
                final d = await pickWamiDateTime(context, initial: _day);
                if (d == null) return;
                setState(() => _day = d);
                await _search();
              },
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Text('Trier : ', style: TextStyle(color: c.muted)),
            ChoiceChip(label: const Text('Plus tôt'), selected: !_cheapest, showCheckmark: false, onSelected: (_) => setState(() => _cheapest = false), shape: const StadiumBorder()),
            const SizedBox(width: 8),
            ChoiceChip(label: const Text('Moins cher'), selected: _cheapest, showCheckmark: false, onSelected: (_) => setState(() => _cheapest = true), shape: const StadiumBorder()),
          ]),
          const SizedBox(height: 10),
          if (_error != null) EmptyState(text: _error!) else if (_trips == null) const Loading(),
          for (final t in trips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WamiCard(
                onTap: () => context.push('/bus/places/${t.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(t.company, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                      const Spacer(),
                      Text(Fmt.fcfa(t.price), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: c.ink)),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Text(Fmt.hour(t.depart), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.ink)),
                      Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Column(children: [
                        Text(Fmt.minutes(t.duration.inMinutes), style: TextStyle(fontSize: 12, color: c.muted)),
                        Divider(color: c.line, thickness: 1.5),
                      ]))),
                      Text(Fmt.hour(t.arrive), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.ink)),
                    ]),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Tag(t.station),
                      for (final a in t.amenities) Tag(a),
                      Tag(t.seatsLeft < 5 ? 'Plus que ${t.seatsLeft} places' : '${t.seatsLeft} places', color: t.seatsLeft < 5 ? WamiColors.orange : null),
                    ]),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
