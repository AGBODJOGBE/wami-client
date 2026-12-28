import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/delivery.dart';

enum _Mode { city, intercity, food }

/// 5.6 Livraison : colis en ville, colis de ville à ville, restaurant.
class DeliveryPage extends StatefulWidget {
  const DeliveryPage({super.key, this.meals = false});

  /// Ouvre directement l'onglet Restaurant (tuile « Repas » de Partir).
  final bool meals;

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  final _repo = GetIt.I<DeliveryRepository>();
  final _from = TextEditingController(text: 'Ma position · Cadjèhoun');
  final _to = TextEditingController();
  late _Mode _mode = widget.meals ? _Mode.food : _Mode.city;
  String _size = 'Petit';
  int? _price;
  List<Restaurant> _restaurants = const [];

  @override
  void initState() {
    super.initState();
    _estimate();
    _repo.restaurants().then((r) {
      if (mounted) setState(() => _restaurants = r.valueOrNull ?? const []);
    });
  }

  Future<void> _estimate() async {
    final r = await _repo.estimateParcel(intercity: _mode == _Mode.intercity, size: _size);
    if (mounted) setState(() => _price = r.valueOrNull);
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final parcel = _mode != _Mode.food;
    return WamiPage(
      title: 'Livraison',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiSegmented<_Mode>(
            values: _Mode.values,
            labels: const ['En ville', 'Ville à ville', 'Restaurant'],
            selected: _mode,
            onChanged: (m) {
              setState(() => _mode = m);
              _estimate();
            },
          ),
          const SizedBox(height: 16),
          if (parcel) ...[
            WamiField(controller: _from, prefix: WamiIcon(WamiIcons.pin, size: 20, color: c.ink), hint: 'Où récupérer ?', semanticLabel: 'Adresse de récupération'),
            const SizedBox(height: 10),
            WamiField(
              controller: _to,
              prefix: WamiIcon(WamiIcons.flag, size: 20, color: c.ink),
              hint: _mode == _Mode.intercity ? 'Ville et adresse d’arrivée' : 'Où livrer ?',
              semanticLabel: 'Adresse de livraison',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            const SectionTitle('Taille du colis'),
            Wrap(spacing: 8, children: [
              for (final s in const ['Petit', 'Moyen', 'Grand'])
                ChoiceChip(
                  label: Text(s),
                  selected: _size == s,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _size = s);
                    _estimate();
                  },
                  shape: const StadiumBorder(),
                ),
            ]),
            const SizedBox(height: 8),
            Text(
              _mode == _Mode.intercity ? 'Le colis voyage en bus partenaire ; un livreur le dépose à l’arrivée.' : 'Un livreur à moto récupère et livre dans l’heure.',
              style: TextStyle(fontSize: 13, color: c.muted),
            ),
          ] else ...[
            for (final r in _restaurants)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WamiCard(
                  padding: EdgeInsets.zero,
                  onTap: () => context.push('/menu/${r.id}'),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(height: 120, child: SceneImage(r.scene)),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(r.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.ink)),
                            Text('${r.cuisine} · ${Fmt.minutes(r.minutes)} · livraison ${Fmt.fcfa(r.fee)}', style: TextStyle(fontSize: 13, color: c.muted)),
                          ]),
                        ),
                        WamiIcon(WamiIcons.chev, color: c.muted),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
          const SizedBox(height: 90),
        ],
      ),
      bottom: parcel
          ? WamiButton(
              label: _price == null ? 'Envoyer le colis' : 'Envoyer le colis · ${Fmt.fcfa(_price!)}',
              onPressed: _to.text.trim().isEmpty || _price == null
                  ? null
                  : () => context.push('/paiement', extra: PaymentRequest(
                        title: _mode == _Mode.intercity ? 'Colis de ville à ville' : 'Colis en ville',
                        purpose: 'delivery',
                        lines: [PaymentLine('Colis ${_size.toLowerCase()}', _price!)],
                        successRoute: '/livraison/suivi/col-${DateTime.now().millisecondsSinceEpoch}',
                        successMessage: 'Un livreur arrive',
                      )),
            )
          : null,
    );
  }
}
