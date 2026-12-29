import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/pickers.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/lodging.dart';

/// 5.10 Fiche hébergement : photos, équipements, dates, nuits, course
/// depuis la gare ; appartement : demande de visite.
class LodgingDetailPage extends StatefulWidget {
  const LodgingDetailPage({super.key, required this.stayId});
  final String stayId;

  @override
  State<LodgingDetailPage> createState() => _LodgingDetailPageState();
}

class _LodgingDetailPageState extends State<LodgingDetailPage> {
  Stay? _s;
  DateTime _arrival = DateTime.now().add(const Duration(days: 3));
  int _nights = 2;
  bool _ride = true;

  @override
  void initState() {
    super.initState();
    GetIt.I<LodgingRepository>().stay(widget.stayId).then((r) {
      if (mounted) setState(() => _s = r.valueOrNull);
    });
  }

  Future<void> _book(Stay s) async {
    if (!await requireAccount(context, returnTo: '/hebergement/${s.id}')) return;
    if (!mounted) return;
    if (s.kind == StayKind.apartment) {
      final d = await pickWamiDateTime(context, initial: DateTime.now().add(const Duration(days: 1, hours: 2)));
      if (d == null || !mounted) return;
      await showWamiAlert<void>(context, title: 'Demande envoyée', message: 'Le propriétaire confirme la visite du ${Fmt.day(d)} à ${Fmt.hour(d)}. Tu recevras une notification.', actions: const [
        WamiDialogAction(label: 'OK', value: null, isDefault: true),
      ]);
      return;
    }
    await context.push('/paiement', extra: PaymentRequest(
      title: s.name,
      purpose: 'booking',
      lines: [
        PaymentLine('$_nights nuit${_nights > 1 ? 's' : ''} · ${Fmt.day(_arrival)}', s.pricePerNight * _nights),
        if (_ride) PaymentLine('Course depuis la gare', s.stationRide),
      ],
      successRoute: '/reservation/${s.id}?du=${_arrival.millisecondsSinceEpoch}&nuits=$_nights',
      successMessage: 'Réservation confirmée',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final s = _s;
    if (s == null) return const WamiPage(title: 'Hébergement', body: Loading());
    final hotel = s.kind == StayKind.hotel;
    final total = hotel ? s.pricePerNight * _nights + (_ride ? s.stationRide : 0) : s.pricePerNight;
    return PhotoHeaderPage(
      scene: s.scenes.first,
      overlay: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Tag('1 / ${s.scenes.length} photos', icon: WamiIcons.image, onPhoto: true),
        const SizedBox(height: 8),
        Text(s.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
        Text('${s.area}, ${s.city} · ★ ${s.rating} · séjours confirmés', style: const TextStyle(color: Colors.white)),
      ]),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(children: [
            Wrap(spacing: 6, runSpacing: 6, children: [for (final a in s.amenities) Tag(a)]),
            const SizedBox(height: 14),
            Text(s.description, style: WamiText.body.copyWith(color: c.ink)),
            const SizedBox(height: 14),
            WamiCard(
              child: Row(children: [
                CircleAvatar(radius: 22, backgroundColor: WamiColors.accent, child: Text(s.name.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.w800, color: WamiColors.nuit))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Établissement vérifié par WAMI', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                    Text('Répond en général en 1 h', style: TextStyle(fontSize: 12.5, color: c.muted)),
                  ]),
                ),
                const WamiIcon(WamiIcons.verified, color: Color(0xFF1B6E45)),
              ]),
            ),
            if (s.city != 'Cotonou') ...[
              const SizedBox(height: 10),
              WamiCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Y aller depuis Cotonou', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  const SizedBox(height: 10),
                  InkWell(onTap: () => context.push('/bus'), child: RouteLine(icon: WamiIcons.bus, meta: 'Bus · dès 2 500 F', to: s.city)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => context.push('/groupe'),
                    child: Text('Ou en auto, à partager à plusieurs', style: TextStyle(fontSize: 13, color: c.tint, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 16),
            if (hotel) ...[
              WamiCard(
                onTap: () async {
                  final d = await pickWamiDateTime(context, initial: _arrival);
                  if (d != null) setState(() => _arrival = d);
                },
                child: InfoRow(icon: WamiIcons.cal, text: 'Arrivée : ${Fmt.day(_arrival)}', trailing: Text('Modifier', style: TextStyle(color: c.tint))),
              ),
              const SizedBox(height: 10),
              WamiCard(
                child: Row(children: [
                  Expanded(child: InfoRow(icon: WamiIcons.bed, text: '$_nights nuit${_nights > 1 ? 's' : ''}')),
                  QtyStepper(value: _nights, label: 'nuit', max: 30, onChanged: (v) => setState(() => _nights = v < 1 ? 1 : v)),
                ]),
              ),
              const SizedBox(height: 10),
              WamiCard(
                child: Row(children: [
                  const WamiIcon(WamiIcons.moto, color: WamiColors.orange),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Course depuis la gare · ${Fmt.fcfa(s.stationRide)}', style: TextStyle(color: c.ink))),
                  Switch.adaptive(value: _ride, activeTrackColor: WamiColors.orange, onChanged: (v) => setState(() => _ride = v)),
                ]),
              ),
            ] else
              Text('Loyer mensuel. La visite est gratuite ; la caution se règle avec le propriétaire.', style: TextStyle(color: c.muted)),
          ]),
        ),
      ],
      bottom: BottomActionBar(
        child: Row(children: [
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hotel ? '$_nights nuit${_nights > 1 ? 's' : ''} · tout compris' : 'Par mois', style: TextStyle(color: c.muted, fontSize: 13)),
              Text(Fmt.fcfa(total), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
            ]),
          ),
          WamiButton(label: hotel ? 'Réserver' : 'Demander une visite', expand: false, onPressed: () => _book(s)),
        ]),
      ),
    );
  }
}
