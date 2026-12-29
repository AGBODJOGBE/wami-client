import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/wami_icon.dart';
import '../domain/mobility.dart';

/// 4.3 Recherche du chauffeur : ondes autour de vous, puis la course démarre.
class MatchingPage extends StatefulWidget {
  const MatchingPage({super.key, required this.draft});
  final RideDraft draft;

  @override
  State<MatchingPage> createState() => _MatchingPageState();
}

class _MatchingPageState extends State<MatchingPage> with SingleTickerProviderStateMixin {
  late final AnimationController _waves = AnimationController(vsync: this, duration: const Duration(seconds: 2));
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    GetIt.I<MobilityRepository>().request(widget.draft).then((r) {
      if (!mounted || _cancelled) return;
      r.fold(
        (f) => showWamiToast(context, f.message),
        (ride) {
          WamiHaptics.confirm(context);
          context.pushReplacement('/course', extra: ride);
        },
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.reduceMotion && !_waves.isAnimating) _waves.repeat();
  }

  @override
  void dispose() {
    _waves.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final ok = await showWamiAlert<bool>(context, title: 'Annuler la recherche ?', actions: const [
      WamiDialogAction(label: 'Continuer', value: false, isDefault: true),
      WamiDialogAction(label: 'Annuler', value: true, isDestructive: true),
    ]);
    if (ok == true && mounted) {
      _cancelled = true;
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Spacer(),
                SizedBox(
                  width: 240,
                  height: 240,
                  child: AnimatedBuilder(
                    animation: _waves,
                    builder: (context, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Builder(builder: (_) {
                            final t = (_waves.value + i / 3) % 1;
                            return Container(
                              width: 80 + 160 * t,
                              height: 80 + 160 * t,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: WamiColors.accent.withValues(alpha: 0.25 * (1 - t))),
                            );
                          }),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: WamiColors.accent),
                          child: const Center(child: WamiIcon(WamiIcons.moto, size: 40, color: WamiColors.nuit)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  liveRegion: true,
                  child: Text('On cherche ta ${widget.draft.option.vehicle.label.toLowerCase()}…', textAlign: TextAlign.center, style: WamiText.title2.copyWith(color: c.ink)),
                ),
                const SizedBox(height: 6),
                Text(
                  '3 ${widget.draft.option.vehicle == Vehicle.moto ? 'motos' : 'véhicules'} à moins de 2 min. Ça prend en général moins d’une minute.',
                  textAlign: TextAlign.center,
                  style: WamiText.callout.copyWith(color: c.muted),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.line, width: 0.5)),
                  child: Column(children: [
                    RouteLine(
                      icon: widget.draft.option.vehicle == Vehicle.moto ? WamiIcons.moto : WamiIcons.car,
                      from: 'Vèdoko',
                      meta: '${Fmt.minutes(widget.draft.place.minutes)} · ${Fmt.fcfa(widget.draft.option.price)}',
                      to: widget.draft.place.name,
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      WamiIcon(WamiIcons.shield, size: 15, color: c.muted),
                      const SizedBox(width: 6),
                      Expanded(child: Text('Espèces · prix ferme, sans surprise', style: TextStyle(fontSize: 12.5, color: c.muted))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 14),
                WamiButton.secondary(label: 'Annuler la demande', onPressed: _cancel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
