import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';

class _Notif {
  const _Notif(this.who, this.text, this.when, this.route, {this.icon, this.unread = false});
  final Person? who;
  final String text;
  final String when;
  final String route;
  final String? icon;
  final bool unread;
}

/// 3.3 Notifications, groupées par période. Données de démonstration
/// (l'API servira la liste ; les envois passent par le fournisseur push).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const _today = [
    _Notif(Demo.kevin, 'Kevin vous invite à une sortie à Ganvié samedi.', 'il y a 12 min', '/invitation/g1', unread: true),
    _Notif(null, 'WeLovEya 2026 commence vendredi. Vos amis y vont : 3.', 'il y a 1 h', '/evenement/weloveeya-2026', icon: WamiIcons.ticket, unread: true),
    _Notif(Demo.joel, 'Joël aime votre publication à la plage de Fidjrossè.', 'il y a 3 h', '/publication/p2'),
  ];
  static const _week = [
    _Notif(Demo.aicha, 'Aïcha a commencé à vous suivre.', 'lundi', '/u/aicha'),
    _Notif(null, 'Votre course du 20 déc. : merci d’avoir noté Romuald.', 'samedi', '/activites', icon: WamiIcons.moto),
    _Notif(null, 'Votre lieu proposé « Jardin de Ouando » a été accepté.', 'vendredi', '/lieu/ganvie', icon: WamiIcons.verified),
  ];

  @override
  Widget build(BuildContext context) {
    return WamiPage(
      title: 'Notifications',
      padBody: false,
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 0), child: SectionTitle('Aujourd’hui')),
          for (final n in _today) _Tile(n),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: SectionTitle('Cette semaine')),
          for (final n in _week) _Tile(n),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.n);
  final _Notif n;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: n.who != null
          ? Avatar(n.who!, size: 44)
          : Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: WamiColors.orange.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Center(child: WamiIcon(n.icon ?? WamiIcons.bell, size: 22, color: WamiColors.orange)),
            ),
      title: Text(n.text, style: TextStyle(fontSize: 15, fontWeight: n.unread ? FontWeight.w600 : FontWeight.w400, color: c.ink)),
      subtitle: Text(n.when, style: TextStyle(color: c.muted, fontSize: 13)),
      trailing: n.unread ? Container(width: 9, height: 9, decoration: const BoxDecoration(color: WamiColors.accent, shape: BoxShape.circle)) : null,
      onTap: () => context.push(n.route),
    );
  }
}
