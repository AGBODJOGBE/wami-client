import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/load_cubit.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../../../shared/domain/payment.dart';
import 'go_to_place.dart';

/// 3.3 Événement : dates, lieu, pass (quantités), achat, Y aller.
/// La vente de pass suppose un accord avec l'organisateur (à valider).
class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  final Map<String, int> _qty = {};

  int _total(WamiEvent e) => e.tickets.fold(0, (a, t) => a + t.price * (_qty[t.id] ?? 0));
  int _count() => _qty.values.fold(0, (a, b) => a + b);

  Future<void> _buy(WamiEvent e) async {
    if (!await requireAccount(context, returnTo: '/evenement/${e.id}')) return;
    if (!mounted) return;
    final lines = [
      for (final t in e.tickets)
        if ((_qty[t.id] ?? 0) > 0) PaymentLine('${_qty[t.id]} × ${t.name}', t.price * _qty[t.id]!),
      const PaymentLine('Frais de service', 0),
    ];
    await context.push('/paiement', extra: PaymentRequest(
      title: e.name,
      lines: lines,
      successRoute: '/billet/${e.id}',
      successMessage: 'Tes pass sont dans Mes activités',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<LoadCubit<WamiEvent>, LoadState<WamiEvent>>(
      builder: (context, s) {
        final e = s.value;
        if (e == null) return WamiPage(title: 'Événement', body: s.error == null ? const Loading() : EmptyState(text: s.error!));
        final place = Demo.placeById(e.placeId);
        final count = _count();
        return PhotoHeaderPage(
          scene: e.scene,
          actions: [WamiBarAction(icon: WamiIcons.share, label: 'Partager', onTap: () => showWamiToast(context, 'Lien copié'))],
          overlay: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Tag(e.kind, onPhoto: true),
                const SizedBox(width: 8),
                Text(e.venue, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              Text(e.name, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
              Text('${Fmt.range(e.start, e.end)} · ${Fmt.hour(e.start)}', style: const TextStyle(color: Colors.white, fontSize: 15)),
            ],
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(children: [
                Row(children: [
                  AvatarStack(Demo.people.where((p) => p.id != Demo.me.id).take(3).toList(), size: 26),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${Fmt.thousands(e.going)} personnes y vont, dont des gens que tu suis', style: TextStyle(fontSize: 13, color: c.muted))),
                ]),
                const SizedBox(height: 12),
                Text(e.description, style: WamiText.body.copyWith(color: c.ink, height: 1.45)),
                const SizedBox(height: 8),
                InfoRow(
                  icon: WamiIcons.pin,
                  text: '${e.venue} · ${Fmt.minutes(place.minutes)} en moto',
                  trailing: TextButton(onPressed: () => context.push('/lieu/${place.id}'), child: Text('Le lieu', style: TextStyle(color: c.tint))),
                ),
                InfoRow(icon: WamiIcons.cal, text: '${Fmt.day(e.start)} → ${Fmt.day(e.end)}'),
                InfoRow(icon: WamiIcons.flag, text: 'Organisé par ${e.organizer}'),
                const SizedBox(height: 8),
                const SectionTitle('Pass'),
                for (final t in e.tickets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: WamiCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                                Text('${Fmt.fcfa(t.price)} · ${t.left < 200 ? 'plus que ${t.left}' : 'disponible'}', style: TextStyle(color: c.muted, fontSize: 13)),
                              ],
                            ),
                          ),
                          QtyStepper(value: _qty[t.id] ?? 0, max: t.left < 10 ? t.left : 10, label: t.name, onChanged: (v) => setState(() => _qty[t.id] = v)),
                        ],
                      ),
                    ),
                  ),
                Text('Paiement Mobile Money ou solde WAMI. Billet QR valable hors connexion.', style: TextStyle(fontSize: 12.5, color: c.muted)),
                const SizedBox(height: 16),
                Text('Pour y aller', style: WamiText.headline.copyWith(color: c.ink)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => goToPlace(context, place.id, returnTo: '/evenement/${e.id}'),
                  child: RouteLine(icon: WamiIcons.moto, meta: '${Fmt.minutes(place.minutes)} · ≈ ${Fmt.fcfa(place.rideFrom)}', to: place.name),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ],
          bottom: BottomActionBar(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(count == 0 ? 'Choisis tes pass' : '$count pass', style: TextStyle(color: c.muted, fontSize: 13)),
                      Text(Fmt.fcfa(_total(e)), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
                    ],
                  ),
                ),
                WamiButton(label: 'Acheter', expand: false, onPressed: count == 0 ? null : () => _buy(e)),
              ],
            ),
          ),
        );
      },
    );
  }
}
