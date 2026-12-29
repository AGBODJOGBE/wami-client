import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qr_code.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../discover/presentation/go_to_place.dart';

/// 3.4 Ton billet : un code QR par pass (glisser de l'un à l'autre), valable
/// hors connexion ; programmer la course pour l'ouverture ; envoyer le
/// deuxième pass à un ami.
class EventTicketPage extends StatefulWidget {
  const EventTicketPage({super.key, required this.eventId});
  final String eventId;

  @override
  State<EventTicketPage> createState() => _EventTicketPageState();
}

class _EventTicketPageState extends State<EventTicketPage> {
  final _holders = <String?>[null, null];
  int _page = 0;

  Future<void> _transfer(int i) async {
    final id = await showWamiActionSheet<String>(context, title: 'Envoyer le pass ${i + 1}', actions: [
      for (final p in Demo.people.where((p) => p.id != Demo.me.id)) WamiDialogAction(label: p.name, value: p.id),
    ]);
    if (id == null || !mounted) return;
    WamiHaptics.success(context);
    final name = Demo.people.firstWhere((p) => p.id == id).name;
    setState(() => _holders[i] = name);
    showWamiToast(context, 'Pass envoyé à $name : il l’a dans son app');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final e = Demo.events.where((x) => x.id == widget.eventId).firstOrNull ?? Demo.events.first;
    final place = Demo.placeById(e.placeId);
    final ref = '${e.name.substring(0, 3).toUpperCase()}-2291-48';
    final ticketName = e.tickets.first.name;
    final goAt = e.start.add(const Duration(minutes: 30));
    final friendPass = _holders.length > 1 ? 1 : null;
    return WamiPage(
      title: 'Ton billet',
      actions: const [],
      body: ListView(
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 470,
            child: PageView.builder(
              itemCount: _holders.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(26), border: Border.all(color: c.line, width: 0.5)),
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(e.venue, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.muted)),
                          Text(e.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.ink)),
                        ]),
                      ),
                      const Tag('Payé', icon: WamiIcons.check, color: Color(0xFF1B6E45)),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      _Cell('Date', Fmt.day(e.start)),
                      _Cell('Ouverture', Fmt.hour(e.start)),
                      _Cell('Pass', '${i + 1} / ${_holders.length} · $ticketName'),
                    ]),
                    const SizedBox(height: 16),
                    Center(child: DemoQrCode(data: '${e.id}-$i-$ref', size: 190)),
                    const SizedBox(height: 10),
                    Text(ref, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: c.ink)),
                    const SizedBox(height: 4),
                    Text(
                      _holders[i] == null ? 'Présente ce code à l’entrée. Il marche même sans connexion.' : 'Envoyé à ${_holders[i]}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: c.muted),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _holders.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                width: i == _page ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(color: i == _page ? WamiColors.accent : c.line, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
          const SizedBox(height: 18),
          WamiCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Y aller pour ${Fmt.hour(goAt)}', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              const SizedBox(height: 10),
              RouteLine(icon: WamiIcons.moto, meta: '${Fmt.minutes(place.minutes)} · ≈ ${Fmt.fcfa(place.rideFrom)}', to: place.name),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => goToPlace(context, place.id, returnTo: '/billet/${e.id}'),
                    style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder(), minimumSize: const Size(0, 44)),
                    child: const Text('Programmer la course', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => context.push('/groupe', extra: place.id),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 44), side: BorderSide(color: c.line)),
                  child: Text('À plusieurs', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
          if (friendPass != null && _holders[friendPass] == null) ...[
            const SizedBox(height: 12),
            WamiCard(
              onTap: () => _transfer(friendPass),
              child: Row(children: [
                const WamiIcon(WamiIcons.send, color: WamiColors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Le 2e pass est pour qui ?', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                    Text('Envoie-le à un ami : il l’aura dans son app.', style: TextStyle(fontSize: 12.5, color: c.muted)),
                  ]),
                ),
                WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
              ]),
            ),
          ],
          const SizedBox(height: 24),
        ],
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
        Text(value, maxLines: 2, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: c.ink)),
      ]),
    );
  }
}
