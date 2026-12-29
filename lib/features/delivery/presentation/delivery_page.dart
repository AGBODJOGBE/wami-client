import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/delivery.dart';

/// 8.1 Envoyer un colis : récupération, livraison, destinataire (il reçoit
/// le code de remise par SMS), taille, fragile, encaissement à la livraison.
/// En ville à moto dans l'heure ; de ville à ville par bus partenaire.
class DeliveryPage extends StatefulWidget {
  const DeliveryPage({super.key});

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  final _repo = GetIt.I<DeliveryRepository>();
  final _from = TextEditingController(text: 'Maison · Akpakpa, vons du CEG');
  final _to = TextEditingController();
  final _recipient = TextEditingController();
  final _phone = TextEditingController();
  bool _intercity = false;
  String _size = 'Moyen';
  bool _fragile = false;
  bool _cashOnDelivery = false;
  int? _price;

  static const _sizes = [('Petit', 'Documents'), ('Moyen', 'Sac, boîte'), ('Grand', 'Carton')];

  bool get _ready => _to.text.trim().isNotEmpty && _recipient.text.trim().length >= 2 && _phone.text.replaceAll(' ', '').length >= 8 && _price != null;

  @override
  void initState() {
    super.initState();
    _estimate();
  }

  Future<void> _estimate() async {
    final r = await _repo.estimateParcel(intercity: _intercity, size: _size);
    if (mounted) setState(() => _price = r.valueOrNull);
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _recipient.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _order() {
    final ref = 'K-${DateTime.now().millisecondsSinceEpoch % 10000}';
    context.push('/paiement', extra: PaymentRequest(
      title: _intercity ? 'Colis de ville à ville' : 'Colis en ville',
      purpose: 'delivery',
      lines: [
        PaymentLine('Colis ${_size.toLowerCase()}${_fragile ? ', fragile' : ''}', _price!),
      ],
      successRoute: '/livraison/suivi/$ref',
      successMessage: '${_recipient.text.trim().split(' ').first} reçoit son code par SMS',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Envoyer un colis',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          WamiSegmented<bool>(
            values: const [false, true],
            labels: const ['En ville', 'Ville à ville'],
            selected: _intercity,
            onChanged: (v) {
              setState(() => _intercity = v);
              _estimate();
            },
          ),
          const SizedBox(height: 14),
          WamiField(controller: _from, prefix: WamiIcon(WamiIcons.box, size: 20, color: c.ink), hint: 'Récupérer à', semanticLabel: 'Adresse de récupération'),
          const SizedBox(height: 10),
          WamiField(
            controller: _to,
            prefix: const WamiIcon(WamiIcons.pin, size: 20, color: WamiColors.orange),
            hint: _intercity ? 'Ville et adresse d’arrivée' : 'Livrer à (quartier, repère)',
            semanticLabel: 'Adresse de livraison',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Destinataire'),
          Row(children: [
            Expanded(
              child: WamiField(
                controller: _recipient,
                prefix: WamiIcon(WamiIcons.user, size: 20, color: c.ink),
                hint: 'Nom',
                semanticLabel: 'Nom du destinataire',
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: WamiField(
                controller: _phone,
                prefix: const Text('+229'),
                hint: '01 XX XX XX XX',
                keyboardType: TextInputType.phone,
                semanticLabel: 'Téléphone du destinataire',
                onChanged: (_) => setState(() {}),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Text('Il reçoit le code de remise par SMS. Le colis n’est remis qu’avec ce code.', style: TextStyle(fontSize: 12.5, color: c.muted)),
          const SizedBox(height: 16),
          const SectionTitle('Taille'),
          Row(children: [
            for (var i = 0; i < _sizes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _SizeCard(
                  title: _sizes[i].$1,
                  detail: _sizes[i].$2,
                  selected: _size == _sizes[i].$1,
                  onTap: () {
                    setState(() => _size = _sizes[i].$1);
                    _estimate();
                  },
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          _Toggle(title: 'Fragile', detail: 'Le livreur le transporte à part', value: _fragile, onChanged: (v) => setState(() => _fragile = v)),
          _Toggle(title: 'Encaisser à la livraison', detail: 'Le livreur récupère l’argent pour toi', value: _cashOnDelivery, onChanged: (v) => setState(() => _cashOnDelivery = v)),
          const SizedBox(height: 90),
        ],
      ),
      bottom: Row(children: [
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_intercity ? 'Bus partenaire · demain' : 'Moto · ≈ 25 min', style: TextStyle(fontSize: 13, color: c.muted)),
            Text(_price == null ? '…' : Fmt.fcfa(_price!), style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: c.ink)),
          ]),
        ),
        WamiButton(label: 'Commander', expand: false, onPressed: _ready ? _order : null),
      ]),
    );
  }
}

class _SizeCard extends StatelessWidget {
  const _SizeCard({required this.title, required this.detail, required this.selected, required this.onTap});
  final String title;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $detail',
      excludeSemantics: true,
      child: Material(
        color: selected ? WamiColors.accent.withValues(alpha: context.isDark ? 0.2 : 0.12) : c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: selected ? WamiColors.accent : c.line, width: 1.5)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(children: [
              WamiIcon(WamiIcons.box, size: title == 'Petit' ? 20 : (title == 'Moyen' ? 26 : 32), color: selected ? WamiColors.orange : c.ink),
              const SizedBox(height: 6),
              Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              Text(detail, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: c.muted)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.title, required this.detail, required this.value, required this.onChanged});
  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
              Text(detail, style: TextStyle(fontSize: 12.5, color: c.muted)),
            ]),
          ),
          Switch.adaptive(value: value, activeTrackColor: WamiColors.orange, onChanged: onChanged),
        ]),
      ),
    );
  }
}
