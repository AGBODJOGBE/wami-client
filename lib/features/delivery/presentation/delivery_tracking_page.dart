import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/delivery.dart';

/// 5.8 Suivi de livraison : étapes, livreur sur la carte, code de remise.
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

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Suivi',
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
                    child: const Center(child: WamiIcon(WamiIcons.box, size: 20, color: WamiColors.nuit)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Semantics(liveRegion: true, child: Text(step.label, style: WamiText.title2.copyWith(color: c.ink))),
                  const SizedBox(height: 12),
                  for (final s in DeliveryStep.values)
                    Row(children: [
                      Icon(s.index <= step.index ? Icons.check_circle : Icons.radio_button_unchecked, color: s.index <= step.index ? WamiColors.orange : c.muted, size: 22),
                      const SizedBox(width: 10),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(s.label, style: TextStyle(color: s.index <= step.index ? c.ink : c.muted, fontWeight: s == step ? FontWeight.w700 : FontWeight.w400))),
                    ]),
                  const SizedBox(height: 12),
                  WamiCard(
                    child: Row(children: [
                      Expanded(child: Text('Code de remise\nÀ donner au livreur, pas avant.', style: TextStyle(color: c.ink))),
                      Text('4821', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 4, color: c.ink)),
                    ]),
                  ),
                  if (step == DeliveryStep.delivered) ...[
                    const SizedBox(height: 12),
                    FilledButton(onPressed: () => context.go('/decouvrir'), child: const Text('Terminé')),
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
