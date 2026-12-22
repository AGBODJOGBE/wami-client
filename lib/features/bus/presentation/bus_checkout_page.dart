import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/bus.dart';

/// 5.3 Paiement Bus Bénin : place bloquée 10 min, voyageur, récapitulatif.
/// L'argent va à la compagnie via Bus Bénin ; WAMI touche une commission
/// unique, la même pour toutes les compagnies.
class BusCheckoutPage extends StatefulWidget {
  const BusCheckoutPage({super.key, required this.hold});
  final BusHold hold;

  @override
  State<BusCheckoutPage> createState() => _BusCheckoutPageState();
}

class _BusCheckoutPageState extends State<BusCheckoutPage> {
  final _name = TextEditingController(text: 'Afi Dossou');
  late Timer _timer;
  Duration _left = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() => setState(() => _left = widget.hold.expiresAt.difference(DateTime.now()));

  @override
  void dispose() {
    _timer.cancel();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final t = widget.hold.trip;
    final expired = _left.isNegative;
    final mm = _left.inMinutes.toString().padLeft(2, '0');
    final ss = (_left.inSeconds % 60).toString().padLeft(2, '0');
    return WamiPage(
      title: 'Paiement Bus Bénin',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: WamiColors.nuit, borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              WamiIcon(WamiIcons.shield, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text('Paiement sécurisé par Bus Bénin. Votre billet est émis par la compagnie.', style: TextStyle(color: Colors.white, fontSize: 13.5))),
            ]),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(expired ? 'Le délai est dépassé : choisissez de nouveau votre place.' : 'Place ${widget.hold.seat} gardée pour vous encore $mm:$ss',
                style: TextStyle(fontWeight: FontWeight.w600, color: expired ? Theme.of(context).colorScheme.error : c.tint)),
          ),
          const SizedBox(height: 12),
          WamiCard(
            child: Column(children: [
              InfoRow(icon: WamiIcons.bus, text: '${t.company} · ${t.from} → ${t.to}'),
              InfoRow(icon: WamiIcons.cal, text: '${Fmt.day(t.depart)} · départ ${Fmt.hour(t.depart)}'),
              InfoRow(icon: WamiIcons.pin, text: t.station),
              InfoRow(icon: WamiIcons.ticket, text: 'Place ${widget.hold.seat}', trailing: Text(Fmt.fcfa(t.price), style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
            ]),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Voyageur'),
          WamiField(controller: _name, prefix: WamiIcon(WamiIcons.user, size: 20, color: c.ink), hint: 'Nom sur la pièce d’identité', semanticLabel: 'Nom du voyageur', textCapitalization: TextCapitalization.words),
          const SizedBox(height: 6),
          Text('Présentez une pièce à ce nom à l’embarquement.', style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(
        label: 'Payer ${Fmt.fcfa(t.price)}',
        onPressed: expired
            ? null
            : () => context.push('/paiement', extra: PaymentRequest(
                  title: '${t.from} → ${t.to} · ${t.company}',
                  purpose: 'bus',
                  lines: [PaymentLine('Billet · place ${widget.hold.seat}', t.price)],
                  successRoute: '/bus/billet/${widget.hold.id}',
                  successMessage: 'Votre billet est prêt',
                )),
      ),
    );
  }
}
