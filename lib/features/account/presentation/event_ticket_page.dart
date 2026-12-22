import 'package:flutter/material.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qr_code.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';

/// 7.2 Pass d'événement : un code QR par pass, glisser pour passer de l'un
/// à l'autre, transférer un pass à un ami. Luminosité au maximum conseillée.
class EventTicketPage extends StatefulWidget {
  const EventTicketPage({super.key, required this.eventId});
  final String eventId;

  @override
  State<EventTicketPage> createState() => _EventTicketPageState();
}

class _EventTicketPageState extends State<EventTicketPage> {
  final _holders = ['Afi Dossou', 'Afi Dossou'];
  int _page = 0;

  Future<void> _transfer(int i) async {
    final id = await showWamiActionSheet<String>(context, title: 'Transférer le pass ${i + 1}', actions: [
      for (final p in Demo.people.where((p) => p.id != 'me')) WamiDialogAction(label: p.name, value: p.id),
    ]);
    if (id == null || !mounted) return;
    WamiHaptics.success(context);
    final name = Demo.people.firstWhere((p) => p.id == id).name;
    setState(() => _holders[i] = name);
    showWamiToast(context, 'Pass envoyé à $name');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final e = Demo.events.where((x) => x.id == widget.eventId).firstOrNull ?? Demo.events.first;
    return WamiPage(
      title: 'Vos pass',
      body: Column(
        children: [
          const SizedBox(height: 8),
          Text(e.name, style: WamiText.title2.copyWith(color: c.ink)),
          Text('${Fmt.range(e.start, e.end)} · ${e.venue}', style: TextStyle(color: c.muted)),
          const SizedBox(height: 16),
          Expanded(
            child: PageView.builder(
              itemCount: _holders.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: WamiCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Text('Pass ${i + 1} · ${e.tickets[i < e.tickets.length ? i : 0].name}', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                    const SizedBox(height: 12),
                    DemoQrCode(data: '${e.id}-$i-${_holders[i]}', size: 200),
                    const SizedBox(height: 12),
                    Text(_holders[i], style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.ink)),
                    Text('Montrez ce code à l’entrée', style: TextStyle(color: c.muted)),
                    const Spacer(),
                    TextButton(onPressed: () => _transfer(i), child: Text('Transférer ce pass', style: TextStyle(color: c.tint, fontWeight: FontWeight.w600))),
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
                decoration: BoxDecoration(color: i == _page ? WamiColors.orange : c.line, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
