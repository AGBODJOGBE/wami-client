import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/moto_loader.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/payment.dart';
import '../data/payment_repository.dart';

/// 4.10 Paiement Mobile Money (MTN, Moov, Celtiis) ou portefeuille WAMI.
/// Après « Payer », l'utilisateur confirme sur son téléphone ; l'écran
/// attend la réponse sans bloquer (il peut revenir plus tard).
class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key, required this.request});
  final PaymentRequest request;

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _repo = GetIt.I<PaymentRepository>();
  final _phone = TextEditingController(text: '01 97 45 23 18');
  MobileMoney _method = MobileMoney.mtn;
  int? _wallet;
  bool _waiting = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _repo.walletBalance().then((r) {
      if (mounted) setState(() => _wallet = r.valueOrNull);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    setState(() => _waiting = true);
    final r = await _repo.start(widget.request, _method, _phone.text);
    if (!mounted) return;
    r.fold(
      (f) {
        setState(() => _waiting = false);
        showWamiToast(context, f.message);
      },
      (id) => _poll = Timer.periodic(const Duration(seconds: 1), (_) => _check(id)),
    );
  }

  Future<void> _check(String id) async {
    final r = await _repo.status(id);
    if (!mounted) return;
    final s = r.valueOrNull;
    if (s == null || s == PaymentStatus.pending) return;
    _poll?.cancel();
    setState(() => _waiting = false);
    if (s == PaymentStatus.succeeded) {
      WamiHaptics.success(context);
      showWamiToast(context, widget.request.successMessage);
      context.go(widget.request.successRoute);
    } else {
      WamiHaptics.error(context);
      await showWamiAlert<void>(context, title: 'Paiement refusé', message: 'Vérifiez votre solde Mobile Money ou essayez un autre moyen. Rien n’a été débité.', actions: const [
        WamiDialogAction(label: 'OK', value: null, isDefault: true),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final req = widget.request;
    final enough = _method != MobileMoney.wallet || (_wallet ?? 0) >= req.total;
    return Stack(
      children: [
        WamiPage(
          title: 'Paiement',
          body: ListView(
            children: [
              const SizedBox(height: 8),
              Text(req.title, style: WamiText.headline.copyWith(color: c.ink)),
              const SizedBox(height: 8),
              WamiCard(
                child: Column(children: [
                  for (final l in req.lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [Expanded(child: Text(l.label, style: TextStyle(color: c.ink))), Text(Fmt.fcfa(l.amount), style: TextStyle(color: c.ink))]),
                    ),
                  const Divider(),
                  Row(children: [
                    Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink))),
                    Text(Fmt.fcfa(req.total), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: c.ink)),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              const SectionTitle('Payer avec'),
              for (final m in MobileMoney.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: m == _method ? WamiColors.orange.withValues(alpha: context.isDark ? 0.2 : 0.08) : c.card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: m == _method ? WamiColors.accent : c.line, width: 1.5)),
                    child: ListTile(
                      onTap: () => setState(() => _method = m),
                      leading: _OperatorBadge(m),
                      title: Text(m.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: m == MobileMoney.wallet && _wallet != null ? Text('Solde : ${Fmt.fcfa(_wallet!)}') : null,
                      trailing: Icon(m == _method ? Icons.check_circle : Icons.circle_outlined, color: m == _method ? c.tint : c.muted),
                    ),
                  ),
                ),
              if (_method != MobileMoney.wallet) ...[
                const SizedBox(height: 8),
                WamiField(controller: _phone, prefix: const Text('+229'), keyboardType: TextInputType.phone, semanticLabel: 'Numéro Mobile Money'),
                const SizedBox(height: 6),
                Text('Vous recevrez une demande de confirmation sur ce numéro.', style: TextStyle(fontSize: 13, color: c.muted)),
              ],
              if (!enough) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Solde insuffisant. Rechargez votre portefeuille.', style: TextStyle(color: Theme.of(context).colorScheme.error))),
              const SizedBox(height: 90),
            ],
          ),
          bottom: WamiButton(label: 'Payer ${Fmt.fcfa(req.total)}', onPressed: enough && !_waiting ? _pay : null),
        ),
        if (_waiting)
          const Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: MotoLoaderOverlay(title: 'Confirmez sur votre téléphone', subtitle: 'Tapez votre code Mobile Money', accessory: MotoAccessory.sms),
            ),
          ),
      ],
    );
  }
}

class _OperatorBadge extends StatelessWidget {
  const _OperatorBadge(this.m);
  final MobileMoney m;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, t) = switch (m) {
      MobileMoney.mtn => (const Color(0xFFFFCC00), const Color(0xFF1A1A1A), 'MTN'),
      MobileMoney.moov => (const Color(0xFF0066B3), Colors.white, 'Moov'),
      MobileMoney.celtiis => (const Color(0xFF6A2C91), Colors.white, 'Cel'),
      MobileMoney.wallet => (WamiColors.accent, WamiColors.nuit, 'W'),
    };
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      alignment: Alignment.center,
      child: Text(t, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}
