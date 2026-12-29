import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qr_code.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../discover/presentation/go_to_place.dart';
import '../domain/bus.dart';

/// 6.5 Billet : trajet, code QR hors connexion, course jusqu'à la gare,
/// suivi du bus, logement à l'arrivée.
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
    final leave = trip.depart.subtract(const Duration(minutes: 40));
    return WamiPage(
      title: 'Ton billet',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(trip.company, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
                const Tag('Confirmé', icon: WamiIcons.check, color: Color(0xFF1B6E45)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(Fmt.hour(trip.depart), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: c.ink)),
                    Text('${trip.from}, ${trip.station.replaceFirst('Gare de ', '')}', style: TextStyle(fontSize: 12.5, color: c.muted)),
                  ]),
                ),
                Column(children: [
                  const WamiIcon(WamiIcons.bus, color: WamiColors.orange),
                  Text(Fmt.minutes(trip.duration.inMinutes), style: TextStyle(fontSize: 11.5, color: c.muted)),
                ]),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(Fmt.hour(trip.arrive), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: c.ink)),
                    Text(trip.to, style: TextStyle(fontSize: 12.5, color: c.muted)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _Cell('Date', Fmt.day(trip.depart)),
                _Cell('Place', '${t.seat}'),
                _Cell('Voyageur', t.passenger.split(' ').first),
              ]),
              const SizedBox(height: 16),
              Center(child: DemoQrCode(data: t.code)),
              const SizedBox(height: 8),
              Text(t.code, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, color: c.ink)),
              Text('Marche sans connexion', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: c.muted)),
            ]),
          ),
          const SizedBox(height: 12),
          WamiCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Aller à la gare', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              const SizedBox(height: 10),
              RouteLine(icon: WamiIcons.moto, meta: 'Départ ${Fmt.hour(leave)} · ≈ 700 F', to: trip.station.replaceFirst('Gare de ', '')),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => goToPlace(context, 'dantokpa', returnTo: '/bus/billet/${t.id}'),
                    style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                    child: const Text('Programmer', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => context.push('/bus/radar/${trip.id}'),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 44), side: BorderSide(color: c.line)),
                  child: Text('Suivre le bus', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WamiCard(
            onTap: () => context.push('/hebergement'),
            child: Row(children: [
              const WamiIcon(WamiIcons.bed, color: WamiColors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Dormir à ${trip.to}', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  Text('Hôtels et appartements près de la gare', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            ]),
          ),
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
