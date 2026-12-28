import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/bar_action.dart';
import '../../../core/adaptive/large_title_page.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../domain/activity.dart';
import 'activities_cubit.dart';

/// 10.1 Mes activités (onglet) : tout ce qui a été commandé ou réservé, en
/// cours d'abord. Chaque carte a un ruban d'état, son étape et deux repères.
class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key});

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocBuilder<ActivitiesCubit, ActivitiesState>(
      builder: (context, s) {
        final cubit = context.read<ActivitiesCubit>();
        final list = s.visible;
        return Scaffold(
          backgroundColor: c.bg,
          body: WamiLargeTitlePage(
            title: 'Mes activités',
            actions: [
              WamiBarAction(icon: WamiIcons.wallet, label: 'Portefeuille', onTap: () => context.push('/portefeuille')),
            ],
            onRefresh: cubit.load,
            bottomInset: 120,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    controller: _search,
                    onChanged: cubit.search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une course, un billet…',
                      prefixIcon: Padding(padding: const EdgeInsets.all(14), child: WamiIcon(WamiIcons.search, size: 18, color: c.muted)),
                      filled: true,
                      fillColor: c.card,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: c.line)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: c.line)),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    children: [
                      for (final f in <ActivityStatus?>[null, ...ActivityStatus.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${f == null ? 'Tout' : _plural(f)}  ${s.count(f)}'),
                            selected: s.filter == f,
                            showCheckmark: false,
                            onSelected: (_) => cubit.setFilter(f),
                            shape: const StadiumBorder(),
                            side: BorderSide(color: s.filter == f ? WamiColors.nuit : c.line),
                            backgroundColor: c.card,
                            selectedColor: WamiColors.nuit,
                            labelStyle: TextStyle(fontWeight: FontWeight.w700, color: s.filter == f ? Colors.white : c.ink),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (s.loading && s.all.isEmpty)
                const SliverToBoxAdapter(child: Loading())
              else if (s.error != null)
                SliverToBoxAdapter(child: EmptyState(text: s.error!, action: 'Réessayer', onAction: cubit.load))
              else if (list.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    text: s.query.isEmpty ? 'Rien ici pour l’instant. Tes courses, commandes, billets et réservations apparaîtront ici.' : 'Aucune activité ne correspond à « ${s.query} ».',
                    action: 'Partir',
                    onAction: () => context.push('/partir'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _ActivityCard(activity: list[i]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _plural(ActivityStatus s) => switch (s) {
        ActivityStatus.ongoing => 'En cours',
        ActivityStatus.upcoming => 'À venir',
        ActivityStatus.done => 'Terminées',
      };
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity});
  final Activity activity;

  static String _icon(ActivityKind k) => switch (k) {
        ActivityKind.ride => WamiIcons.moto,
        ActivityKind.meal => WamiIcons.food,
        ActivityKind.parcel => WamiIcons.box,
        ActivityKind.bus => WamiIcons.bus,
        ActivityKind.stay => WamiIcons.bed,
        ActivityKind.group => WamiIcons.users,
        ActivityKind.event => WamiIcons.ticket,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final a = activity;
    final (ribbon, ribbonText) = switch (a.status) {
      ActivityStatus.ongoing => (WamiColors.accent, WamiColors.nuit),
      ActivityStatus.upcoming => (WamiColors.nuit, Colors.white),
      ActivityStatus.done => (const Color(0xFF1B6E45), Colors.white),
    };
    return Semantics(
      button: true,
      label: '${a.reference}, ${a.status.label}, ${a.subtitle}${a.eta == null ? '' : ', ${a.eta}'}',
      excludeSemantics: true,
      child: WamiCard(
        onTap: () => context.push(a.route, extra: a.extra),
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.only(right: 56),
                  child: Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(16)),
                      child: Center(child: WamiIcon(_icon(a.kind), size: 26, color: WamiColors.orange)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.reference, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.ink)),
                        Text(a.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: c.muted)),
                      ]),
                    ),
                  ]),
                ),
                if (a.step != null) ...[
                  const SizedBox(height: 14),
                  _Steps(step: a.step!, eta: a.eta ?? (a.status == ActivityStatus.upcoming ? 'Bientôt' : null)),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _Mark(label: a.from.$1, value: a.from.$2)),
                  const SizedBox(width: 10),
                  Expanded(child: _Mark(label: a.to.$1, value: a.to.$2)),
                ]),
              ]),
            ),
            // Ruban d'état en biais dans le coin.
            Positioned(
              top: 16,
              right: -34,
              child: Transform.rotate(
                angle: 0.66,
                child: Container(
                  width: 130,
                  height: 24,
                  color: ribbon,
                  alignment: Alignment.center,
                  child: Text(a.status.label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: ribbonText)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Quatre étapes : passées en orange, l'étape courante avec l'heure estimée.
class _Steps extends StatelessWidget {
  const _Steps({required this.step, this.eta});
  final int step;
  final String? eta;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Row(children: [
      for (var i = 0; i < Activity.steps; i++) ...[
        if (i > 0) const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(color: i < step ? WamiColors.accent : c.line, borderRadius: BorderRadius.circular(3)),
          ),
        ),
      ],
      if (eta != null) ...[
        const SizedBox(width: 10),
        WamiIcon(WamiIcons.clock, size: 14, color: c.ink),
        const SizedBox(width: 4),
        Text(eta!, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: c.ink)),
      ],
    ]);
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.ink)),
    ]);
  }
}
