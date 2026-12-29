import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/check_row.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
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
  int _tip = 0;
  String _method = 'Espèces';

  int get _count => _present.isEmpty ? 1 : _present.length;
  int get _share => ((widget.ride.option.price / _count) / 50).ceil() * 50;
  int get _toPay => (_payAll || !widget.ride.isGroup ? widget.ride.option.price : _share) + _tip;

  Future<void> _pay() async {
    await GetIt.I<MobilityRepository>().rate(widget.ride.id, _stars, null);
    if (!mounted) return;
    if (_method == 'Espèces') {
      WamiHaptics.success(context);
      showWamiToast(context, 'Merci ! Note envoyée à ${widget.ride.driver.person.name.split(' ').first}');
      context.go('/fil');
      return;
    }
    await context.push('/paiement', extra: PaymentRequest(
      title: 'Course vers ${widget.ride.place.name}',
      purpose: 'ride',
      lines: [
        if (widget.ride.isGroup && !_payAll) PaymentLine('Ta part (${widget.ride.option.price} F ÷ $_count)', _toPay - _tip) else PaymentLine('Course ${widget.ride.option.vehicle.label}', _toPay - _tip),
        if (_tip > 0) PaymentLine('Pourboire', _tip),
      ],
      successRoute: '/partager?lieu=${widget.ride.place.id}',
      successMessage: 'Merci ! Partage ta sortie',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final r = widget.ride;
    final driver = r.driver.person.name.split(' ').first;
    return WamiPage(
      title: 'Arrivée',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: Tag('Arrivé', icon: WamiIcons.check, color: Color(0xFF1B6E45))),
          const SizedBox(height: 8),
          Text('Bienvenue à ${r.place.name}', style: WamiText.brandTitle.copyWith(color: c.ink)),
          const SizedBox(height: 14),
          WamiCard(
            child: Column(children: [
              Row(children: [
                Expanded(child: Text('Course · ${r.option.vehicle.label} · ${Fmt.minutes(r.place.minutes)}', style: TextStyle(color: c.muted))),
                Text(Fmt.fcfa(r.option.price), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
              ]),
              Divider(height: 20, color: c.line),
              InkWell(
                onTap: () async {
                  final m = await showWamiActionSheet<String>(context, title: 'Paiement', actions: const [
                    WamiDialogAction(label: 'Espèces', value: 'Espèces'),
                    WamiDialogAction(label: 'Mobile Money', value: 'Mobile Money'),
                    WamiDialogAction(label: 'Solde WAMI', value: 'Solde WAMI'),
                  ]);
                  if (m != null) setState(() => _method = m);
                },
                child: Row(children: [
                  Text('Paiement', style: TextStyle(color: c.muted)),
                  const Spacer(),
                  Text(_method == 'Espèces' ? 'Espèces, à $driver' : _method, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  const SizedBox(width: 4),
                  WamiIcon(WamiIcons.chev, size: 14, color: c.muted),
                ]),
              ),
            ]),
          ),
          if (r.isGroup) ...[
            const SizedBox(height: 20),
            const SectionTitle('Qui était là ?'),
            for (final p in r.participants)
              WamiCheckRow(
                value: _present.contains(p.id),
                onChanged: (v) => setState(() => v ? _present.add(p.id) : _present.remove(p.id)),
                child: Row(children: [Avatar(p, size: 28), const SizedBox(width: 8), Text(p.id == 'me' ? 'Toi' : p.name)]),
              ),
            const SizedBox(height: 8),
            Text('Prix divisé par $_count : ${Fmt.fcfa(_share)} chacun.', style: TextStyle(color: c.muted)),
            const SizedBox(height: 12),
            WamiSegmented<bool>(values: const [false, true], labels: const ['Je paie ma part', 'Je paie pour tous'], selected: _payAll, onChanged: (v) => setState(() => _payAll = v)),
          ],
          const SizedBox(height: 20),
          Text('Note $driver', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
          Row(
            children: [
              Avatar(r.driver.person, size: 40),
              const SizedBox(width: 6),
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
          const SizedBox(height: 10),
          Text('Un pourboire ?', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final t in const [0, 100, 200, 500])
              ChoiceChip(
                label: Text(t == 0 ? 'Sans' : Fmt.fcfa(t)),
                selected: _tip == t,
                showCheckmark: false,
                onSelected: (_) => setState(() => _tip = t),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _tip == t ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 18),
          WamiCard(
            onTap: () => context.push('/partager?lieu=${r.place.id}'),
            child: Row(children: [
              const WamiIcon(WamiIcons.camera, color: WamiColors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Partage ta sortie plus tard', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  Text('Elle portera « Visite confirmée » · +10 points', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            ]),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: _method == 'Espèces' ? 'Terminer · ${Fmt.fcfa(_toPay)} en espèces' : 'Payer · ${Fmt.fcfa(_toPay)}', onPressed: _pay),
    );
  }
}
