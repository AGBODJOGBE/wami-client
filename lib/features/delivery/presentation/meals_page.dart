import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/delivery.dart';

/// 7.1 Repas : adresse de livraison, offre du soir, catégories, commander à
/// nouveau, codes promo, restaurants et plats populaires.
class MealsPage extends StatefulWidget {
  const MealsPage({super.key});

  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> {
  List<Restaurant>? _restaurants;
  String _address = 'Maison · Fidjrossè, rue 12.345';
  String? _category;
  final Set<String> _codes = {};

  // À valider : catégories servies par l'API selon les restaurants ouverts.
  static const _categories = ['Riz et sauces', 'Braisé', 'Pizza', 'Burgers', 'Jus frais'];

  @override
  void initState() {
    super.initState();
    GetIt.I<DeliveryRepository>().restaurants().then((r) {
      if (mounted) setState(() => _restaurants = r.valueOrNull ?? const []);
    });
  }

  Future<void> _chooseAddress() async {
    final a = await showWamiActionSheet<String>(context, title: 'Livrer à', actions: const [
      WamiDialogAction(label: 'Maison · Fidjrossè, rue 12.345', value: 'Maison · Fidjrossè, rue 12.345'),
      WamiDialogAction(label: 'Travail · Ganhi, immeuble Kora', value: 'Travail · Ganhi, immeuble Kora'),
      WamiDialogAction(label: 'Ma position actuelle', value: 'Ma position actuelle'),
    ]);
    if (a != null) setState(() => _address = a);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final list = _restaurants;
    final popular = [
      for (final r in list ?? const <Restaurant>[])
        for (final m in r.menu.take(2)) (r, m),
    ];
    return WamiPage(
      title: 'Repas',
      body: ListView(
        children: [
          InkWell(
            onTap: _chooseAddress,
            child: Row(children: [
              const WamiIcon(WamiIcons.pin, size: 18, color: WamiColors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Livrer à', style: TextStyle(fontSize: 12, color: c.muted)),
                  Text(_address, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                ]),
              ),
              WamiIcon(WamiIcons.chev, size: 14, color: c.muted),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: WamiColors.nuit, borderRadius: BorderRadius.circular(22)),
            child: const Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Ce soir seulement', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFFFB273))),
                  SizedBox(height: 2),
                  Text('Livraison offerte', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                  SizedBox(height: 2),
                  Text('Dès 5 000 F de commande, partout à Cotonou', style: TextStyle(fontSize: 12.5, color: Colors.white)),
                ]),
              ),
              WamiIcon(WamiIcons.moto, size: 44, color: WamiColors.accent),
            ]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final cat in _categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    showCheckmark: false,
                    onSelected: (v) => setState(() => _category = v ? cat : null),
                    shape: const StadiumBorder(),
                    selectedColor: WamiColors.nuit,
                    labelStyle: TextStyle(fontWeight: FontWeight.w700, color: _category == cat ? Colors.white : c.ink),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          if (list != null && list.isNotEmpty) ...[
            const SectionTitle('Commander à nouveau'),
            for (final (r, m) in popular.take(2))
              _DishRow(name: m.name, detail: '${r.name} · hier', price: m.price, onTap: () => context.push('/menu/${r.id}')),
            const SizedBox(height: 14),
          ],
          const SectionTitle('Offres pour toi'),
          Row(children: [
            Expanded(child: _Offer(title: '−30 %', detail: 'Sur toute ta commande', code: 'WAMI30', applied: _codes.contains('WAMI30'), onApply: () => setState(() => _codes.add('WAMI30')))),
            const SizedBox(width: 8),
            Expanded(child: _Offer(title: 'Livraison offerte', detail: 'Frais de livraison', code: 'LIVRAISON0', applied: _codes.contains('LIVRAISON0'), onApply: () => setState(() => _codes.add('LIVRAISON0')))),
          ]),
          const SizedBox(height: 16),
          const SectionTitle('Restaurants'),
          if (list == null) const Loading() else if (list.isEmpty) const EmptyState(text: 'Aucun restaurant ne livre ici pour l’instant.'),
          for (final r in list ?? const <Restaurant>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WamiCard(
                padding: EdgeInsets.zero,
                onTap: () => context.push('/menu/${r.id}'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(height: 120, child: SceneImage(r.scene)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(r.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: c.ink)),
                          Text('${r.cuisine} · ${Fmt.minutes(r.minutes)}', style: TextStyle(fontSize: 13, color: c.muted)),
                        ]),
                      ),
                      Tag(_codes.contains('LIVRAISON0') ? 'Livraison offerte' : 'Livraison ${Fmt.fcfa(r.fee)}'),
                    ]),
                  ),
                ]),
              ),
            ),
          if (popular.isNotEmpty) ...[
            const SizedBox(height: 6),
            const SectionTitle('Populaire ce soir'),
            for (final (r, m) in popular.skip(1).take(3))
              _DishRow(name: m.name, detail: '${Fmt.fcfa(m.price)} · ${Fmt.minutes(r.minutes)}', price: null, onTap: () => context.push('/menu/${r.id}')),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({required this.name, required this.detail, required this.price, required this.onTap});
  final String name;
  final String detail;
  final int? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(14)),
        child: const Center(child: WamiIcon(WamiIcons.food, color: WamiColors.orange)),
      ),
      title: Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
      subtitle: Text(detail),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (price != null) Text(Fmt.fcfa(price!), style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(color: WamiColors.accent, shape: BoxShape.circle),
          child: const Center(child: WamiIcon(WamiIcons.plus, size: 16, strokeWidth: 2.4, color: WamiColors.nuit)),
        ),
      ]),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({required this.title, required this.detail, required this.code, required this.applied, required this.onApply});
  final String title;
  final String detail;
  final String code;
  final bool applied;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: WamiColors.accent.withValues(alpha: context.isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WamiColors.accent.withValues(alpha: 0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(detail, style: TextStyle(fontSize: 12, color: c.muted)),
        Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: c.ink)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text(code, style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1, color: c.ink))),
          TextButton(
            onPressed: applied ? null : onApply,
            style: TextButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: Text(applied ? 'Appliqué' : 'Appliquer', style: TextStyle(fontWeight: FontWeight.w800, color: applied ? c.muted : WamiColors.orange)),
          ),
        ]),
      ]),
    );
  }
}
