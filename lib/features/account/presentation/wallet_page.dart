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
import '../../../shared/data/fake_catalog.dart';
import '../../payment/data/payment_repository.dart';

/// 10.2 Portefeuille : solde, recharge, points et récompenses, code promo,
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
  int _points = 340;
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

  void _topUp() => context.push('/recharger');

  Future<void> _send() async {
    // À valider : transfert entre comptes WAMI (plafond, frais, vérification).
    final id = await showWamiActionSheet<String>(context, title: 'Envoyer à un ami', actions: [
      for (final p in Demo.people.where((p) => p.id != Demo.me.id)) WamiDialogAction(label: p.name, value: p.id),
    ]);
    if (id != null && mounted) showWamiToast(context, 'Bientôt : envoi d’argent à ${Demo.people.firstWhere((p) => p.id == id).name}');
  }

  void _redeem(int cost, String label) {
    if (_points < cost) {
      showWamiToast(context, 'Il te manque ${cost - _points} points.');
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
              const Text('Solde WAMI', style: TextStyle(color: Colors.white70)),
              Text(_balance == null ? '…' : Fmt.fcfa(_balance!), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                FilledButton(
                  onPressed: _topUp,
                  style: FilledButton.styleFrom(backgroundColor: WamiColors.accent, foregroundColor: WamiColors.nuit, shape: const StadiumBorder()),
                  child: const Text('Recharger', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _send,
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), shape: const StadiumBorder()),
                  child: const Text('Envoyer à un ami', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WamiCard(
            child: Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: const Center(child: WamiIcon(WamiIcons.gift, color: WamiColors.orange)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$_points points', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: c.ink)),
                  Text('+10 par sortie partagée, +20 par lieu proposé et publié', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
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
          if (_lastCode != null) WamiCard(child: InfoRow(icon: WamiIcons.ticket, text: 'Ton code : $_lastCode')),
          const SizedBox(height: 16),
          const SectionTitle('Code promo'),
          Row(children: [
            Expanded(child: WamiField(controller: _promo, hint: 'Ex. BIENVENUE', semanticLabel: 'Code promo', textCapitalization: TextCapitalization.characters)),
            const SizedBox(width: 8),
            TextButton(onPressed: () => showWamiToast(context, _promo.text.trim().isEmpty ? 'Entre un code.' : 'Code appliqué à ta prochaine course'), child: Text('Appliquer', style: TextStyle(color: c.tint))),
          ]),
          const SizedBox(height: 16),
          const SectionTitle('Historique'),
          for (final (label, amount, date, icon) in const [
            ('Course · Place de l’Amazone', -600, 'Aujourd’hui · espèces', WamiIcons.moto),
            ('WeLovEya 2026 · 2 pass', -10000, 'Hier · solde WAMI', WamiIcons.ticket),
            ('Recharge MTN MoMo', 20000, 'Hier', WamiIcons.wallet),
            ('Saveurs du Littoral · repas', -5960, 'Lun. · MoMo', WamiIcons.food),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(12)),
                child: Center(child: WamiIcon(icon, size: 20, color: c.ink)),
              ),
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
