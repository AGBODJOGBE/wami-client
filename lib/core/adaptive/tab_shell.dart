import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:go_router/go_router.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';
import '../widgets/wami_icon.dart';
import 'glass.dart';
import 'haptics.dart';

class WamiTab {
  const WamiTab(this.label, this.icon);
  final String label;
  final String icon;
}

/// Coquille v4 : Fil, Lieux, bouton central « Partir », Activités, Moi.
///
/// La barre flotte au-dessus du contenu (capsule) et se réduit quand on fait
/// défiler vers le bas : il ne reste que l'onglet actif et Partir, comme
/// `tabBarMinimizeBehavior` d'iOS 26. Elle revient dès qu'on remonte.
/// En verre sur iPhone, opaque sur Android (voir [WamiGlass]).
class WamiTabShell extends StatefulWidget {
  const WamiTabShell({super.key, required this.shell, required this.onMove});

  final StatefulNavigationShell shell;

  /// Bouton central orange « Partir » (en ville, entre villes, colis, repas,
  /// logement, en groupe).
  final VoidCallback onMove;

  /// Les deux premiers onglets sont à gauche de Partir, les deux autres à droite.
  static const tabs = [
    WamiTab('Fil', WamiIcons.home),
    WamiTab('Lieux', WamiIcons.map),
    WamiTab('Activités', WamiIcons.ticket),
    WamiTab('Moi', WamiIcons.user),
  ];

  /// Branche de l'onglet central « Partir » (après les quatre onglets).
  static const moveBranch = 4;

  @override
  State<WamiTabShell> createState() => _WamiTabShellState();
}

class _WamiTabShellState extends State<WamiTabShell> {
  bool _minimized = false;

  bool _onScroll(UserScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (widget.shell.currentIndex == WamiTabShell.moveBranch) return false;
    final down = n.direction == ScrollDirection.reverse;
    final up = n.direction == ScrollDirection.forward;
    final atTop = n.metrics.pixels <= n.metrics.minScrollExtent + 8;
    if (down && !_minimized && !atTop) setState(() => _minimized = true);
    if ((up || atTop) && _minimized) setState(() => _minimized = false);
    return false;
  }

  void _go(int index) {
    WamiHaptics.tap(context);
    if (_minimized) setState(() => _minimized = false);
    // Toucher l'onglet actif remonte à la racine de cet onglet.
    widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      extendBody: true,
      body: NotificationListener<UserScrollNotification>(onNotification: _onScroll, child: widget.shell),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, bottom > 0 ? bottom : 14),
        child: _TabBar(
          current: widget.shell.currentIndex,
          minimized: _minimized,
          onSelect: _go,
          onExpand: () => setState(() => _minimized = false),
          onMove: widget.onMove,
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.minimized, required this.onSelect, required this.onExpand, required this.onMove});
  final int current;
  final bool minimized;
  final ValueChanged<int> onSelect;
  final VoidCallback onExpand;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final duration = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 280);
    // Sur Partir, aucun onglet n'est actif : la barre reste entière.
    final mini = minimized && current < WamiTabShell.tabs.length;
    final active = WamiTabShell.tabs[mini ? current : 0];

    Widget item(int i) => Expanded(child: _TabItem(tab: WamiTabShell.tabs[i], selected: i == current, onTap: () => onSelect(i)));

    final bar = mini
        ? Row(
            key: const ValueKey('mini'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: '${active.label}, afficher les onglets',
                child: GestureDetector(
                  onTap: onExpand,
                  child: SizedBox(
                    width: 62,
                    height: 56,
                    child: WamiGlass(child: Center(child: WamiIcon(active.icon, size: 24, color: c.tint))),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _MoveButton(onTap: onMove, size: 56),
            ],
          )
        : SizedBox(
            key: const ValueKey('full'),
            height: 66,
            child: WamiGlass(
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  item(0),
                  item(1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    // 68 px avec « Partir » : dépasse la barre vers le haut, comme sur la maquette.
                    child: SizedBox(
                      width: 68,
                      height: 56,
                      child: OverflowBox(
                        maxHeight: 68,
                        child: Transform.translate(offset: const Offset(0, -8), child: _MoveButton(onTap: onMove, size: 68, label: true)),
                      ),
                    ),
                  ),
                  item(2),
                  item(3),
                ],
              ),
            ),
          );

    // heightFactor : 1 → l'Align prend la hauteur de la barre, pas tout l'écran
    // (sinon, dans bottomNavigationBar, la barre se retrouve au milieu).
    return Align(
      heightFactor: 1,
      alignment: mini ? Alignment.centerLeft : Alignment.center,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(a), child: child)),
        child: bar,
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.selected, required this.onTap});
  final WamiTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final color = selected ? c.tint : c.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(color: selected ? c.glassFill : Colors.transparent, borderRadius: BorderRadius.circular(26)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WamiIcon(tab.icon, size: 24, color: color),
              const SizedBox(height: 2),
              ExcludeSemantics(
                child: Text(tab.label, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({required this.onTap, required this.size, this.label = false});
  final VoidCallback onTap;
  final double size;

  /// Écrit « Partir » sous la flèche.
  final bool label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Partir : en ville, entre villes, colis, repas, logement, en groupe',
      child: Material(
        color: WamiColors.accent,
        shape: const CircleBorder(),
        elevation: 6,
        shadowColor: WamiColors.orange.withValues(alpha: 0.5),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            WamiHaptics.confirm(context);
            onTap();
          },
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: label
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        WamiIcon(WamiIcons.go, size: 22, strokeWidth: 2.2, color: WamiColors.nuit),
                        SizedBox(height: 1),
                        Text('Partir', style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w800, color: WamiColors.nuit)),
                      ],
                    )
                  : const WamiIcon(WamiIcons.go, size: 26, strokeWidth: 2.2, color: WamiColors.nuit),
            ),
          ),
        ),
      ),
    );
  }
}
