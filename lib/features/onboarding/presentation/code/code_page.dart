import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/back_button.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/session/session_cubit.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/moto_loader.dart';
import '../../../../core/widgets/stagger.dart';
import 'code_cubit.dart';

/// 1.3 Code SMS : 6 cases, remplissage automatique du code reçu
/// (suggestion « Depuis Messages » au-dessus du clavier iPhone, suggestion
/// du clavier Google sur Android), renvoi après 60 s.
///
/// Code juste : nouveau numéro → Dernière étape ; numéro déjà inscrit →
/// le Fil directement (RG-62), ou retour à l'action en cours (RG-61).
class CodePage extends StatefulWidget {
  const CodePage({super.key, this.returnTo});
  final String? returnTo;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> with SingleTickerProviderStateMixin {
  final _input = TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _onState(BuildContext context, CodeState s) async {
    if (s.error != null && s.code.isEmpty) {
      WamiHaptics.error(context);
      _input.clear();
      if (!context.reduceMotion) _shake.forward(from: 0);
    }
    if (s.status == CodeStatus.success && s.result != null) {
      WamiHaptics.confirm(context);
      final session = context.read<SessionCubit>();
      final router = GoRouter.of(context);
      final res = s.result!;
      await session.signedIn(res.accessToken, firstName: res.firstName);
      if (res.isNewUser) {
        router.go('/identite', extra: widget.returnTo);
      } else {
        router.go(widget.returnTo ?? '/fil');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocConsumer<CodeCubit, CodeState>(
      listenWhen: (a, b) => a.status != b.status || a.errorCount != b.errorCount,
      listener: _onState,
      builder: (context, s) {
        final cubit = context.read<CodeCubit>();
        return Scaffold(
          backgroundColor: c.bg,
          body: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: StaggerIn(
                    children: [
                      Row(children: [
                        const WamiBackButton(),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            label: 'Étape 2 sur 5',
                            excludeSemantics: true,
                            child: Row(children: [
                              for (var i = 1; i <= 5; i++) ...[
                                if (i > 1) const SizedBox(width: 5),
                                Expanded(child: Container(height: 4, decoration: BoxDecoration(color: i <= 2 ? WamiColors.accent : c.line, borderRadius: BorderRadius.circular(2)))),
                              ],
                            ]),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 22),
                      Text('Entre le code', style: WamiText.brandTitle.copyWith(color: c.ink)),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          text: 'Envoyé par SMS au +229 ${s.ticket.phone.display}. ',
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: () => context.pop(),
                                child: Text('Modifier', style: TextStyle(color: c.tint, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: c.tint)),
                              ),
                            ),
                          ],
                        ),
                        style: WamiText.callout.copyWith(color: c.muted),
                      ),
                      const SizedBox(height: 22),
                      AnimatedBuilder(
                        animation: _shake,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(math.sin(_shake.value * math.pi * 6) * 10 * (1 - _shake.value), 0),
                          child: child,
                        ),
                        child: _CodeBoxes(
                          code: s.code,
                          controller: _input,
                          focus: _focus,
                          enabled: s.status == CodeStatus.typing,
                          onChanged: cubit.changed,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (s.error != null)
                        Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error))
                      else
                        _Resend(secondsLeft: s.secondsLeft, onResend: cubit.resend),
                    ],
                  ),
                ),
              ),
              if (s.status == CodeStatus.verifying)
                const Positioned.fill(
                  child: MotoLoaderOverlay(title: 'Vérification…', subtitle: 'On confirme ton code', accessory: MotoAccessory.pin),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Six cases visibles, alimentées par un seul champ invisible : c'est ce
/// champ qui reçoit la suggestion du code SMS (`AutofillHints.oneTimeCode`).
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({required this.code, required this.controller, required this.focus, required this.enabled, required this.onChanged});
  final String code;
  final TextEditingController controller;
  final FocusNode focus;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      label: 'Code à 6 chiffres, ${code.length} saisis',
      textField: true,
      child: GestureDetector(
        onTap: () => focus.requestFocus(),
        child: Stack(
          children: [
            // Champ réel, invisible mais focalisable.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: controller,
                  focusNode: focus,
                  autofocus: true,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  onChanged: onChanged,
                  showCursor: false,
                  enableInteractiveSelection: false,
                ),
              ),
            ),
            IgnorePointer(
              child: Row(
                children: [
                  for (var i = 0; i < 6; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _Box(digit: i < code.length ? code[i] : null, current: i == code.length && enabled, colors: c)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.current, required this.colors});
  final String? digit;
  final bool current;
  final WamiColors colors;

  @override
  Widget build(BuildContext context) {
    final filled = digit != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 60,
      decoration: BoxDecoration(
        color: filled || current ? colors.card : colors.bg2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: current ? WamiColors.accent : (filled ? colors.line : Colors.transparent), width: 1.5),
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, a) => ScaleTransition(scale: Tween(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)), child: child),
        child: filled
            ? Text(digit!, key: ValueKey(digit), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: colors.ink))
            : current
                ? Container(key: const ValueKey('caret'), width: 2, height: 26, color: WamiColors.orange)
                : const SizedBox.shrink(),
      ),
    );
  }
}

class _Resend extends StatelessWidget {
  const _Resend({required this.secondsLeft, required this.onResend});
  final int secondsLeft;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    if (secondsLeft > 0) {
      final m = secondsLeft ~/ 60, sec = (secondsLeft % 60).toString().padLeft(2, '0');
      return Text('Pas reçu ? Renvoyer le code dans $m:$sec', style: WamiText.footnote.copyWith(color: c.muted));
    }
    return GestureDetector(
      onTap: onResend,
      child: Text('Pas reçu ? Renvoyer le code', style: WamiText.footnote.copyWith(color: c.tint, fontWeight: FontWeight.w600)),
    );
  }
}
