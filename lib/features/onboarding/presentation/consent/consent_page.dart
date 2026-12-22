import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/check_row.dart';
import '../../../../core/adaptive/dialogs.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/session/session_cubit.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/stagger.dart';
import '../../../../core/widgets/wami_field.dart';
import '../../../../core/widgets/wami_icon.dart';
import 'consent_cubit.dart';

/// 1.3 Dernière étape (nouveau numéro) : prénom, 18 ans et plus (RG-01),
/// conditions d'utilisation. La version acceptée et la date sont enregistrées.
class ConsentPage extends StatefulWidget {
  const ConsentPage({super.key, this.returnTo});
  final String? returnTo;

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  final _name = TextEditingController();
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
    _name.dispose();
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocConsumer<ConsentCubit, ConsentState>(
      listenWhen: (a, b) => a.done != b.done,
      listener: (context, s) {
        if (!s.done) return;
        WamiHaptics.success(context);
        context.read<SessionCubit>().updateFirstName(s.firstName.trim());
        // Connexion au milieu d'une action : on y retourne. Sinon : envies.
        context.go(widget.returnTo ?? '/envies');
      },
      builder: (context, s) {
        final cubit = context.read<ConsentCubit>();
        return PopScope(
          // On ne revient pas au code : le numéro est déjà vérifié.
          canPop: false,
          child: Scaffold(
            backgroundColor: c.bg,
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaggerIn(
                      children: [
                        Text('Dernière étape', style: WamiText.brandTitle.copyWith(color: c.ink)),
                        const SizedBox(height: 8),
                        Text('Votre numéro est vérifié. Dites-nous comment vous appeler.', style: WamiText.callout.copyWith(color: c.muted)),
                        const SizedBox(height: 22),
                        WamiField(
                          controller: _name,
                          semanticLabel: 'Votre prénom',
                          prefix: WamiIcon(WamiIcons.user, size: 20, color: c.ink),
                          hint: 'Votre prénom',
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.givenName],
                          textInputAction: TextInputAction.done,
                          onChanged: cubit.nameChanged,
                        ),
                        const SizedBox(height: 16),
                        WamiCheckRow(
                          value: s.isAdult,
                          onChanged: cubit.adultChanged,
                          child: Text.rich(TextSpan(children: [
                            const TextSpan(text: 'J’ai 18 ans ou plus.\n', style: TextStyle(fontWeight: FontWeight.w700)),
                            TextSpan(text: 'WAMI est réservé aux adultes au lancement.', style: TextStyle(color: c.muted)),
                          ])),
                        ),
                        WamiCheckRow(
                          value: s.acceptsTerms,
                          onChanged: cubit.termsChanged,
                          child: Text.rich(TextSpan(children: [
                            const TextSpan(text: 'J’accepte les '),
                            TextSpan(text: 'conditions d’utilisation', style: TextStyle(color: c.tint, decoration: TextDecoration.underline, decorationColor: c.tint), recognizer: _terms),
                            const TextSpan(text: ' et la '),
                            TextSpan(text: 'politique de confidentialité', style: TextStyle(color: c.tint, decoration: TextDecoration.underline, decorationColor: c.tint), recognizer: _privacy),
                            const TextSpan(text: '.'),
                          ])),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (s.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(s.error!, textAlign: TextAlign.center, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
                      ),
                    WamiButton(label: 'Continuer', loading: s.saving, onPressed: s.canContinue ? cubit.submit : null),
                    const SizedBox(height: 10),
                    Text(
                      widget.returnTo == null ? 'Ensuite : vos envies, puis votre position.' : 'Ensuite, vous reprenez là où vous étiez.',
                      textAlign: TextAlign.center,
                      style: WamiText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
