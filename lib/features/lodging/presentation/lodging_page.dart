import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/lodging.dart';

/// 9.1 Hébergement : hôtels (à la nuit) et appartements (au mois), en liste
/// ou sur la carte (9.2).
class LodgingPage extends StatefulWidget {
  const LodgingPage({super.key});

  @override
  State<LodgingPage> createState() => _LodgingPageState();
}

class _LodgingPageState extends State<LodgingPage> {
  final _repo = GetIt.I<LodgingRepository>();
  StayKind _kind = StayKind.hotel;
  List<Stay>? _stays;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _stays = null);
    final r = await _repo.search(city: 'Cotonou', kind: _kind);
    if (mounted) setState(() => _stays = r.valueOrNull ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final stays = _stays;
    return WamiPage(
      title: 'Hébergement',
      actions: [
        WamiBarAction(
          icon: WamiIcons.map,
          label: 'Voir sur la carte',
          onTap: () => context.push('/hebergement/carte?type=${_kind == StayKind.hotel ? 'hotel' : 'appartement'}'),
        ),
      ],
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiSegmented<StayKind>(values: StayKind.values, labels: const ['Hôtel', 'Appartement'], selected: _kind, onChanged: (k) {
            setState(() => _kind = k);
            _load();
          }),
          const SizedBox(height: 12),
          if (stays == null) const Loading(),
          if (stays != null && stays.isEmpty) const EmptyState(text: 'Aucun logement pour l’instant à Cotonou.'),
          for (final s in stays ?? const <Stay>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: WamiCard(
                padding: EdgeInsets.zero,
                onTap: () => context.push('/hebergement/${s.id}'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(height: 160, child: SceneImage(s.scenes.first)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                          Text('${s.area}, ${s.city} · ★ ${s.rating}', style: TextStyle(fontSize: 13, color: c.muted)),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(Fmt.fcfa(s.pricePerNight), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: c.ink)),
                        Text(s.kind == StayKind.hotel ? 'la nuit' : 'par mois', style: TextStyle(fontSize: 12, color: c.muted)),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
