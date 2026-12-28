import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/delivery.dart';

/// Ce que le menu passe au panier.
class CartArgs {
  const CartArgs({required this.restaurant, required this.quantities});
  final Restaurant restaurant;
  final Map<String, int> quantities;
}

/// 7.3 Panier : articles, adresse, heure, code promo, total, puis paiement.
class CartPage extends StatefulWidget {
  const CartPage({super.key, required this.args});
  final CartArgs args;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final Map<String, int> _qty = Map.of(widget.args.quantities);
  String _address = 'Maison · Fidjrossè, rue 12.345';
  bool _asap = true;

  /// Code promo appliqué (démo : WAMI30 = −30 % sur le repas, à valider).
  String? _promo;

  Restaurant get _r => widget.args.restaurant;
  List<MenuItem> get _items => [for (final m in _r.menu) if ((_qty[m.id] ?? 0) > 0) m];
  int get _meal => _items.fold(0, (a, m) => a + m.price * _qty[m.id]!);
  int get _discount => _promo == null ? 0 : (_meal * 0.3).round();
  int get _total => _meal + _r.fee - _discount;

  Future<void> _askPromo() async {
    final ctrl = TextEditingController(text: _promo ?? '');
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Code promo'),
        content: Material(type: MaterialType.transparency, child: TextField(controller: ctrl, autofocus: true, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'WAMI30'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, ctrl.text.trim().toUpperCase()), child: const Text('Appliquer')),
        ],
      ),
    );
    ctrl.dispose();
    if (code == null || !mounted) return;
    if (code == 'WAMI30') {
      setState(() => _promo = code);
    } else {
      showWamiToast(context, 'Ce code n’existe pas ou a expiré.');
    }
  }

  Future<void> _chooseAddress() async {
    final a = await showWamiActionSheet<String>(context, title: 'Livrer à', actions: const [
      WamiDialogAction(label: 'Maison · Fidjrossè, rue 12.345', value: 'Maison · Fidjrossè, rue 12.345'),
      WamiDialogAction(label: 'Travail · Ganhi, immeuble Kora', value: 'Travail · Ganhi, immeuble Kora'),
      WamiDialogAction(label: 'Ma position actuelle', value: 'Ma position actuelle'),
    ]);
    if (a != null) setState(() => _address = a);
  }

  void _order() {
    final ref = 'C-${DateTime.now().millisecondsSinceEpoch % 10000}';
    context.push('/paiement', extra: PaymentRequest(
      title: _r.name,
      purpose: 'delivery',
      lines: [
        for (final m in _items) PaymentLine('${_qty[m.id]} × ${m.name}', m.price * _qty[m.id]!),
        PaymentLine('Livraison', _r.fee),
        if (_discount > 0) PaymentLine('Réduction $_promo', -_discount),
      ],
      successRoute: '/livraison/suivi/$ref',
      successMessage: 'Commande envoyée à ${_r.name}',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final items = _items;
    if (items.isEmpty) {
      return WamiPage(title: 'Ton panier', body: EmptyState(text: 'Ton panier est vide.', action: 'Voir le menu', onAction: () => context.pop()));
    }
    final arrival = DateTime.now().add(Duration(minutes: _r.minutes));
    return WamiPage(
      title: 'Ton panier',
      body: ListView(
        children: [
          Text(_r.name, style: TextStyle(color: c.muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final m in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.name, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                    Text(Fmt.fcfa(m.price), style: TextStyle(color: c.muted, fontSize: 13)),
                  ]),
                ),
                QtyStepper(value: _qty[m.id]!, label: m.name, onChanged: (v) => setState(() => _qty[m.id] = v)),
              ]),
            ),
          const SizedBox(height: 12),
          WamiCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(children: [
              _Row(icon: WamiIcons.pin, title: 'Livrer à', value: _address, onTap: _chooseAddress),
              Divider(height: 1, color: c.line),
              _Row(
                icon: WamiIcons.clock,
                title: _asap ? 'Dès que possible' : 'Plus tard',
                value: _asap ? 'Arrivée vers ${Fmt.hour(arrival)}' : 'Le restaurant confirme l’heure',
                onTap: () => setState(() => _asap = !_asap),
              ),
              Divider(height: 1, color: c.line),
              _Row(
                icon: WamiIcons.gift,
                title: _promo == null ? 'Ajouter un code promo' : '$_promo appliqué',
                value: _promo == null ? 'Réduction sur le repas' : '−30 % sur le repas',
                onTap: _askPromo,
                done: _promo != null,
              ),
            ]),
          ),
          const SizedBox(height: 16),
          _Total('Repas', Fmt.fcfa(_meal)),
          _Total('Livraison', Fmt.fcfa(_r.fee)),
          if (_discount > 0) _Total('Réduction $_promo', '−${Fmt.fcfa(_discount)}', color: const Color(0xFF1B6E45)),
          const SizedBox(height: 4),
          _Total('Total', Fmt.fcfa(_total), strong: true),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Commander · ${Fmt.fcfa(_total)}', onPressed: _order),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.value, required this.onTap, this.done = false});
  final String icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(12)),
            child: Center(child: WamiIcon(icon, size: 19, color: WamiColors.orange)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: c.ink)),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.muted)),
            ]),
          ),
          WamiIcon(done ? WamiIcons.check : WamiIcons.chev, size: 16, color: done ? const Color(0xFF1B6E45) : c.muted),
        ]),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.label, this.value, {this.strong = false, this.color});
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final style = TextStyle(fontSize: strong ? 17 : 14, fontWeight: strong ? FontWeight.w800 : FontWeight.w500, color: color ?? (strong ? c.ink : c.muted));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(value, style: style.copyWith(color: color ?? c.ink))]),
    );
  }
}
