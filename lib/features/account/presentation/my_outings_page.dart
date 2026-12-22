import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/data/fake_catalog.dart';

class _Item {
  const _Item(this.title, this.sub, this.scene, this.route, {this.badge});
  final String title;
  final String sub;
  final Scene scene;
  final String route;
  final String? badge;
}

/// 7.1 Mes sorties : à venir (pass, sorties de groupe, courses programmées,
/// billets de bus, réservations) et passées.
class MyOutingsPage extends StatefulWidget {
  const MyOutingsPage({super.key});

  @override
  State<MyOutingsPage> createState() => _MyOutingsPageState();
}

class _MyOutingsPageState extends State<MyOutingsPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final e = Demo.events.first;
    final upcoming = [
      _Item(e.name, '${Fmt.range(e.start, e.end)} · 2 pass', e.scene, '/billet/${e.id}', badge: 'Pass'),
      const _Item('Ganvié avec Kevin', 'Samedi 8 h 30 · Vèdoko', Scene.lagoon, '/invitation/g1', badge: 'Groupe'),
      const _Item('Cotonou → Parakou', 'Demain 6 h 00 · Compagnie A · place 12', Scene.market, '/bus', badge: 'Bus'),
    ];
    const past = [
      _Item('Plage de Fidjrossè', '20 déc. · Moto · 800 F · noté 5 ★', Scene.beach, '/lieu/fidjrosse'),
      _Item('Saveurs du Littoral', '14 déc. · Voiture · 1 900 F', Scene.maquis, '/lieu/saveurs'),
    ];
    final list = _past ? past : upcoming;
    return Scaffold(
      backgroundColor: c.bg,
      body: WamiLargeTitlePage(
        title: 'Mes sorties',
        actions: [WamiBarAction(icon: WamiIcons.wallet, label: 'Portefeuille', onTap: () => context.push('/portefeuille'))],
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(children: [
              WamiSegmented<bool>(values: const [false, true], labels: const ['À venir', 'Passées'], selected: _past, onChanged: (v) => setState(() => _past = v)),
              const SizedBox(height: 12),
              for (final it in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WamiCard(
                    onTap: () => context.push(it.route),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 64, height: 64, child: SceneImage(it.scene))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (it.badge != null) Tag(it.badge!, color: WamiColors.orange),
                          const SizedBox(height: 4),
                          Text(it.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                          Text(it.sub, style: TextStyle(fontSize: 13, color: c.muted)),
                        ]),
                      ),
                      WamiIcon(WamiIcons.chev, color: c.muted),
                    ]),
                  ),
                ),
              if (!_past) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/sortie'),
                  icon: const WamiIcon(WamiIcons.plus, size: 18),
                  label: const Text('Programmer une sortie'),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 48)),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}
