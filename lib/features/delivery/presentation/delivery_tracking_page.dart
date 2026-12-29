import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../domain/delivery.dart';

/// 7.4 Suivi de commande et 8.2 Suivi du colis : livreur sur la carte,
/// heure d'arrivée, étapes (repas) ou détails (colis), code de remise.
/// Démo : une étape toutes les 5 secondes.
class DeliveryTrackingPage extends StatefulWidget {
  const DeliveryTrackingPage({super.key, required this.orderId});
  final String orderId;

  @override
  State<DeliveryTrackingPage> createState() => _DeliveryTrackingPageState();
}

class _DeliveryTrackingPageState extends State<DeliveryTrackingPage> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 25))..forward();
  static const route = [Offset(.42, .5), Offset(.44, .56), Offset(.46, .6), Offset(.5, .66), Offset(.58, .7)];

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  final DateTime _start = DateTime.now().subtract(const Duration(minutes: 2));

  /// Les colis ont une référence en K- ; les commandes de repas en C-.
  bool get parcel => widget.orderId.startsWith('K-') || widget.orderId.startsWith('col-');

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final eta = _start.add(const Duration(minutes: 40));
    return WamiPage(
      title: parcel ? 'Suivi du colis' : 'Suivi de commande',
      close: true,
      padBody: false,
      body: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final raw = (_t.value * DeliveryStep.values.length).floor();
          final step = DeliveryStep.values[raw >= DeliveryStep.values.length ? DeliveryStep.values.length - 1 : raw];
          final moving = step.index >= DeliveryStep.pickedUp.index;
          final p = moving ? ((_t.value - .4) / .6).clamp(0.0, 1.0) : 0.0;
          return Column(children: [
            SizedBox(
              height: 260,
              child: CityMap(route: route, progress: p, children: [
                MapMarker(at: route.last, size: const Size(30, 30), child: const WamiIcon(WamiIcons.home, size: 28, color: WamiColors.orange)),
                MapMarker(
                  at: pointAlong(route, p),
                  size: const Size(44, 44),
                  child: Container(
                    decoration: BoxDecoration(color: WamiColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    child: Center(child: WamiIcon(parcel ? WamiIcons.box : WamiIcons.food, size: 20, color: WamiColors.nuit)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(parcel ? 'Colis ${widget.orderId} · Moyen' : 'Commande ${widget.orderId} · Chez Maman Afi', style: TextStyle(fontSize: 13, color: c.muted)),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      step == DeliveryStep.delivered ? 'Livré' : (parcel ? '${step.label} · ${((1 - _t.value) * 20).ceil()} min' : 'Arrive vers ${Fmt.hour(eta)}'),
                      style: WamiText.title2.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(height: 12),
                  WamiCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(children: [
                      const Avatar(Demo.rodrigue, size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(Demo.rodrigue.name, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                          Text('Moto · RB 4521', style: TextStyle(fontSize: 12.5, color: c.muted)),
                        ]),
                      ),
                      IconButton(tooltip: 'Appeler le livreur', onPressed: () => callNumber(context, '+229 01 97 00 00 00'), icon: WamiIcon(WamiIcons.phone, color: c.ink)),
                      IconButton(tooltip: 'Écrire au livreur', onPressed: () => context.push('/messages/rodrigue'), icon: WamiIcon(WamiIcons.msg, color: c.ink)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  if (parcel)
                    WamiCard(
                      child: Column(children: [
                        Row(children: [
                          _Cell('De', 'Akpakpa'),
                          _Cell('À', 'Cadjèhoun'),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          _Cell('Prix', '1 000 F'),
                          _Cell('Livreur', 'Rodrigue · RB 4521'),
                        ]),
                      ]),
                    )
                  else
                    for (final s in DeliveryStep.values)
                      Row(children: [
                        Icon(s.index <= step.index ? Icons.check_circle : Icons.radio_button_unchecked, color: s.index <= step.index ? WamiColors.orange : c.muted, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(s.label, style: TextStyle(color: s.index <= step.index ? c.ink : c.muted, fontWeight: s == step ? FontWeight.w800 : FontWeight.w500)),
                          ),
                        ),
                        if (s.index <= step.index) Text(Fmt.hour(_start.add(Duration(minutes: s.index * 8))), style: TextStyle(fontSize: 12.5, color: c.muted)),
                      ]),
                  const SizedBox(height: 12),
                  if (parcel)
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      WamiIcon(WamiIcons.shield, size: 16, color: c.muted),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Le destinataire a reçu son code de remise par SMS. Le colis n’est remis qu’avec ce code.', style: TextStyle(fontSize: 13, color: c.muted))),
                    ])
                  else
                    WamiCard(
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Code de remise', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                            Text('À donner au livreur, pas avant.', style: TextStyle(fontSize: 12.5, color: c.muted)),
                          ]),
                        ),
                        Text('4821', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 4, color: c.ink)),
                      ]),
                    ),
                  if (step == DeliveryStep.delivered) ...[
                    const SizedBox(height: 12),
                    FilledButton(onPressed: () => context.go('/activites'), child: const Text('Terminé')),
                  ],
                ],
              ),
            ),
          ]);
        },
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
      ]),
    );
  }
}
