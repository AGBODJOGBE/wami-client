import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/dialogs.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../../domain/entities/onboarding_entities.dart';
import '../widgets/onboarding_scaffold.dart';
import 'location_cubit.dart';

/// 1.6 Autorisations : deux demandes expliquées AVANT celles du système —
/// la position (pendant l'utilisation seulement) et les notifications.
/// On peut tout refuser : la ville par défaut est Cotonou.
class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  bool _notifications = false;
  bool _leaving = false;

  City get _defaultCity {
    final cities = context.read<LocationCubit>().cities;
    return cities.firstWhere((c) => c.id == 'cotonou', orElse: () => cities.first);
  }

  Future<void> _finish(LocationState s) async {
    setState(() => _leaving = true);
    if (s.city == null) {
      await context.read<LocationCubit>().choose(_defaultCity);
    } else {
      _go();
    }
  }

  void _go() {
    WamiHaptics.success(context);
    context.go('/fil');
  }

  Future<void> _pickCity() async {
    final cubit = context.read<LocationCubit>();
    final city = await showWamiActionSheet<City>(
      context,
      title: 'Ta ville',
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
        if (s.city != null && _leaving) {
          _go();
        } else if (s.city != null) {
          showWamiToast(context, 'Position activée · ${s.city!.name}');
        } else if (s.error != null) {
          showWamiToast(context, s.error!);
        }
      },
      builder: (context, s) {
        final cubit = context.read<LocationCubit>();
        final city = s.city?.name ?? 'Cotonou';
        return OnboardingScaffold(
          step: 5,
          canPop: false,
          title: 'Deux autorisations, pour bien t’emmener',
          children: [
            _Permission(
              icon: WamiIcons.pin,
              title: 'Ta position',
              text: 'Pendant l’utilisation : pour le prix et le temps de trajet vers chaque lieu. Jamais montrée aux autres.',
              value: s.city != null,
              busy: s.busy && !_leaving,
              onChanged: (v) {
                if (v && s.city == null) cubit.locate();
              },
            ),
            const SizedBox(height: 10),
            _Permission(
              icon: WamiIcons.bell,
              title: 'Notifications',
              text: 'Ton chauffeur arrive, un ami t’invite, ton événement commence.',
              value: _notifications,
              // À brancher : firebase_messaging requestPermission() à l'activation.
              onChanged: (v) => setState(() => _notifications = v),
            ),
            const SizedBox(height: 14),
            Row(children: [
              WamiIcon(WamiIcons.gear, size: 14, color: c.muted),
              const SizedBox(width: 6),
              Expanded(child: Text('Tu peux tout changer dans Réglages.', style: WamiText.footnote.copyWith(color: c.muted))),
            ]),
            if (s.city == null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: s.busy ? null : _pickCity, child: Text('Choisir ma ville à la main', style: TextStyle(color: c.tint, fontWeight: FontWeight.w600))),
              ),
          ],
          bottom: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            WamiButton(label: 'Découvrir $city', loading: _leaving && s.busy, onPressed: s.busy ? null : () => _finish(s)),
            const SizedBox(height: 4),
            Center(child: WamiTextLink(label: 'Plus tard', onPressed: () => _finish(s))),
          ]),
        );
      },
    );
  }
}

class _Permission extends StatelessWidget {
  const _Permission({required this.icon, required this.title, required this.text, required this.value, required this.onChanged, this.busy = false});
  final String icon;
  final String title;
  final String text;
  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: value ? WamiColors.accent : c.line, width: value ? 1.5 : 0.5)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(14)),
            child: Center(child: WamiIcon(icon, size: 22, color: WamiColors.orange)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.ink)),
              const SizedBox(height: 2),
              Text(text, style: WamiText.footnote.copyWith(color: c.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          busy
              ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2.4)))
              : Switch.adaptive(value: value, activeTrackColor: WamiColors.orange, onChanged: onChanged),
        ]),
      ),
    );
  }
}
