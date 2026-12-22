import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/stagger.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../domain/entities/onboarding_entities.dart';
import 'moods_cubit.dart';

/// 1.4 Envies : au moins 3 parmi 12. Le fil Découvrir s'adapte.
class MoodsPage extends StatelessWidget {
  const MoodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocConsumer<MoodsCubit, MoodsState>(
      listenWhen: (a, b) => a.done != b.done,
      listener: (context, s) {
        if (s.done) context.go('/localisation');
      },
      builder: (context, s) {
        final cubit = context.read<MoodsCubit>();
        return Scaffold(
          backgroundColor: c.bg,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                    children: [
                      StaggerIn(
                        children: [
                          Text('Qu’est-ce qui vous fait sortir ?', style: WamiText.brandTitle.copyWith(color: c.ink)),
                          const SizedBox(height: 8),
                          Text('Choisissez au moins 3 envies. Votre fil Découvrir s’adapte.', style: WamiText.callout.copyWith(color: c.muted)),
                          const SizedBox(height: 18),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.6,
                            children: [
                              for (final m in s.all)
                                _MoodTile(mood: m, selected: s.selected.contains(m.id), onTap: () {
                                  WamiHaptics.tap(context);
                                  cubit.toggle(m.id);
                                }),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _FriendsRow(value: s.findFriends, onChanged: (_) => cubit.toggleFriends()),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      if (s.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
                        ),
                      WamiButton(
                        label: s.ready ? 'Découvrir WAMI · ${s.selected.length} envies' : 'Encore ${s.missing} à choisir',
                        loading: s.saving,
                        onPressed: s.ready ? cubit.submit : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({required this.mood, required this.selected, required this.onTap});
  final Mood mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      selected: selected,
      label: mood.label,
      child: Material(
        color: selected ? WamiColors.orange.withValues(alpha: context.isDark ? 0.22 : 0.1) : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? WamiColors.accent : c.line, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: mood.color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 10),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(mood.label, maxLines: 2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.ink)),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? WamiColors.orange : Colors.transparent,
                    border: Border.all(color: selected ? WamiColors.orange : c.line, width: 2),
                  ),
                  child: selected ? const Center(child: WamiIcon(WamiIcons.check, size: 13, strokeWidth: 3, color: Colors.white)) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendsRow extends StatelessWidget {
  const _FriendsRow({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(12)),
              child: Center(child: WamiIcon(WamiIcons.users, size: 20, color: c.ink)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Retrouver mes amis', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
                  Text('Via vos contacts, si vous le souhaitez', style: WamiText.footnote.copyWith(color: c.muted)),
                ],
              ),
            ),
            // Interrupteur du système : iOS ou Material selon la plateforme.
            Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: WamiColors.orange),
          ],
        ),
      ),
    );
  }
}
