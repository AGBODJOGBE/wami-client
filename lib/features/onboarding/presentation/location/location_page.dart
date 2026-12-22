import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/dialogs.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/scene_image.dart';
import '../../../../core/widgets/stagger.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../domain/entities/onboarding_entities.dart';
import 'location_cubit.dart';

/// 1.5 Localisation : on explique AVANT la demande du système, puis
/// « pendant l'utilisation » uniquement. Alternative : choisir sa ville.
class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  Future<void> _pickCity(BuildContext context) async {
    final cubit = context.read<LocationCubit>();
    final city = await showWamiActionSheet<City>(
      context,
      title: 'Votre ville',
      actions: [for (final c in cubit.cities) WamiDialogAction(label: c.name, value: c, isDefault: c.id == 'cotonou')],
    );
    if (city != null) await cubit.choose(city);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocConsumer<LocationCubit, LocationState>(
      listenWhen: (a, b) => a.city != b.city || a.error != b.error,
      listener: (context, s) {
        if (s.city != null) {
          WamiHaptics.success(context);
          context.go('/decouvrir');
        } else if (s.error != null) {
          showWamiToast(context, s.error!);
        }
      },
      builder: (context, s) {
        return Scaffold(
          backgroundColor: c.bg,
          body: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 380,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const SceneImage(Scene.stage),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, c.bg],
                          stops: const [0.5, 1],
                        ),
                      ),
                    ),
                    const Center(child: _PulsingPin()),
                  ],
                ),
              ),
              SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 300, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StaggerIn(
                        spacing: 14,
                        children: [
                          Text('Activez la localisation', style: WamiText.brandTitle.copyWith(color: c.ink)),
                          const _Benefit(icon: WamiIcons.compass, title: 'Les sorties autour de vous', text: 'Lieux, événements et amis près de vous'),
                          const _Benefit(icon: WamiIcons.pin, title: 'Une prise en charge précise', text: 'Le chauffeur vous trouve du premier coup'),
                          const _Benefit(icon: WamiIcons.lock, title: 'Jamais montrée aux autres', text: 'Vos publications n’affichent pas votre position'),
                        ],
                      ),
                      const Spacer(),
                      WamiButton(label: 'Autoriser pendant l’utilisation', loading: s.busy, onPressed: context.read<LocationCubit>().locate),
                      const SizedBox(height: 8),
                      WamiButton.secondary(label: 'Choisir ma ville à la main', onPressed: s.busy ? null : () => _pickCity(context)),
                    ],
                  ),
                ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.title, required this.text});
  final String icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(13)),
          child: Center(child: WamiIcon(icon, size: 20, color: c.ink)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
              Text(text, style: WamiText.footnote.copyWith(color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulsingPin extends StatefulWidget {
  const _PulsingPin();
  @override
  State<_PulsingPin> createState() => _PulsingPinState();
}

class _PulsingPinState extends State<_PulsingPin> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.reduceMotion && !_ctrl.isAnimating) _ctrl.repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final v = _ctrl.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 84 + 60 * v,
              height: 84 + 60 * v,
              decoration: BoxDecoration(shape: BoxShape.circle, color: WamiColors.accent.withValues(alpha: 0.28 * (1 - v))),
            ),
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: WamiColors.accent),
              child: const Center(child: WamiIcon(WamiIcons.pin, size: 40, strokeWidth: 2, color: WamiColors.nuit)),
            ),
          ],
        );
      },
    );
  }
}
