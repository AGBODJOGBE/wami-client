import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../../../shared/domain/payment.dart';
import '../domain/mobility.dart';

/// 5.4 Partage des frais à l'arrivée : prix divisé entre les présents
/// (arrondi aux 50 F), qui a payé, et « Je paie pour tous ».
class SplitFarePage extends StatefulWidget {
  const SplitFarePage({super.key, required this.groupId});
  final String groupId;

  @override
  State<SplitFarePage> createState() => _SplitFarePageState();
}

class _SplitFarePageState extends State<SplitFarePage> {
  GroupInvite? _g;
  bool _payAll = false;

  @override
  void initState() {
    super.initState();
    GetIt.I<MobilityRepository>().invite(widget.groupId).then((r) {
      if (mounted) setState(() => _g = r.valueOrNull);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final g = _g;
    if (g == null) return const WamiPage(title: 'Partage des frais', body: Loading());
    final present = <Person>[...g.going, Demo.me];
    final share = ((g.estimate / present.length) / 50).ceil() * 50;
    // Démo : l'organisateur a déjà payé sa part.
    final paid = {g.organizer.id};
    final remaining = g.estimate - share * paid.length;
    final toPay = _payAll ? remaining : share;
    return WamiPage(
      title: 'Partage des frais',
      body: ListView(
        children: [
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerLeft, child: Tag('Arrivés à ${g.place.name}', icon: WamiIcons.check, color: const Color(0xFF1B6E45))),
          const SizedBox(height: 10),
          Text('On partage la course', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: c.ink)),
          const SizedBox(height: 14),
          WamiCard(
            child: Column(children: [
              _Line('${g.vehicle.label} · ${Fmt.minutes(g.place.minutes)}', Fmt.fcfa(g.estimate)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: Text('Présents à l’arrivée', style: TextStyle(color: c.muted))),
                AvatarStack(present, size: 22),
                const SizedBox(width: 6),
                Text('${present.length}', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              ]),
              Divider(height: 20, color: c.line),
              Row(children: [
                Expanded(child: Text('Part de chacun', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
                Text(Fmt.fcfa(share), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: WamiColors.orange)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          for (final p in present)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Avatar(p, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.id == 'me' ? 'Toi' : p.name.split(' ').first, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                    Text(
                      paid.contains(p.id) ? 'Payé · MTN MoMo' : (p.id == 'me' ? 'À payer' : (_payAll ? 'Tu paies pour lui' : 'Paie en espèces au chauffeur')),
                      style: TextStyle(fontSize: 12.5, color: c.muted),
                    ),
                  ]),
                ),
                paid.contains(p.id)
                    ? Tag(Fmt.fcfa(share), icon: WamiIcons.check, color: const Color(0xFF1B6E45))
                    : Text(Fmt.fcfa(share), style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              ]),
            ),
          const SizedBox(height: 8),
          WamiCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Je paie pour tous', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                  Text('Les autres n’auront rien à payer', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              Switch.adaptive(value: _payAll, activeTrackColor: WamiColors.orange, onChanged: (v) => setState(() => _payAll = v)),
            ]),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(
        label: _payAll ? 'Payer le reste · ${Fmt.fcfa(toPay)}' : 'Payer ma part · ${Fmt.fcfa(toPay)}',
        onPressed: () => context.push('/paiement', extra: PaymentRequest(
          title: 'Sortie à ${g.place.name}',
          purpose: 'ride',
          lines: [PaymentLine(_payAll ? 'Course, parts restantes' : 'Ta part (${Fmt.fcfa(g.estimate)} ÷ ${present.length})', toPay)],
          successRoute: '/partager?lieu=${g.place.id}',
          successMessage: 'Payé. Partage ta sortie !',
        )),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Row(children: [Expanded(child: Text(label, style: TextStyle(color: c.muted))), Text(value, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))]);
  }
}
