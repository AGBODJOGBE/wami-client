import 'package:flutter/material.dart';

import '../../../../core/adaptive/back_button.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/stagger.dart';

/// Cadre commun des premiers pas v4 (1.2 à 1.6) : retour, progression en
/// cinq traits, grand titre, sous-titre, contenu, bouton fixé en bas.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.title,
    this.subtitle,
    required this.children,
    required this.bottom,
    this.canPop = true,
    this.close = false,
    this.onBack,
  });

  /// 1 à 5 : Numéro, Code, Identité, Envies, Autorisations.
  final int step;
  final String title;
  final Widget? subtitle;
  final List<Widget> children;
  final Widget bottom;

  /// Faux une fois le numéro vérifié : on ne revient pas au code.
  final bool canPop;

  /// Croix au lieu de la flèche (connexion ouverte en fenêtre, RG-61).
  final bool close;
  final VoidCallback? onBack;

  static const steps = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return PopScope(
      canPop: canPop,
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
                child: Row(children: [
                  if (canPop) WamiBackButton(close: close, onPressed: onBack) else const SizedBox(width: 44, height: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      label: 'Étape $step sur $steps',
                      excludeSemantics: true,
                      child: Row(children: [
                        for (var i = 1; i <= steps; i++) ...[
                          if (i > 1) const SizedBox(width: 5),
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 4,
                              decoration: BoxDecoration(color: i <= step ? WamiColors.accent : c.line, borderRadius: BorderRadius.circular(2)),
                            ),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: StaggerIn(
                    children: [
                      Semantics(header: true, child: Text(title, style: WamiText.brandTitle.copyWith(color: c.ink))),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        DefaultTextStyle.merge(style: WamiText.callout.copyWith(color: c.muted), child: subtitle!),
                      ],
                      const SizedBox(height: 22),
                      ...children,
                    ],
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: bottom),
            ],
          ),
        ),
      ),
    );
  }
}
