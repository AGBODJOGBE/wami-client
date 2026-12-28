import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/lodging.dart';

/// 9.4 Réservation confirmée : récapitulatif, puis comment y aller
/// (bus entre villes ou auto à plusieurs).
class BookingConfirmedPage extends StatefulWidget {
  const BookingConfirmedPage({super.key, required this.stayId, required this.arrival, required this.nights});
  final String stayId;
  final DateTime arrival;
  final int nights;

  @override
  State<BookingConfirmedPage> createState() => _BookingConfirmedPageState();
}

class _BookingConfirmedPageState extends State<BookingConfirmedPage> {
  Stay? _s;

  @override
  void initState() {
    super.initState();
    GetIt.I<LodgingRepository>().stay(widget.stayId).then((r) {
      if (mounted) setState(() => _s = r.valueOrNull);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final s = _s;
    if (s == null) return const WamiPage(title: 'Réservation', body: Loading());
    final end = widget.arrival.add(Duration(days: widget.nights));
    final ref = 'R-${widget.stayId.hashCode.abs() % 9000 + 1000}';
    return WamiPage(
      title: 'Réservation',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(24), child: SizedBox(height: 150, child: SceneImage(s.scenes.first))),
          const SizedBox(height: 16),
          Text('C’est réservé !', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c.ink)),
          const SizedBox(height: 6),
          Text('On t’attend le ${Fmt.day(widget.arrival)} dès 14 h. L’adresse exacte est maintenant visible.', textAlign: TextAlign.center, style: TextStyle(color: c.muted)),
          const SizedBox(height: 16),
          WamiCard(
            child: Column(children: [
              _Line('Réservation', ref),
              _Line('Logement', s.name),
              _Line('Dates', '${Fmt.range(widget.arrival, end)} · ${widget.nights} nuit${widget.nights > 1 ? 's' : ''}'),
              _Line('Adresse', '${s.area}, ${s.city}'),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionTitle('Comment y aller ?'),
          _Way(icon: WamiIcons.bus, title: 'Bus entre villes', sub: 'Billets Bus Bénin vers ${s.city}', action: 'Voir', onTap: () => context.push('/bus')),
          _Way(icon: WamiIcons.users, title: 'Auto à plusieurs', sub: 'Le prix est divisé entre les présents', action: 'Organiser', onTap: () => context.push('/groupe')),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Voir mes activités', onPressed: () => context.go('/activites')),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 110, child: Text(label, style: TextStyle(color: c.muted))),
        Expanded(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink))),
      ]),
    );
  }
}

class _Way extends StatelessWidget {
  const _Way({required this.icon, required this.title, required this.sub, required this.action, required this.onTap});
  final String icon;
  final String title;
  final String sub;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(12)),
          child: Center(child: WamiIcon(icon, color: WamiColors.orange)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
            Text(sub, style: TextStyle(fontSize: 12.5, color: c.muted)),
          ]),
        ),
        OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 38)), child: Text(action)),
      ]),
    );
  }
}
