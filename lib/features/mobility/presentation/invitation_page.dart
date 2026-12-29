import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/mobility.dart';

/// 4.9 Invitation vue par l'invité : qui, où, quand, combien ; Je viens / Je ne peux pas.
class InvitationPage extends StatefulWidget {
  const InvitationPage({super.key, required this.inviteId});
  final String inviteId;

  @override
  State<InvitationPage> createState() => _InvitationPageState();
}

class _InvitationPageState extends State<InvitationPage> {
  final _repo = GetIt.I<MobilityRepository>();
  GroupInvite? _invite;
  bool? _answer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _repo.invite(widget.inviteId).then((r) {
      if (mounted) setState(() => _invite = r.valueOrNull);
    });
  }

  Future<void> _respond(bool accept) async {
    if (!await requireAccount(context, returnTo: '/invitation/${widget.inviteId}')) return;
    if (!mounted) return;
    setState(() => _busy = true);
    await _repo.respond(widget.inviteId, accept: accept);
    if (!mounted) return;
    if (accept) WamiHaptics.success(context);
    setState(() {
      _busy = false;
      _answer = accept;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final i = _invite;
    if (i == null) return const WamiPage(title: 'Invitation', body: Loading());
    final people = [...i.going, if (_answer == true) ...i.pending.where((p) => p.id == 'me')];
    final count = people.isEmpty ? 1 : people.length;
    final each = ((i.estimate / count) / 50).ceil() * 50;
    return WamiPage(
      title: 'Invitation',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(24), child: SizedBox(height: 170, child: SceneImage(i.place.scene))),
          const SizedBox(height: 14),
          Row(children: [
            Avatar(i.organizer, size: 40),
            const SizedBox(width: 10),
            Expanded(child: Text('${i.organizer.name.split(' ').first} t’invite à une sortie de groupe', style: WamiText.headline.copyWith(color: c.ink))),
          ]),
          const SizedBox(height: 8),
          Text('${i.place.name}, ${Fmt.day(i.when).split(' ').first}', style: WamiText.brandTitle.copyWith(color: c.ink)),
          const SizedBox(height: 8),
          InfoRow(icon: WamiIcons.cal, text: '${Fmt.day(i.when)} · rendez-vous ${Fmt.hour(i.when)}'),
          InfoRow(icon: WamiIcons.pin, text: '${i.meetingPoint} (lieu public)'),
          const SizedBox(height: 10),
          WamiCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                AvatarStack([...people, ...i.pending.where((p) => p.id != 'me')].take(4).toList(), size: 28),
                const SizedBox(width: 10),
                Text('${people.length} / ${i.vehicle.seats} places', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              ]),
              const SizedBox(height: 10),
              Text('≈ ${Fmt.fcfa(each)} chacun, payé à l’arrivée', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: WamiColors.orange)),
              const SizedBox(height: 4),
              Text('Le prix se divise entre ceux qui font vraiment la course. Si tu ne viens pas, tu ne paies rien.', style: TextStyle(fontSize: 13, color: c.muted)),
            ]),
          ),
          if (_answer != null) ...[
            const SizedBox(height: 16),
            WamiCard(
              child: Row(children: [
                WamiIcon(_answer! ? WamiIcons.check : WamiIcons.x, color: _answer! ? const Color(0xFF2E9E6A) : WamiColors.orange),
                const SizedBox(width: 10),
                Expanded(child: Text(_answer! ? 'Tu es inscrit. Rendez-vous au point de rencontre.' : 'Réponse envoyée. ${i.organizer.name.split(' ').first} est prévenu.', style: TextStyle(color: c.ink))),
              ]),
            ),
          ],
          const SizedBox(height: 90),
        ],
      ),
      bottom: _answer != null
          ? (_answer!
              ? Row(children: [
                  Expanded(child: WamiButton.secondary(label: 'Discussion', onPressed: () => context.push('/messages/${i.organizer.id}'))),
                  const SizedBox(width: 10),
                  Expanded(child: WamiButton(label: 'Point de rendez-vous', onPressed: () => context.push('/rendez-vous/${i.id}'))),
                ])
              : WamiButton.secondary(label: 'Retour au fil', onPressed: () => context.go('/fil')))
          : Row(children: [
              Expanded(child: WamiButton.secondary(label: 'Refuser', onPressed: _busy ? null : () => _respond(false))),
              const SizedBox(width: 10),
              Expanded(child: WamiButton(label: 'Je viens', loading: _busy, onPressed: () => _respond(true))),
            ]),
    );
  }
}
