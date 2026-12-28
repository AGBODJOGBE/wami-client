import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// 5.3 Point de rendez-vous : où se retrouver, qui est déjà là, le chauffeur
/// qui arrive. « Je suis au point de rendez-vous » mène au partage des frais.
class MeetingPointPage extends StatefulWidget {
  const MeetingPointPage({super.key, required this.groupId});
  final String groupId;

  @override
  State<MeetingPointPage> createState() => _MeetingPointPageState();
}

class _MeetingPointPageState extends State<MeetingPointPage> {
  GroupInvite? _g;
  bool _here = false;

  @override
  void initState() {
    super.initState();
    GetIt.I<MobilityRepository>().invite(widget.groupId).then((r) {
      if (mounted) setState(() => _g = r.valueOrNull);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final g = _g;
    if (g == null) return const WamiPage(title: 'Point de rendez-vous', body: Loading());
    // Démo : l'organisateur est sur place, les autres arrivent.
    final people = <(Person, String, String?)>[
      (g.organizer, 'Sur place', null),
      for (final p in g.going.where((p) => p.id != g.organizer.id)) (p, 'Arrive dans 4 min', '4 min'),
      (Demo.me, _here ? 'Sur place' : 'À 2 min à pied', _here ? null : '2 min'),
    ];
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(children: [
        Positioned.fill(
          bottom: 330,
          child: CityMap(children: [
            MapMarker(at: const Offset(.5, .5), size: const Size(44, 44), child: const WamiIcon(WamiIcons.flag, size: 40, color: WamiColors.orange)),
            MapMarker(at: const Offset(.56, .56), size: const Size(30, 30), child: Avatar(g.organizer, size: 30)),
            MapMarker(at: const Offset(.3, .72), size: const Size(30, 30), child: Avatar(g.going.last, size: 30)),
            MapMarker(at: Offset(_here ? .46 : .64, _here ? .54 : .3), size: const Size(30, 30), child: Avatar(Demo.me, size: 30)),
            const MapMarker(at: Offset(.18, .28), size: Size(40, 40), child: WamiIcon(WamiIcons.car, size: 32, color: WamiColors.nuit)),
          ]),
        ),
        const Positioned(top: 0, left: 0, child: SafeArea(child: Padding(padding: EdgeInsets.all(12), child: WamiBackButton()))),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
            decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: const [BoxShadow(color: Color(0x2214213D), blurRadius: 24)]),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Rendez-vous · ${Fmt.hour(g.when)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.muted)),
                    Text(g.meetingPoint, maxLines: 2, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
                  ]),
                ),
                IconButton.filledTonal(tooltip: 'Message au groupe', onPressed: () => context.push('/messages/${g.organizer.id}'), icon: WamiIcon(WamiIcons.msg, color: c.ink)),
              ]),
              const SizedBox(height: 12),
              WamiCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(children: [
                  const WamiIcon(WamiIcons.car, size: 30, color: WamiColors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Le chauffeur arrive dans 3 min', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                      Text('${g.vehicle.label} · ${g.vehicle.seats} places', style: TextStyle(fontSize: 12.5, color: c.muted)),
                    ]),
                  ),
                  IconButton(tooltip: 'Appeler le chauffeur', onPressed: () => callNumber(context, '+229 01 97 00 00 00'), icon: WamiIcon(WamiIcons.phone, color: c.ink)),
                ]),
              ),
              const SizedBox(height: 6),
              for (final (p, status, eta) in people)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Avatar(p, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.id == 'me' ? 'Toi' : p.name.split(' ').first, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                        Text(status, style: TextStyle(fontSize: 12.5, color: c.muted)),
                      ]),
                    ),
                    if (eta == null)
                      const Tag('Là', icon: WamiIcons.check, color: Color(0xFF1B6E45))
                    else
                      Text(eta, style: TextStyle(fontWeight: FontWeight.w700, color: c.muted)),
                  ]),
                ),
              const SizedBox(height: 10),
              _here
                  ? WamiButton(label: 'On est arrivés · partager la course', onPressed: () => context.push('/partage-frais/${g.id}'))
                  : WamiButton(label: 'Je suis au point de rendez-vous', onPressed: () => setState(() => _here = true)),
            ]),
          ),
        ),
      ]),
    );
  }
}
