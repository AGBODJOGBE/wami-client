import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../domain/entities/onboarding_entities.dart';
import '../widgets/onboarding_scaffold.dart';
import 'moods_cubit.dart';

/// 1.5 Envies : au moins 3 (RG-70). Le Fil s'adapte ; on peut changer plus tard.
class MoodsPage extends StatelessWidget {
  const MoodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MoodsCubit, MoodsState>(
      listenWhen: (a, b) => a.done != b.done,
      listener: (context, s) {
        if (s.done) context.go('/autorisations');
      },
      builder: (context, s) {
        final cubit = context.read<MoodsCubit>();
        return OnboardingScaffold(
          step: 4,
          canPop: false,
          title: 'Qu’est-ce qui te fait sortir ?',
          subtitle: const Text('Choisis au moins 3 envies. Ton fil s’adapte, et tu peux changer plus tard.'),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: [
                for (final m in s.all)
                  _MoodTile(mood: m, selected: s.selected.contains(m.id), onTap: () {
                    WamiHaptics.tap(context);
                    cubit.toggle(m.id);
                  }),
              ],
            ),
            const SizedBox(height: 22),
            _FriendsRow(value: s.findFriends, onChanged: (_) => cubit.toggleFriends()),
            if (s.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
              ),
          ],
          bottom: WamiButton(
            label: s.ready ? 'Continuer · ${s.selected.length} envies' : 'Encore ${s.missing} à choisir',
            loading: s.saving,
            onPressed: s.ready ? cubit.submit : null,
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
      excludeSemantics: true,
      child: Material(
        color: selected ? WamiColors.nuit : c.card,
        shape: StadiumBorder(side: BorderSide(color: selected ? WamiColors.nuit : c.line, width: 1.2)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.fromLTRB(selected ? 12 : 16, 11, 16, 11),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (selected) ...[
                const WamiIcon(WamiIcons.check, size: 14, strokeWidth: 3, color: WamiColors.accent),
                const SizedBox(width: 6),
              ] else ...[
                Container(width: 10, height: 10, decoration: BoxDecoration(color: mood.color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
              ],
              Text(mood.label, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : c.ink)),
            ]),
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
                  Text('Avec tes contacts, si tu le souhaites', style: WamiText.footnote.copyWith(color: c.muted)),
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
