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
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../../discover/presentation/go_to_place.dart';
import '../domain/mobility.dart';

/// 2.3 Refaire la sortie d'un ami (RG-65) : même lieu, même jour de la
/// semaine ; le prix est recalculé et reste une estimation (RG-66).
class RedoOutingPage extends StatefulWidget {
  const RedoOutingPage({super.key, required this.postId});
  final String postId;

  @override
  State<RedoOutingPage> createState() => _RedoOutingPageState();
}

class _RedoOutingPageState extends State<RedoOutingPage> {
  final _repo = GetIt.I<MobilityRepository>();
  late final Post? _post = Demo.posts.where((p) => p.id == widget.postId).isEmpty ? null : Demo.posts.firstWhere((p) => p.id == widget.postId);
  late final Place? _place = _post == null ? null : Demo.placeById(_post!.placeId);

  /// null = maintenant.
  DateTime? _when;
  int _riders = 1;
  List<RideOption> _options = const [];
  RideOption? _option;
  bool _saving = false;

  static const _days = {'lundi': 1, 'mardi': 2, 'mercredi': 3, 'jeudi': 4, 'vendredi': 5, 'samedi': 6, 'dimanche': 7};

  /// Prochain jour de la semaine cité dans « Y était dimanche », à 17 h.
  DateTime? get _sameDay {
    final when = _post?.when.toLowerCase() ?? '';
    for (final e in _days.entries) {
      if (when.contains(e.key)) {
        final now = DateTime.now();
        var d = DateTime(now.year, now.month, now.day, 17);
        while (d.weekday != e.value || !d.isAfter(now.add(const Duration(minutes: 30)))) {
          d = d.add(const Duration(days: 1));
        }
        return d;
      }
    }
    return null;
  }

  DateTime get _tonight {
    final now = DateTime.now();
    final d = DateTime(now.year, now.month, now.day, 20);
    return d.isAfter(now.add(const Duration(minutes: 30))) ? d : d.add(const Duration(days: 1));
  }

  @override
  void initState() {
    super.initState();
    _when = _sameDay;
    _estimate();
  }

  Future<void> _estimate() async {
    final place = _place;
    if (place == null) return;
    final r = await _repo.estimate(place, riders: _riders);
    if (!mounted) return;
    final list = r.valueOrNull ?? const <RideOption>[];
    setState(() {
      _options = list;
      _option = list.isEmpty ? null : list.first;
    });
  }

  Future<void> _confirm() async {
    final place = _place;
    final o = _option;
    final when = _when;
    if (place == null || o == null) return;
    if (when == null) {
      await goToPlace(context, place.id);
      return;
    }
    setState(() => _saving = true);
    final r = await _repo.scheduleOuting(place, when, o);
    if (!mounted) return;
    setState(() => _saving = false);
    await r.fold(
      (f) async => showWamiToast(context, f.message),
      (_) async {
        WamiHaptics.success(context);
        await showWamiAlert<void>(context, title: 'Sortie programmée', message: '${Fmt.day(when)} à ${Fmt.hour(when)} vers ${place.name}. Le prix sera confirmé 30 minutes avant le départ.', actions: const [
          WamiDialogAction(label: 'OK', value: null, isDefault: true),
        ]);
        if (mounted) context.go('/activites');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final post = _post;
    final place = _place;
    if (post == null || place == null) {
      return WamiPage(title: 'Refaire', body: EmptyState(text: 'Cette publication n’existe plus.', action: 'Retour au fil', onAction: () => context.go('/fil')));
    }
    final o = _option;
    final sameDay = _sameDay;
    final whenChoices = <(String, DateTime?)>[
      ('Maintenant', null),
      ('Ce soir', _tonight),
      if (sameDay != null) ('${Fmt.day(sameDay)} · ${Fmt.hour(sameDay)}', sameDay),
    ];
    final custom = _when != null && !whenChoices.any((w) => w.$2 == _when);
    return WamiPage(
      title: 'Refaire',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 64, height: 64, child: SceneImage(post.scene))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('La sortie de ${post.author.name.split(' ').first}', style: TextStyle(fontSize: 13, color: c.muted)),
                Text(place.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c.ink)),
                Text(post.when, style: TextStyle(fontSize: 13, color: c.muted)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          RouteLine(icon: WamiIcons.moto, meta: Fmt.minutes(place.minutes), to: place.name),
          const SizedBox(height: 20),
          const SectionTitle('Quand'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (label, date) in whenChoices)
              ChoiceChip(
                label: Text(label),
                selected: _when == date && !custom,
                showCheckmark: false,
                onSelected: (_) => setState(() => _when = date),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _when == date && !custom ? Colors.white : c.ink),
              ),
            ChoiceChip(
              avatar: WamiIcon(WamiIcons.cal, size: 16, color: custom ? Colors.white : c.ink),
              label: Text(custom ? '${Fmt.day(_when!)} · ${Fmt.hour(_when!)}' : 'Choisir'),
              selected: custom,
              showCheckmark: false,
              onSelected: (_) async {
                final d = await pickWamiDateTime(context, initial: _when ?? _tonight);
                if (d != null) setState(() => _when = d);
              },
              shape: const StadiumBorder(),
              selectedColor: WamiColors.nuit,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: custom ? Colors.white : c.ink),
            ),
          ]),
          const SizedBox(height: 20),
          const SectionTitle('Avec qui'),
          Wrap(spacing: 8, children: [
            for (final (label, n) in const [('Seul', 1), ('À deux', 2), ('À quatre', 4)])
              ChoiceChip(
                label: Text(label),
                selected: _riders == n,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() => _riders = n);
                  _estimate();
                },
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _riders == n ? Colors.white : c.ink),
              ),
            ActionChip(
              avatar: WamiIcon(WamiIcons.users, size: 16, color: c.ink),
              label: const Text('Inviter des amis'),
              shape: const StadiumBorder(),
              onPressed: () => context.push('/groupe', extra: place.id),
            ),
          ]),
          const SizedBox(height: 20),
          const SectionTitle('Véhicule'),
          for (final opt in _options)
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: opt == o,
              onTap: () => setState(() => _option = opt),
              leading: Icon(opt == o ? Icons.check_circle : Icons.circle_outlined, color: opt == o ? c.tint : c.muted),
              title: Text(opt.vehicle.label, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
              subtitle: _riders > 1 ? Text('${Fmt.fcfa((opt.price / _riders).ceil())} chacun', style: TextStyle(color: c.muted)) : null,
              trailing: Text('≈ ${Fmt.fcfa(opt.price)}', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Prix estimé, valable 10 minutes. Il est recalculé au moment de commander.', style: TextStyle(fontSize: 12.5, color: c.muted)),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(
        label: o == null ? 'Choisir un véhicule' : (_when == null ? 'Y aller · ≈ ${Fmt.fcfa(o.price)}' : 'Programmer · ≈ ${Fmt.fcfa(o.price)}'),
        loading: _saving,
        onPressed: o == null ? null : _confirm,
      ),
    );
  }
}
