import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/check_row.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// 4.8 Sortie de groupe. Le chauffeur prend l'organisateur, puis les autres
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
  final _meeting = TextEditingController(text: 'Carrefour Vèdoko, devant la pharmacie');
  late Place _place = Demo.placeById(widget.placeId ?? 'ganvie');
  DateTime _when = DateTime.now().add(const Duration(days: 1));
  final Set<String> _invited = {'kevin'};
  bool _onePays = false;
  bool _saving = false;

  List<Person> get _friends => Demo.people.where((p) => p.id != 'me').toList();
  Vehicle get _vehicle => _invited.length + 1 > 4 ? Vehicle.van : Vehicle.car;
  int get _estimate => (_place.rideFrom * (_vehicle == Vehicle.van ? 3.6 : 1.9) / 50).round() * 50;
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
      context.go('/activites');
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Sortie de groupe',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiCard(
            onTap: () async {
              final id = await showWamiActionSheet<String>(context, title: 'Destination', actions: [for (final p in Demo.places) WamiDialogAction(label: p.name, value: p.id)]);
              if (id != null) setState(() => _place = Demo.placeById(id));
            },
            child: InfoRow(icon: WamiIcons.flag, text: _place.name, trailing: Text('Changer', style: TextStyle(color: c.tint))),
          ),
          const SizedBox(height: 10),
          WamiCard(
            onTap: () async {
              final d = await pickWamiDateTime(context, initial: _when);
              if (d != null) setState(() => _when = d);
            },
            child: InfoRow(icon: WamiIcons.cal, text: '${Fmt.day(_when)} · ${Fmt.hour(_when)}', trailing: Text('Modifier', style: TextStyle(color: c.tint))),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Point de rencontre'),
          WamiField(controller: _meeting, prefix: WamiIcon(WamiIcons.pin, size: 20, color: c.ink), hint: 'Un lieu public et connu', semanticLabel: 'Point de rencontre'),
          const SizedBox(height: 6),
          Text('Le chauffeur passe d’abord vous prendre, puis les autres ici.', style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 16),
          const SectionTitle('Inviter'),
          for (final p in _friends)
            WamiCheckRow(
              value: _invited.contains(p.id),
              onChanged: (v) => setState(() => v ? _invited.add(p.id) : _invited.remove(p.id)),
              child: Row(children: [Avatar(p, size: 30), const SizedBox(width: 10), Text(p.name)]),
            ),
          const SizedBox(height: 16),
          const SectionTitle('Paiement à l’arrivée'),
          WamiSegmented<bool>(values: const [false, true], labels: const ['Chacun sa part', 'Je paie tout'], selected: _onePays, onChanged: (v) => setState(() => _onePays = v)),
          const SizedBox(height: 10),
          WamiCard(
            child: Column(children: [
              InfoRow(icon: _vehicle == Vehicle.van ? WamiIcons.van : WamiIcons.car, text: '${_vehicle.label} · ${_invited.length + 1} personnes'),
              InfoRow(icon: WamiIcons.wallet, text: _onePays ? 'Estimation : ${Fmt.fcfa(_estimate)} pour vous' : 'Estimation : ≈ ${Fmt.fcfa(_each)} chacun'),
            ]),
          ),
          const SizedBox(height: 6),
          Text('Le prix final est divisé entre les personnes réellement présentes.', style: TextStyle(fontSize: 13, color: c.muted)),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Envoyer les invitations', loading: _saving, onPressed: _invited.isEmpty ? null : _send),
    );
  }
}
