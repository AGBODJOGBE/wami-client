import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/check_row.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/mobility.dart';

/// 4.5 Arrivée : prix final, divisé entre les participants réellement
/// présents ; chacun paie sa part, ou une personne paie pour tous.
class ArrivalPage extends StatefulWidget {
  const ArrivalPage({super.key, required this.ride});
  final Ride ride;

  @override
  State<ArrivalPage> createState() => _ArrivalPageState();
}

class _ArrivalPageState extends State<ArrivalPage> {
  late final Set<String> _present = {for (final p in widget.ride.participants) p.id};
  bool _payAll = false;
  int _stars = 5;

  int get _count => _present.isEmpty ? 1 : _present.length;
  int get _share => ((widget.ride.option.price / _count) / 50).ceil() * 50;
  int get _toPay => _payAll || !widget.ride.isGroup ? widget.ride.option.price : _share;

  Future<void> _pay() async {
    await GetIt.I<MobilityRepository>().rate(widget.ride.id, _stars, null);
    if (!mounted) return;
    await context.push('/paiement', extra: PaymentRequest(
      title: 'Course vers ${widget.ride.place.name}',
      purpose: 'ride',
      lines: [
        if (widget.ride.isGroup && !_payAll) PaymentLine('Votre part (${widget.ride.option.price} F ÷ $_count)', _toPay) else PaymentLine('Course ${widget.ride.option.vehicle.label}', _toPay),
      ],
      successRoute: '/partager?lieu=${widget.ride.place.id}',
      successMessage: 'Merci ! Partagez votre sortie',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final r = widget.ride;
    return WamiPage(
      title: 'Vous êtes arrivé',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 12),
          Center(child: Text(r.place.name, style: WamiText.brandTitle.copyWith(color: c.ink))),
          const SizedBox(height: 4),
          Center(child: Text('${r.option.vehicle.label} avec ${r.driver.person.name}', style: TextStyle(color: c.muted))),
          const SizedBox(height: 20),
          Center(child: Text(Fmt.fcfa(r.option.price), style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: c.ink))),
          if (r.isGroup) ...[
            const SizedBox(height: 20),
            const SectionTitle('Qui était là ?'),
            for (final p in r.participants)
              WamiCheckRow(
                value: _present.contains(p.id),
                onChanged: (v) => setState(() => v ? _present.add(p.id) : _present.remove(p.id)),
                child: Row(children: [Avatar(p, size: 28), const SizedBox(width: 8), Text(p.id == 'me' ? 'Vous' : p.name)]),
              ),
            const SizedBox(height: 8),
            Text('Prix divisé par $_count : ${Fmt.fcfa(_share)} chacun.', style: TextStyle(color: c.muted)),
            const SizedBox(height: 12),
            WamiSegmented<bool>(values: const [false, true], labels: const ['Je paie ma part', 'Je paie pour tous'], selected: _payAll, onChanged: (v) => setState(() => _payAll = v)),
          ],
          const SizedBox(height: 24),
          const SectionTitle('Votre chauffeur'),
          Row(
            children: [
              Avatar(r.driver.person, size: 44),
              const SizedBox(width: 12),
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i étoile${i > 1 ? 's' : ''}',
                  onPressed: () {
                    WamiHaptics.tap(context);
                    setState(() => _stars = i);
                  },
                  icon: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 32, color: WamiColors.accent),
                ),
            ],
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Payer · ${Fmt.fcfa(_toPay)}', onPressed: _pay),
    );
  }
}
