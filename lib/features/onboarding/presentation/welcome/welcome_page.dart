import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/check_row.dart';
import '../../../../core/adaptive/dialogs.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/moto_loader.dart';
import '../../../../core/widgets/wami_field.dart';
import '../widgets/benin_flag.dart';
import '../widgets/onboarding_args.dart';
import '../widgets/onboarding_scaffold.dart';
import 'phone_cubit.dart';
import 'phone_formatter.dart';

/// 1.2 Ton numéro : +229, déclaration 18 ans et plus et conditions (RG-01),
/// « Recevoir le code ».
///
/// [returnTo] non nul : ouverte en fenêtre par une action qui demande un
/// compte (RG-61) ; la flèche devient une croix.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, this.returnTo});
  final String? returnTo;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _phone = TextEditingController();
  bool _accepted = false;
  late final TapGestureRecognizer _terms = TapGestureRecognizer()..onTap = _openTerms;
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()..onTap = _openTerms;

  void _openTerms() {
    // À brancher : page web des conditions (lien fourni par le juriste).
    showWamiAlert<void>(context, title: 'Conditions d’utilisation', message: 'Le texte définitif sera fourni par le juriste.', actions: const [
      WamiDialogAction(label: 'OK', value: null, isDefault: true),
    ]);
  }

  @override
  void dispose() {
    _phone.dispose();
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  void _onState(BuildContext context, PhoneState s) {
    if (s.status == PhoneStatus.sent && s.ticket != null) {
      WamiHaptics.confirm(context);
      context.read<PhoneCubit>().consumed();
      context.push('/code', extra: CodeArgs(ticket: s.ticket!, returnTo: widget.returnTo));
    }
    if (s.error != null) WamiHaptics.error(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final modal = widget.returnTo != null;
    return BlocConsumer<PhoneCubit, PhoneState>(
      listenWhen: (a, b) => a.status != b.status || a.error != b.error,
      listener: _onState,
      builder: (context, s) {
        final cubit = context.read<PhoneCubit>();
        final link = TextStyle(color: c.tint, decoration: TextDecoration.underline, decorationColor: c.tint);
        return Stack(
          children: [
            OnboardingScaffold(
              step: 1,
              close: modal,
              onBack: () => context.canPop() ? context.pop() : context.go('/bienvenue'),
              title: modal ? 'Connecte-toi pour continuer' : 'Ton numéro',
              subtitle: const Text('On t’envoie un code par SMS. Ton numéro n’est jamais affiché aux autres.'),
              children: [
                WamiField(
                  controller: _phone,
                  autofocus: true,
                  semanticLabel: 'Numéro de téléphone',
                  prefix: const Row(mainAxisSize: MainAxisSize.min, children: [BeninFlag(), SizedBox(width: 8), Text('+229')]),
                  hint: '01 XX XX XX XX',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')), BeninPhoneFormatter()],
                  onChanged: cubit.changed,
                  onSubmitted: (_) => _accepted ? cubit.submit() : null,
                ),
                if (s.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
                  ),
                const SizedBox(height: 18),
                WamiCheckRow(
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v),
                  child: Text.rich(TextSpan(children: [
                    const TextSpan(text: 'J’ai 18 ans ou plus et j’accepte les '),
                    TextSpan(text: 'conditions', style: link, recognizer: _terms),
                    const TextSpan(text: ' et la '),
                    TextSpan(text: 'politique de confidentialité', style: link, recognizer: _privacy),
                    const TextSpan(text: '.'),
                  ])),
                ),
              ],
              bottom: WamiButton(label: 'Recevoir le code', onPressed: s.isComplete && _accepted ? cubit.submit : null),
            ),
            if (s.status == PhoneStatus.sending)
              const Positioned.fill(child: MotoLoaderOverlay(title: 'Envoi du code…', subtitle: 'Un SMS arrive sur ton téléphone')),
          ],
        );
      },
    );
  }
}
