import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_text.dart';
import 'intro_painter.dart';
import 'intro_timeline.dart';

/// Intro animée du premier lancement : la moto WAMI roule dans les rues et
/// son trajet dessine le W du logo, puis « WAMI » apparaît lettre par lettre.
///
/// Un toucher passe l'intro. Si le téléphone demande de réduire les
/// animations, le logo s'affiche directement et l'intro dure 1,2 s.
class IntroPage extends StatefulWidget {
  const IntroPage({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (IntroTimeline.total * 1000).round()),
  );
  bool _done = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _ctrl.value = 4.0 / IntroTimeline.total;
      Future.delayed(const Duration(milliseconds: 1200), _finish);
    } else {
      _ctrl.forward().whenComplete(_finish);
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Scaffold(
      backgroundColor: c.bg,
      body: Semantics(
        label: 'WAMI. Sortez, bougez, partagez. Toucher pour passer.',
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value * IntroTimeline.total;
              // Fondu de sortie sur les 0,3 dernières secondes.
              final out = (1 - (t - (IntroTimeline.total - 0.3)) / 0.3).clamp(0.0, 1.0);
              return Opacity(
                opacity: out,
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: IntroPainter(t: t, colors: c, dark: context.isDark, anchor: const Offset(0.5, 0.39)),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: box.maxHeight * 0.53,
                        child: ExcludeSemantics(child: _Brand(t: t)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.t});
  final double t;

  static double _rise(double t, double start, double dur) => Curves.easeOutCubic.transform(((t - start) / dur).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    const letters = ['W', 'A', 'M', 'I'];
    final tag = _rise(t, IntroTimeline.taglineStart, 0.6);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < letters.length; i++)
              Builder(builder: (_) {
                final v = _rise(t, IntroTimeline.wordStart + i * 0.07, 0.55);
                return Opacity(
                  opacity: v,
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - v)),
                    child: Text(letters[i], style: WamiText.brandXL.copyWith(color: c.ink)),
                  ),
                );
              }),
          ],
        ),
        const SizedBox(height: 10),
        Opacity(
          opacity: tag,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - tag)),
            child: Text('Sortez. Bougez. Partagez.', style: WamiText.callout.copyWith(color: c.muted)),
          ),
        ),
      ],
    );
  }
}
