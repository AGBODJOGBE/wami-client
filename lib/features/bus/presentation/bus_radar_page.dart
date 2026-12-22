import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/bus.dart';

/// 5.5 Radar : le bus en direct, prochain arrêt, retard éventuel.
class BusRadarPage extends StatefulWidget {
  const BusRadarPage({super.key, required this.tripId});
  final String tripId;

  @override
  State<BusRadarPage> createState() => _BusRadarPageState();
}

class _BusRadarPageState extends State<BusRadarPage> {
  final _repo = GetIt.I<BusRepository>();
  BusLive? _live;
  Timer? _timer;

  static const route = [Offset(.3, .9), Offset(.34, .7), Offset(.45, .52), Offset(.5, .34), Offset(.62, .1)];

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final r = await _repo.live(widget.tripId);
    if (mounted) setState(() => _live = r.valueOrNull);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final l = _live;
    return WamiPage(
      title: 'Bus en direct',
      padBody: false,
      body: Column(
        children: [
          Expanded(
            child: CityMap(route: route, progress: l?.progress ?? 0, children: [
              MapMarker(at: route.last, size: const Size(30, 30), child: const WamiIcon(WamiIcons.flag, size: 28, color: WamiColors.orange)),
              if (l != null)
                MapMarker(
                  at: pointAlong(route, l.progress),
                  size: const Size(46, 46),
                  child: Container(
                    decoration: BoxDecoration(color: WamiColors.nuit, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    child: const Center(child: WamiIcon(WamiIcons.bus, size: 22, color: Colors.white)),
                  ),
                ),
            ]),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: l == null
                  ? const Loading()
                  : WamiCard(
                      child: Column(children: [
                        InfoRow(icon: WamiIcons.route, text: 'Prochain arrêt : ${l.nextStop}'),
                        InfoRow(icon: WamiIcons.clock, text: l.delayMinutes > 0 ? 'Retard estimé : ${l.delayMinutes} min' : 'À l’heure'),
                        LinearProgressIndicator(value: l.progress, minHeight: 6, borderRadius: BorderRadius.circular(3), backgroundColor: c.glassFill),
                      ]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
