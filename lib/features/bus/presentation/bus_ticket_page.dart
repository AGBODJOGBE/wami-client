import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qr_code.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../discover/presentation/widgets/go_button.dart';
import '../domain/bus.dart';

/// 5.4 Billet : code QR, trajet, place, course jusqu'à la gare, suivi du bus.
class BusTicketPage extends StatefulWidget {
  const BusTicketPage({super.key, required this.ticketId});
  final String ticketId;

  @override
  State<BusTicketPage> createState() => _BusTicketPageState();
}

class _BusTicketPageState extends State<BusTicketPage> {
  BusTicket? _t;

  @override
  void initState() {
    super.initState();
    GetIt.I<BusRepository>().ticket(widget.ticketId).then((r) {
      if (mounted) setState(() => _t = r.valueOrNull);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final t = _t;
    if (t == null) return const WamiPage(title: 'Billet', body: Loading());
    final trip = t.trip;
    return WamiPage(
      title: 'Votre billet',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Text('${trip.from} → ${trip.to}', style: WamiText.title2.copyWith(color: c.ink)),
              Text('${trip.company} · ${Fmt.day(trip.depart)}', style: TextStyle(color: c.muted)),
              const SizedBox(height: 16),
              DemoQrCode(data: t.code),
              const SizedBox(height: 8),
              Text(t.code, style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, color: c.ink)),
              const SizedBox(height: 16),
              Row(children: [
                _Cell('Départ', Fmt.hour(trip.depart)),
                _Cell('Place', '${t.seat}'),
                _Cell('Voyageur', t.passenger.split(' ').first),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WamiCard(
            child: Row(children: [
              Expanded(child: InfoRow(icon: WamiIcons.pin, text: '${trip.station}\nArrivez 30 min avant le départ')),
              GoButton(price: 900, label: 'Course', onTap: () => context.push('/y-aller/dantokpa')),
            ]),
          ),
          const SizedBox(height: 12),
          WamiButton.secondary(label: 'Suivre le bus en direct', onPressed: () => context.push('/bus/radar/${trip.id}')),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Expanded(
      child: Column(children: [
        Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
        Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.ink)),
      ]),
    );
  }
}
