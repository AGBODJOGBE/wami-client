import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/route_line.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/stagger.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../../../core/widgets/wami_logo.dart';

/// 1.1 Bienvenue (v4) : la promesse en une phrase, un exemple de trajet,
/// « Commencer » ou « Explorer sans compte » (RG-61).
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 470,
            child: Stack(fit: StackFit.expand, children: [
              const SceneImage(Scene.beach, alignment: Alignment(0, -0.2)),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.25), Colors.transparent, c.bg],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              ),
            ]),
          ),
          Positioned(left: 20, top: top + 14, child: const WamiLogo(onDark: true, size: 28)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  StaggerIn(
                    delay: const Duration(milliseconds: 150),
                    children: [
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(children: [
                            const TextSpan(text: 'Sors.\n'),
                            TextSpan(text: 'On s’occupe du trajet.', style: TextStyle(color: c.ink.withValues(alpha: 0.72))),
                          ]),
                          style: WamiText.brandXL.copyWith(fontSize: 34, color: c.ink),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Vois où vont les gens autour de toi, et vas-y en un geste : moto, auto, bus, ou même te faire livrer.',
                        style: WamiText.callout.copyWith(color: c.muted),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.line, width: 0.5)),
                        child: const RouteLine(icon: WamiIcons.moto, meta: '14 min · ≈ 800 F', to: 'Fidjrossè'),
                      ),
                      const SizedBox(height: 22),
                      WamiButton(label: 'Commencer', onPressed: () => context.push('/numero')),
                      const SizedBox(height: 8),
                      Center(child: WamiTextLink(label: 'Explorer sans compte', onPressed: () => context.go('/fil'))),
                      const SizedBox(height: 4),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        WamiIcon(WamiIcons.shield, size: 14, color: c.muted),
                        const SizedBox(width: 6),
                        Text('Réservé aux 18 ans et plus.', style: WamiText.caption.copyWith(color: c.muted)),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
