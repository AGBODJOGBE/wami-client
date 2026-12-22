import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/back_button.dart';
import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/moto_loader.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/stagger.dart';
import '../../../../core/widgets/wami_field.dart';
import '../../../../core/widgets/wami_logo.dart';
import '../widgets/benin_flag.dart';
import '../widgets/onboarding_args.dart';
import 'phone_cubit.dart';
import 'phone_formatter.dart';

/// 1.1 Bienvenue : promesse, numéro (+229), « Recevoir le code ».
///
/// [returnTo] non nul : ouverte en fenêtre par une action qui demande un
/// compte (RG-61). Le lien « sans compte » devient alors une croix.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, this.returnTo});
  final String? returnTo;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with SingleTickerProviderStateMixin {
  final _phone = TextEditingController();
  late final AnimationController _hero = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hero.isDismissed) return;
    if (context.reduceMotion) {
      _hero.value = 1;
    } else {
      _hero.forward();
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _hero.dispose();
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
    final top = MediaQuery.paddingOf(context).top;

    return BlocConsumer<PhoneCubit, PhoneState>(
      listenWhen: (a, b) => a.status != b.status || a.error != b.error,
      listener: _onState,
      builder: (context, s) {
        final cubit = context.read<PhoneCubit>();
        return Scaffold(
          backgroundColor: c.bg,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              // Photo d'ambiance, qui se fond dans le fond.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 420,
                child: AnimatedBuilder(
                  animation: _hero,
                  builder: (context, child) {
                    final v = Curves.easeOutCubic.transform(_hero.value);
                    return Opacity(opacity: v, child: Transform.scale(scale: 1.08 - 0.08 * v, child: child));
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const SceneImage(Scene.beach, alignment: Alignment(0, -0.3)),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black.withValues(alpha: 0.18), Colors.transparent, Colors.transparent, c.bg],
                            stops: const [0, 0.3, 0.55, 1],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 12,
                top: top + 12,
                child: Row(
                  children: [
                    const WamiLogo(onDark: true),
                    const Spacer(),
                    if (modal) WamiBackButton(close: true, onPressed: () => context.pop()),
                  ],
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 300, 20, 24),
                  child: StaggerIn(
                    delay: const Duration(milliseconds: 250),
                    children: [
                      Text(
                        modal ? 'Connectez-vous pour continuer.' : 'Trouvez où sortir. WAMI vous y emmène.',
                        style: WamiText.brandTitle.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 10),
                      Text('Entrez votre numéro : on vous envoie un code par SMS.', style: WamiText.callout.copyWith(color: c.muted)),
                      const SizedBox(height: 18),
                      WamiField(
                        controller: _phone,
                        semanticLabel: 'Numéro de téléphone',
                        prefix: const Row(mainAxisSize: MainAxisSize.min, children: [BeninFlag(), SizedBox(width: 8), Text('+229')]),
                        hint: '01 XX XX XX XX',
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.telephoneNumberNational],
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')), BeninPhoneFormatter()],
                        onChanged: cubit.changed,
                        onSubmitted: (_) => cubit.submit(),
                      ),
                      if (s.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 4),
                          child: Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
                        ),
                      const SizedBox(height: 14),
                      WamiButton(label: 'Recevoir le code', onPressed: s.isComplete ? cubit.submit : null),
                      const SizedBox(height: 12),
                      Text(
                        'En continuant, vous confirmez avoir 18 ans ou plus et acceptez les conditions d’utilisation.',
                        textAlign: TextAlign.center,
                        style: WamiText.caption.copyWith(color: c.muted),
                      ),
                      if (!modal) ...[
                        const SizedBox(height: 6),
                        Center(child: WamiTextLink(label: 'Regarder d’abord, sans compte', onPressed: () => context.go('/decouvrir'))),
                      ],
                    ],
                  ),
                ),
              ),
              if (s.status == PhoneStatus.sending)
                const Positioned.fill(
                  child: MotoLoaderOverlay(title: 'Envoi du code…', subtitle: 'Un SMS arrive sur votre téléphone'),
                ),
            ],
          ),
        );
      },
    );
  }
}
