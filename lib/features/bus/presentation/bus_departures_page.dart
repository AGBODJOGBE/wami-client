import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/bus.dart';

enum _Sort { earliest, cheapest, fastest }

/// 6.2 Départs : trajets des compagnies, tri, places restantes, conditions
/// d'annulation. Les compagnies sont des exemples (données Bus Bénin).
class BusDeparturesPage extends StatefulWidget {
  const BusDeparturesPage({super.key, required this.from, required this.to, required this.day, required this.passengers});
  final String from;
  final String to;
  final DateTime day;
  final int passengers;

  @override
  State<BusDeparturesPage> createState() => _BusDeparturesPageState();
}

class _BusDeparturesPageState extends State<BusDeparturesPage> {
  List<BusTrip>? _trips;
  String? _error;
  _Sort _sort = _Sort.earliest;

  // À valider avec Bus Bénin : conditions réelles par compagnie.
  static const _policies = {
    'Compagnie A': 'Annulation gratuite 24 h avant',
    'Compagnie B': 'Annulation 50 % 24 h avant',
    'Compagnie C': 'Non remboursable',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _trips = null;
      _error = null;
    });
    final r = await GetIt.I<BusRepository>().search(from: widget.from, to: widget.to, day: widget.day);
    if (!mounted) return;
    r.fold((f) => setState(() => _error = f.message), (list) => setState(() => _trips = list));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final trips = [...?_trips]
      ..sort((a, b) => switch (_sort) {
            _Sort.earliest => a.depart.compareTo(b.depart),
            _Sort.cheapest => a.price.compareTo(b.price),
            _Sort.fastest => a.duration.compareTo(b.duration),
          });
    final enough = trips.where((t) => t.seatsLeft >= widget.passengers).toList();
    return WamiPage(
      title: '${widget.from} → ${widget.to}',
      body: ListView(
        children: [
          Text('${Fmt.day(widget.day)} · ${widget.passengers} passager${widget.passengers > 1 ? 's' : ''}', style: TextStyle(color: c.muted)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (final (v, l) in const [(_Sort.earliest, 'Plus tôt'), (_Sort.cheapest, 'Moins cher'), (_Sort.fastest, 'Plus rapide')])
              ChoiceChip(
                label: Text(l),
                selected: _sort == v,
                showCheckmark: false,
                onSelected: (_) => setState(() => _sort = v),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _sort == v ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 12),
          if (_error != null)
            EmptyState(text: _error!, action: 'Réessayer', onAction: _load)
          else if (_trips == null)
            const Loading()
          else if (enough.isEmpty)
            EmptyState(text: 'Plus assez de places ce jour-là. Essaie une autre date.', action: 'Changer la date', onAction: () => context.pop()),
          for (final t in enough)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WamiCard(
                onTap: () => context.push('/bus/places/${t.id}'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Text(t.company, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
                    Text(Fmt.fcfa(t.price * widget.passengers), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: c.ink)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Text(Fmt.hour(t.depart), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(children: [
                          Text(Fmt.minutes(t.duration.inMinutes), style: TextStyle(fontSize: 12, color: c.muted)),
                          const SizedBox(height: 4),
                          Row(children: [
                            Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 2))),
                            Expanded(child: Container(height: 2, color: c.line)),
                            const WamiIcon(WamiIcons.bus, size: 16, color: WamiColors.orange),
                            Expanded(child: Container(height: 2, color: c.line)),
                            Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink)),
                          ]),
                        ]),
                      ),
                    ),
                    Text(Fmt.hour(t.arrive), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
                  ]),
                  const SizedBox(height: 10),
                  Text(
                    '${t.amenities.isEmpty ? 'Standard' : t.amenities.join(' · ')} · ${t.seatsLeft < 5 ? 'plus que ${t.seatsLeft} places' : '${t.seatsLeft} places'}',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: t.seatsLeft < 5 ? WamiColors.orange : c.ink),
                  ),
                  Text('${t.station} · ${_policies[t.company] ?? 'Conditions de la compagnie'}', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
            ),
          const SizedBox(height: 6),
          Text('Les noms de compagnies sont des exemples. Données Bus Bénin.', style: TextStyle(fontSize: 12, color: c.muted)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
