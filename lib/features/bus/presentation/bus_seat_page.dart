import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/bus.dart';

/// 5.2 Choix de la place : plan du bus 2 + 2, place libre / prise / choisie.
class BusSeatPage extends StatefulWidget {
  const BusSeatPage({super.key, required this.tripId});
  final String tripId;

  @override
  State<BusSeatPage> createState() => _BusSeatPageState();
}

class _BusSeatPageState extends State<BusSeatPage> {
  final _repo = GetIt.I<BusRepository>();
  List<BusSeat>? _seats;
  int? _chosen;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _repo.seats(widget.tripId).then((r) {
      if (mounted) setState(() => _seats = r.valueOrNull ?? const []);
    });
  }

  Future<void> _continue() async {
    setState(() => _holding = true);
    final r = await _repo.hold(widget.tripId, _chosen!);
    if (!mounted) return;
    setState(() => _holding = false);
    r.fold((f) => showWamiToast(context, f.message), (h) => context.push('/bus/paiement', extra: h));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final seats = _seats;
    return WamiPage(
      title: 'Votre place',
      body: seats == null
          ? const Loading()
          : ListView(
              children: [
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Legend(color: c.bg2, label: 'Libre'),
                  _Legend(color: c.line, label: 'Prise'),
                  const _Legend(color: WamiColors.orange, label: 'Votre place'),
                ]),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    width: 260,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), border: Border.all(color: c.line, width: 2)),
                    child: Column(children: [
                      Align(alignment: Alignment.centerRight, child: Text('Avant', style: TextStyle(fontSize: 12, color: c.muted))),
                      const SizedBox(height: 8),
                      for (var row = 0; row < 10; row++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            for (var col = 0; col < 4; col++) ...[
                              if (col == 2) const SizedBox(width: 28),
                              Expanded(child: _seat(seats[row * 4 + col])),
                              if (col != 1 && col != 3) const SizedBox(width: 6),
                            ],
                          ]),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 90),
              ],
            ),
      bottom: WamiButton(label: _chosen == null ? 'Choisissez une place' : 'Place $_chosen · Continuer', loading: _holding, onPressed: _chosen == null ? null : _continue),
    );
  }

  Widget _seat(BusSeat s) {
    final c = context.wami;
    final mine = s.number == _chosen;
    return Semantics(
      button: s.free,
      selected: mine,
      label: 'Place ${s.number}, ${s.free ? (mine ? 'choisie' : 'libre') : 'prise'}',
      child: GestureDetector(
        onTap: !s.free
            ? null
            : () {
                WamiHaptics.tap(context);
                setState(() => _chosen = s.number);
              },
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(color: mine ? WamiColors.orange : (s.free ? c.bg2 : c.line), borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: ExcludeSemantics(child: Text('${s.number}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: mine ? Colors.white : (s.free ? c.ink : c.muted)))),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12.5, color: context.wami.ink)),
      ]),
    );
  }
}
