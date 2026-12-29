import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// 5.1 Organiser une sortie de groupe. Le chauffeur prend l'organisateur, puis les autres
/// au point de rencontre public. Le prix est divisé à l'arrivée entre les
/// présents ; chacun paie sa part ou une personne paie pour tous.
class GroupPage extends StatefulWidget {
  const GroupPage({super.key, this.placeId});
  final String? placeId;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  final _repo = GetIt.I<MobilityRepository>();
  final _meeting = TextEditingController(text: 'Carrefour Vèdoko');
  late Place _place = Demo.placeById(widget.placeId ?? 'ganvie');
  DateTime _when = DateTime.now().add(const Duration(days: 1));
  final Set<String> _invited = {'kevin'};
  bool _onePays = false;
  bool _saving = false;

  List<Person> get _friends => Demo.people.where((p) => p.id != 'me').toList();
  Vehicle get _vehicle => _invited.length + 1 > 4 ? Vehicle.van : Vehicle.car;
  int get _estimate => (_place.rideFrom * (_vehicle == Vehicle.van ? 4.5 : 2.6) / 50).round() * 50;
  int get _each => ((_estimate / (_invited.length + 1)) / 50).ceil() * 50;

  @override
  void dispose() {
    _meeting.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _saving = true);
    final r = await _repo.createGroup(
      place: _place,
      when: _when,
      meetingPoint: _meeting.text,
      invited: _friends.where((p) => _invited.contains(p.id)).toList(),
      vehicle: _vehicle,
      onePays: _onePays,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold((f) => showWamiToast(context, f.message), (id) {
      WamiHaptics.success(context);
      showWamiToast(context, 'Invitations envoyées à ${_invited.length} personne${_invited.length > 1 ? 's' : ''}');
      context.go('/rendez-vous/$id');
    });
  }

  static const _points = ['Carrefour Vèdoko', 'Station Cadjèhoun', 'Étoile Rouge'];

  Future<void> _inviteMore() async {
    final id = await showWamiActionSheet<String>(context, title: 'Inviter des abonnés', actions: [
      for (final p in _friends)
        if (!_invited.contains(p.id)) WamiDialogAction(label: p.name, value: p.id),
    ]);
    if (id != null) setState(() => _invited.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final invited = _friends.where((p) => _invited.contains(p.id)).toList();
    return WamiPage(
      title: 'Sortie de groupe',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 72, height: 72, child: SceneImage(_place.scene))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_place.name, maxLines: 2, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.ink)),
                  const SizedBox(height: 2),
                  Text('${Fmt.day(_when)} · départ ${Fmt.hour(_when)}', style: TextStyle(fontSize: 13, color: c.muted)),
                ]),
              ),
              TextButton(
                onPressed: () async {
                  final d = await pickWamiDateTime(context, initial: _when);
                  if (d != null) setState(() => _when = d);
                },
                child: Text('Changer', style: TextStyle(color: c.tint, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('Point de rendez-vous'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final pt in _points)
              ChoiceChip(
                label: Text(pt),
                selected: _meeting.text == pt,
                showCheckmark: false,
                onSelected: (_) => setState(() => _meeting.text = pt),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _meeting.text == pt ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            WamiIcon(WamiIcons.shield, size: 15, color: c.muted),
            const SizedBox(width: 6),
            Expanded(child: Text('Toujours un lieu public. Ton adresse n’est jamais montrée aux autres.', style: TextStyle(fontSize: 13, color: c.muted))),
          ]),
          const SizedBox(height: 18),
          const SectionTitle('Qui vient ?'),
          _Who(person: Demo.me, name: 'Toi', detail: 'Pris en charge chez toi', status: 'Organisateur'),
          for (final p in invited)
            Dismissible(
              key: ValueKey(p.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => setState(() => _invited.remove(p.id)),
              background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Text('Retirer', style: TextStyle(color: Color(0xFFE0482A), fontWeight: FontWeight.w700))),
              child: _Who(person: p, name: p.name.split(' ').first, detail: 'Au point de rendez-vous', status: 'Invité'),
            ),
          TextButton.icon(
            onPressed: _invited.length == _friends.length ? null : _inviteMore,
            icon: WamiIcon(WamiIcons.plus, size: 16, color: c.tint),
            label: Text('Inviter des abonnés', style: TextStyle(color: c.tint, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 10),
          const SectionTitle('Qui paie ?'),
          Wrap(spacing: 8, children: [
            for (final (v, l) in const [(false, 'Chacun sa part'), (true, 'Je paie pour tous')])
              ChoiceChip(
                label: Text(l),
                selected: _onePays == v,
                showCheckmark: false,
                onSelected: (_) => setState(() => _onePays = v),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _onePays == v ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 10),
          Text(
            _onePays
                ? '${_vehicle.label} · ≈ ${Fmt.fcfa(_estimate)} pour toi, payé à l’arrivée.'
                : '${_vehicle.label} · ≈ ${Fmt.fcfa(_each)} chacun. Le prix final est divisé entre ceux qui font vraiment la course.',
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Envoyer les invitations', loading: _saving, onPressed: _invited.isEmpty ? null : _send),
    );
  }
}

class _Who extends StatelessWidget {
  const _Who({required this.person, required this.name, required this.detail, required this.status});
  final Person person;
  final String name;
  final String detail;
  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Avatar(person, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
            Text(detail, style: TextStyle(fontSize: 12.5, color: c.muted)),
          ]),
        ),
        Text(status, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.muted)),
      ]),
    );
  }
}
