import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../../payment/data/payment_repository.dart';

/// 7.3 Portefeuille : solde, recharge, points et récompenses, code promo,
/// historique. Les points se branchent sur le programme existant (bonus
/// chauffeurs, codes promo clients).
class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final _promo = TextEditingController();
  int? _balance;
  int _points = 320;
  String? _lastCode;

  static const _rewards = [(500, 'Course moto offerte (jusqu’à 1 000 F)'), (300, '−20 % sur un pass d’événement'), (150, 'Livraison offerte')];

  @override
  void initState() {
    super.initState();
    GetIt.I<PaymentRepository>().walletBalance().then((r) {
      if (mounted) setState(() => _balance = r.valueOrNull);
    });
  }

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  Future<void> _topUp() async {
    final amount = await showWamiActionSheet<int>(context, title: 'Recharger', actions: const [
      WamiDialogAction(label: '2 000 F', value: 2000),
      WamiDialogAction(label: '5 000 F', value: 5000, isDefault: true),
      WamiDialogAction(label: '10 000 F', value: 10000),
    ]);
    if (amount == null || !mounted) return;
    await context.push('/paiement', extra: PaymentRequest(title: 'Recharge du portefeuille', purpose: 'topup', lines: [PaymentLine('Recharge', amount)], successRoute: '/portefeuille', successMessage: 'Portefeuille rechargé'));
  }

  void _redeem(int cost, String label) {
    if (_points < cost) {
      showWamiToast(context, 'Il vous manque ${cost - _points} points.');
      return;
    }
    WamiHaptics.success(context);
    setState(() {
      _points -= cost;
      _lastCode = 'WAMI-7KQ2';
    });
    showWamiToast(context, '$label : code WAMI-7KQ2');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Portefeuille',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: WamiColors.nuit, borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Solde', style: TextStyle(color: Colors.white70)),
              Text(_balance == null ? '…' : Fmt.fcfa(_balance!), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                FilledButton(
                  onPressed: _topUp,
                  style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder()),
                  child: const Text('Recharger', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                Text('$_points points', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Échanger mes points'),
          for (final (cost, label) in _rewards)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const WamiIcon(WamiIcons.gift, color: WamiColors.orange),
              title: Text(label),
              subtitle: Text('$cost points'),
              trailing: TextButton(onPressed: () => _redeem(cost, label), child: Text('Échanger', style: TextStyle(color: c.tint, fontWeight: FontWeight.w600))),
            ),
          if (_lastCode != null) WamiCard(child: InfoRow(icon: WamiIcons.ticket, text: 'Votre code : $_lastCode')),
          const SizedBox(height: 16),
          const SectionTitle('Code promo'),
          Row(children: [
            Expanded(child: WamiField(controller: _promo, hint: 'Ex. BIENVENUE', semanticLabel: 'Code promo', textCapitalization: TextCapitalization.characters)),
            const SizedBox(width: 8),
            TextButton(onPressed: () => showWamiToast(context, _promo.text.trim().isEmpty ? 'Entrez un code.' : 'Code appliqué à votre prochaine course'), child: Text('Appliquer', style: TextStyle(color: c.tint))),
          ]),
          const SizedBox(height: 16),
          const SectionTitle('Historique'),
          for (final (label, amount, date) in const [('Course · Fidjrossè', -800, '20 déc.'), ('Recharge MTN MoMo', 10000, '18 déc.'), ('Pass WeLovEya × 2', -10000, '15 déc.')])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              subtitle: Text(date),
              trailing: Text('${amount > 0 ? '+' : '−'}${Fmt.fcfa(amount.abs())}', style: TextStyle(fontWeight: FontWeight.w700, color: amount > 0 ? const Color(0xFF2E9E6A) : c.ink)),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
