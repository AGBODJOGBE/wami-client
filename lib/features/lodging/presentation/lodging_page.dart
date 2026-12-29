import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/lodging.dart';

/// 9.1 Hébergement · recherche : où, quand, qui ; destinations populaires.
/// Les résultats s'affichent sur la carte (9.2).
class LodgingPage extends StatefulWidget {
  const LodgingPage({super.key});

  @override
  State<LodgingPage> createState() => _LodgingPageState();
}

class _LodgingPageState extends State<LodgingPage> {
  StayKind _kind = StayKind.hotel;
  String _city = 'Grand-Popo';
  DateTimeRange? _dates;
  int _adults = 2;
  int _children = 0;
  int _babies = 0;

  static const _cities = ['Cotonou', 'Grand-Popo', 'Ouidah', 'Natitingou'];
  static const _popular = [
    ('Grand-Popo', 'Plages et lagune', Scene.beach),
    ('Ouidah', 'Histoire et Route des Esclaves', Scene.market),
    ('Natitingou', 'Montagnes et cascades', Scene.lagoon),
  ];

  int get _nights => _dates == null ? 1 : _dates!.duration.inDays.clamp(1, 60);

  Future<void> _pickCity() async {
    final c = await showWamiActionSheet<String>(context, title: 'Où vas-tu ?', actions: [
      for (final city in _cities) WamiDialogAction(label: city, value: city, isDefault: city == _city),
    ]);
    if (c != null) setState(() => _city = c);
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dates,
      helpText: _kind == StayKind.hotel ? 'Arrivée et départ' : 'Entrée dans les lieux',
      saveText: 'Valider',
    );
    if (r != null) setState(() => _dates = r);
  }

  void _search() {
    final arrival = _dates?.start ?? DateTime.now().add(const Duration(days: 3));
    context.push(Uri(path: '/hebergement/carte', queryParameters: {
      'type': _kind == StayKind.hotel ? 'hotel' : 'appartement',
      'ville': _city,
      'du': '${arrival.millisecondsSinceEpoch}',
      'nuits': '$_nights',
      'n': '${_adults + _children}',
    }).toString());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final guests = _adults + _children;
    return WamiPage(
      title: 'Hébergement',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiSegmented<StayKind>(values: StayKind.values, labels: const ['Hôtels et villas', 'Appartements'], selected: _kind, onChanged: (k) => setState(() => _kind = k)),
          const SizedBox(height: 14),
          _Block(
            label: 'Où',
            value: _city,
            onTap: _pickCity,
            child: Wrap(spacing: 8, children: [
              for (final city in const ['Grand-Popo', 'Ouidah'])
                ActionChip(avatar: WamiIcon(WamiIcons.clock, size: 14, color: c.ink), label: Text(city), shape: const StadiumBorder(), onPressed: () => setState(() => _city = city)),
            ]),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _popular.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final (city, sub, scene) = _popular[i];
                final on = city == _city;
                return Semantics(
                  button: true,
                  selected: on,
                  label: '$city, $sub',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => setState(() => _city = city),
                    child: Container(
                      width: 150,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: on ? WamiColors.accent : Colors.transparent, width: 3)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Stack(fit: StackFit.expand, children: [
                          SceneImage(scene),
                          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000B1020), Color(0xCC0B1020)]))),
                          Positioned(
                            left: 12,
                            right: 10,
                            bottom: 10,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(city, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                              Text(sub, maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          _Block(
            label: 'Quand',
            value: _dates == null ? 'Choisir les dates' : '${Fmt.range(_dates!.start, _dates!.end)} · $_nights nuit${_nights > 1 ? 's' : ''}',
            onTap: _pickDates,
          ),
          const SizedBox(height: 10),
          _Block(
            label: 'Qui',
            value: '$guests voyageur${guests > 1 ? 's' : ''}${_babies > 0 ? ', $_babies bébé${_babies > 1 ? 's' : ''}' : ''}',
            child: Column(children: [
              _Guests(title: 'Adultes', detail: '13 ans et plus', value: _adults, min: 1, onChanged: (v) => setState(() => _adults = v)),
              _Guests(title: 'Enfants', detail: 'De 2 à 12 ans', value: _children, onChanged: (v) => setState(() => _children = v)),
              _Guests(title: 'Bébés', detail: 'Moins de 2 ans', value: _babies, onChanged: (v) => setState(() => _babies = v)),
            ]),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: Row(children: [
        TextButton(
          onPressed: () => setState(() {
            _dates = null;
            _adults = 2;
            _children = 0;
            _babies = 0;
          }),
          child: Text('Tout effacer', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
        ),
        const Spacer(),
        WamiButton(label: 'Rechercher', expand: false, onPressed: _search),
      ]),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.label, required this.value, this.onTap, this.child});
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text(label, style: TextStyle(color: c.muted)),
          const Spacer(),
          Flexible(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
          if (onTap != null) ...[const SizedBox(width: 4), WamiIcon(WamiIcons.chev, size: 14, color: c.muted)],
        ]),
        if (child != null) ...[const SizedBox(height: 10), child!],
      ]),
    );
  }
}

class _Guests extends StatelessWidget {
  const _Guests({required this.title, required this.detail, required this.value, required this.onChanged, this.min = 0});
  final String title;
  final String detail;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
            Text(detail, style: TextStyle(fontSize: 12.5, color: c.muted)),
          ]),
        ),
        QtyStepper(value: value, max: 10, label: title, onChanged: (v) => onChanged(v < min ? min : v)),
      ]),
    );
  }
}
