import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../discover/presentation/go_to_place.dart';
import 'widgets/move_illustrations.dart';

/// 5.4 Partir (onglet central) : carte autour de soi, puis un panneau
/// « Où vas-tu ? » avec la recherche, les raccourcis et les six façons de partir.
class MovePage extends StatelessWidget {
  const MovePage({super.key});

  static const _modes = [
    (MoveArt.moto, 'En ville', 'Moto, auto', '/recherche'),
    (MoveArt.bus, 'Entre villes', 'Bus Bénin', '/bus'),
    (MoveArt.box, 'Colis', 'Dans l’heure', '/livraison'),
    (MoveArt.meal, 'Repas', 'Livré chez toi', '/repas'),
    (MoveArt.house, 'Logement', 'Hôtels, villas', '/hebergement'),
    (MoveArt.group, 'En groupe', 'Prix divisé', '/groupe'),
  ];

  static const _shortcuts = [
    // Lieu à ouvrir (id du catalogue) ; null = recherche d'adresse.
    (WamiIcons.home, 'Maison', null),
    (WamiIcons.work, 'Bureau', null),
    (WamiIcons.pin, 'Fidjrossè', 'fidjrosse'),
    (WamiIcons.pin, 'Haie Vive', 'saveurs'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final dark = context.isDark;
    final ink = dark ? c.ink : WamiColors.nuit;
    final tile = dark ? c.bg2 : const Color(0xFFF5F2ED);
    final screen = MediaQuery.sizeOf(context);
    final sheetTop = screen.height * 0.35;
    final mapHeight = sheetTop + 40;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: mapHeight,
              child: CityMap(children: [
                MapMarker(at: Offset(.49, sheetTop * .67 / mapHeight), child: const MeDot()),
              ]),
            ),
            Positioned(
              top: sheetTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -2))],
                ),
                child: ListView(
                  padding: EdgeInsets.only(top: 10, bottom: 120 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    Center(
                      child: Container(width: 40, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2))),
                    ),
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Semantics(
                        header: true,
                        child: Text('Où vas-tu ?', style: WamiText.brandTitle.copyWith(fontSize: 25, fontWeight: FontWeight.w800, color: ink)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _SearchField(ink: ink),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _shortcuts.length,
                        separatorBuilder: (context, i) => const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final (icon, label, placeId) = _shortcuts[i];
                          return _Shortcut(
                            icon: icon,
                            label: label,
                            ink: ink,
                            onTap: () => placeId == null
                                ? context.push('/recherche')
                                : goToPlace(context, placeId, returnTo: '/partir'),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 119 / 102,
                        children: [
                          for (final (art, title, sub, path) in _modes)
                            _ModeCard(art: art, title: title, subtitle: sub, ink: ink, color: tile, onTap: () => context.push(path)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.ink});
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      label: 'Rechercher une adresse, un lieu, une ville',
      excludeSemantics: true,
      child: Material(
        color: c.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: WamiColors.orange, width: 1.6),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/recherche'),
          child: SizedBox(
            height: 55,
            child: Row(
              children: [
                const SizedBox(width: 16),
                WamiIcon(WamiIcons.search, size: 21, color: ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Une adresse, un lieu, une ville',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.ink, required this.onTap});
  final String icon;
  final String label;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Material(
      color: c.bg,
      shape: StadiumBorder(side: BorderSide(color: c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WamiIcon(icon, size: 17, color: ink),
              const SizedBox(width: 7),
              Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.art, required this.title, required this.subtitle, required this.ink, required this.color, required this.onTap});
  final MoveArt art;
  final String title;
  final String subtitle;
  final Color ink;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MoveIllustration(art, size: 40),
                const Spacer(),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: c.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
