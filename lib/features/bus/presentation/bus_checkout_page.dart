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

/// 6.4 Paiement Bus Bénin : place bloquée 10 min, voyageur, récapitulatif.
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
      title: 'Paiement',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text('${t.from} → ${t.to}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: c.ink))),
                Text(Fmt.fcfa(t.price), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
              ]),
              const SizedBox(height: 4),
              Text(
                '${Fmt.day(t.depart)} · ${Fmt.hour(t.depart)} → ${Fmt.hour(t.arrive)} · ${t.company} · Place ${widget.hold.seat}',
                style: TextStyle(fontSize: 13, color: c.muted),
              ),
              Text(t.station, style: TextStyle(fontSize: 13, color: c.muted)),
            ]),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: (expired ? Theme.of(context).colorScheme.error : WamiColors.accent).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                WamiIcon(WamiIcons.clock, size: 18, color: expired ? Theme.of(context).colorScheme.error : WamiColors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    expired ? 'Le délai est dépassé : choisis de nouveau ta place.' : 'Ta place reste bloquée encore $mm:$ss',
                    style: TextStyle(fontWeight: FontWeight.w700, color: c.ink),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Voyageur'),
          WamiField(controller: _name, prefix: WamiIcon(WamiIcons.user, size: 20, color: c.ink), hint: 'Nom sur la pièce d’identité', semanticLabel: 'Nom du voyageur', textCapitalization: TextCapitalization.words),
          const SizedBox(height: 6),
          Text('Présente une pièce à ce nom à l’embarquement. Le paiement (MTN MoMo, Moov Money ou solde WAMI) est sécurisé par Bus Bénin.', style: TextStyle(fontSize: 13, color: c.muted)),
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
                  successMessage: 'Ton billet est prêt',
                )),
      ),
    );
  }
}
