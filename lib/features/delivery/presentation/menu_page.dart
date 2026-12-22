import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/session/require_account.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/photo_header_page.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../domain/delivery.dart';

/// 5.7 Menu du restaurant : catégories, quantités, panier, commande.
class MenuPage extends StatefulWidget {
  const MenuPage({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  Restaurant? _r;
  final Map<String, int> _cart = {};

  @override
  void initState() {
    super.initState();
    GetIt.I<DeliveryRepository>().restaurant(widget.restaurantId).then((r) {
      if (mounted) setState(() => _r = r.valueOrNull);
    });
  }

  int get _count => _cart.values.fold(0, (a, b) => a + b);
  int _subtotal(Restaurant r) => r.menu.fold(0, (a, m) => a + m.price * (_cart[m.id] ?? 0));

  Future<void> _order(Restaurant r) async {
    if (!await requireAccount(context, returnTo: '/menu/${r.id}')) return;
    if (!mounted) return;
    await context.push('/paiement', extra: PaymentRequest(
      title: r.name,
      purpose: 'delivery',
      lines: [
        for (final m in r.menu)
          if ((_cart[m.id] ?? 0) > 0) PaymentLine('${_cart[m.id]} × ${m.name}', m.price * _cart[m.id]!),
        PaymentLine('Livraison', r.fee),
      ],
      successRoute: '/livraison/suivi/cmd-${DateTime.now().millisecondsSinceEpoch}',
      successMessage: 'Commande envoyée au restaurant',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final r = _r;
    if (r == null) return const WamiPage(title: 'Menu', body: Loading());
    final categories = <String>{for (final m in r.menu) m.category};
    return PhotoHeaderPage(
      scene: r.scene,
      height: 240,
      overlay: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(r.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
        Text('${r.cuisine} · ${Fmt.minutes(r.minutes)}', style: const TextStyle(color: Colors.white)),
      ]),
      slivers: [
        for (final cat in categories) ...[
          SliverPadding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), sliver: SliverToBoxAdapter(child: SectionTitle(cat))),
          SliverList.list(children: [
            for (final m in r.menu.where((m) => m.category == cat))
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(m.description.isEmpty ? Fmt.fcfa(m.price) : '${m.description} · ${Fmt.fcfa(m.price)}'),
                trailing: QtyStepper(value: _cart[m.id] ?? 0, label: m.name, onChanged: (v) => setState(() => _cart[m.id] = v)),
              ),
          ]),
        ],
      ],
      bottom: _count == 0
          ? null
          : BottomActionBar(
              child: Row(children: [
                Expanded(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('$_count article(s) + livraison', style: TextStyle(color: c.muted, fontSize: 13)),
                    Text(Fmt.fcfa(_subtotal(r) + r.fee), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.ink)),
                  ]),
                ),
                WamiButton(label: 'Commander', expand: false, onPressed: () => _order(r)),
              ]),
            ),
    );
  }
}
