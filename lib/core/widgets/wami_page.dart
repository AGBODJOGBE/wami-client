import 'package:flutter/material.dart';

import '../adaptive/back_button.dart';
import '../adaptive/bar_action.dart';
import '../theme/theme_context.dart';

/// Écran secondaire : barre du haut avec retour et titre (centré sur iPhone,
/// à gauche sur Android, comme le veut chaque système), contenu, et une
/// barre d'action collée en bas si besoin (prix + bouton).
class WamiPage extends StatelessWidget {
  const WamiPage({super.key, required this.title, required this.body, this.actions = const [], this.bottom, this.close = false, this.padBody = true});
  final String title;
  final Widget body;
  final List<WamiBarAction> actions;
  final Widget? bottom;

  /// Croix au lieu de flèche (fenêtre plein écran).
  final bool close;
  final bool padBody;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        leading: Padding(padding: const EdgeInsets.only(left: 6), child: Center(child: WamiBackButton(close: close))),
        leadingWidth: 60,
        title: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.ink)),
        actions: [for (final a in actions) Padding(padding: const EdgeInsets.only(right: 6), child: WamiRoundButton(action: a, size: 40))],
      ),
      body: padBody ? Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: body) : body,
      bottomNavigationBar: bottom == null ? null : BottomActionBar(child: bottom!),
    );
  }
}

/// Barre collée en bas (prix à gauche, bouton à droite), au-dessus de la
/// zone du geste système.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.bg, border: Border(top: BorderSide(color: c.line, width: 0.5))),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: child),
      ),
    );
  }
}
