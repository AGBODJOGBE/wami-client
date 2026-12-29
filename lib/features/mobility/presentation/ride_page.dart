import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/glass.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../domain/mobility.dart';

/// 4.4 Course en direct : chauffeur qui arrive, puis trajet vers le lieu.
/// Démo : 24 s au total (la position réelle viendra du canal temps réel `ride:{id}`).
class RidePage extends StatefulWidget {
  const RidePage({super.key, required this.ride});
  final Ride ride;

  @override
  State<RidePage> createState() => _RidePageState();
}

class _RidePageState extends State<RidePage> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 24))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _arrive();
    })
    ..forward();

  static const pickup = [Offset(.7, .3), Offset(.62, .42), Offset(.5, .5), Offset(.46, .55)];
  static const trip = [Offset(.46, .55), Offset(.4, .62), Offset(.3, .66), Offset(.22, .72)];

  bool get _onBoard => _t.value >= .35;

  void _arrive() {
    if (!mounted) return;
    WamiHaptics.success(context);
    context.pushReplacement('/arrivee', extra: widget.ride);
  }

  Future<void> _sos() async {
    final ok = await showWamiAlert<bool>(context, title: 'Besoin d’aide ?', message: 'WAMI prévient le support et partage ta position avec tes contacts de confiance.', actions: const [
      WamiDialogAction(label: 'Annuler', value: false),
      WamiDialogAction(label: 'Alerter', value: true, isDestructive: true),
    ]);
    if (ok == true && mounted) showWamiToast(context, 'Alerte envoyée au support WAMI');
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final r = widget.ride;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final v = _t.value;
          final onBoard = _onBoard;
          final pos = onBoard ? pointAlong(trip, (v - .35) / .65) : pointAlong(pickup, v / .35);
          final minutes = onBoard ? (r.place.minutes * (1 - (v - .35) / .65)).ceil() : (r.option.pickupMinutes * (1 - v / .35)).ceil();
          return Stack(
            children: [
              Positioned.fill(
                child: CityMap(
                  route: onBoard ? trip : pickup,
                  progress: onBoard ? (v - .35) / .65 : v / .35,
                  children: [
                    if (!onBoard) const MapMarker(at: Offset(.46, .55), child: MeDot()),
                    MapMarker(at: trip.last, size: const Size(30, 30), child: const WamiIcon(WamiIcons.flag, size: 28, color: WamiColors.orange)),
                    MapMarker(
                      at: pos,
                      size: const Size(46, 46),
                      child: Container(
                        decoration: BoxDecoration(color: WamiColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                        child: const Center(child: WamiIcon(WamiIcons.moto, size: 24, color: WamiColors.nuit)),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: top + 10,
                child: WamiGlass(
                  borderRadius: BorderRadius.circular(22),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            onBoard ? 'En route vers ${r.place.name} · $minutes min' : '${r.driver.person.name.split(' ').first} arrive dans $minutes min',
                            style: WamiText.headline.copyWith(color: c.ink),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _sos,
                        style: TextButton.styleFrom(foregroundColor: const Color(0xFFE0482A)),
                        child: const Text('SOS', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: WamiCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Avatar(r.driver.person, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${r.driver.person.name} · ★ ${r.driver.rating}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                          Text(r.driver.model, style: TextStyle(fontSize: 13, color: c.muted)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(10)),
                      child: Text(r.driver.plate, style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5, color: c.ink)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    Row(children: [
                      _Detail('Course', r.id.length > 10 ? 'W-${r.id.substring(r.id.length - 5)}' : r.id),
                      _Detail('Départ', 'Vèdoko'),
                      _Detail('Arrivée', r.place.name),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      _Detail('Véhicule', r.option.vehicle.label),
                      _Detail('Prix', Fmt.fcfa(r.option.price)),
                      const _Detail('Paiement', 'Espèces'),
                    ]),
                  ]),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _Action(icon: WamiIcons.phone, label: 'Appeler', onTap: () => callNumber(context, '+229 01 97 00 00 00'))),
                    Expanded(child: _Action(icon: WamiIcons.msg, label: 'Message', onTap: () => context.push('/messages/romuald'))),
                    Expanded(child: _Action(icon: WamiIcons.share, label: 'Partager', onTap: () => showWamiToast(context, 'Trajet partagé avec tes contacts de confiance'))),
                    Expanded(child: _Action(icon: WamiIcons.alert, label: 'Urgence', onTap: () => context.push('/aide'))),
                    Expanded(
                      child: _Action(
                        icon: WamiIcons.x,
                        label: 'Annuler',
                        onTap: () async {
                          final ok = await showWamiAlert<bool>(context, title: 'Annuler la course ?', message: _onBoard ? null : 'Gratuit pendant 2 minutes, puis 300 F de frais.', actions: const [
                            WamiDialogAction(label: 'Garder', value: false, isDefault: true),
                            WamiDialogAction(label: 'Annuler la course', value: true, isDestructive: true),
                          ]);
                          if (ok == true && context.mounted) context.go('/fil');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          WamiIcon(icon, size: 22, color: c.ink),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: c.ink)),
        ]),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: c.muted)),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: c.ink)),
      ]),
    );
  }
}
