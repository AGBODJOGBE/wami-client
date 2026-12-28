import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';

/// 10.3 Recharger le portefeuille : un montant, puis le paiement Mobile Money.
class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  static const _amounts = [2000, 5000, 10000, 20000];
  int _amount = 5000;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Recharger',
      body: ListView(
        children: [
          const SizedBox(height: 28),
          Text('Montant', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, color: c.muted)),
          Semantics(
            liveRegion: true,
            child: Text(Fmt.fcfa(_amount), textAlign: TextAlign.center, style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: c.ink)),
          ),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final a in _amounts)
              ChoiceChip(
                label: Text(Fmt.fcfa(a)),
                selected: a == _amount,
                showCheckmark: false,
                onSelected: (_) => setState(() => _amount = a),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: a == _amount ? Colors.white : c.ink),
              ),
          ]),
          const SizedBox(height: 28),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            WamiIcon(WamiIcons.phone, size: 16, color: c.muted),
            const SizedBox(width: 8),
            Expanded(child: Text('Tu choisis ensuite MTN MoMo, Moov Money ou Celtiis Cash, puis tu confirmes sur ton téléphone avec ton code.', style: TextStyle(fontSize: 13, color: c.muted))),
          ]),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(
        label: 'Recharger ${Fmt.fcfa(_amount)}',
        onPressed: () => context.push('/paiement', extra: PaymentRequest(
          title: 'Recharge du portefeuille',
          purpose: 'topup',
          lines: [PaymentLine('Recharge', _amount)],
          successRoute: '/portefeuille',
          successMessage: 'Portefeuille rechargé',
        )),
      ),
    );
  }
}
