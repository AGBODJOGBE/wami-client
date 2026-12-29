import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/dialogs.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';

class _Notif {
  const _Notif(this.who, this.text, this.when, this.route, {this.icon, this.unread = false, this.action});
  final Person? who;
  final String text;
  final String when;
  final String route;
  final String? icon;
  final bool unread;

  /// Bouton à droite (Voir, Billet, Suivre) ; null = toute la ligne ouvre [route].
  final String? action;
}

/// 2.5 Notifications, groupées par période, avec l'action utile sur la ligne. Données de démonstration
/// (l'API servira la liste ; les envois passent par le fournisseur push).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const _today = [
    _Notif(Demo.kevin, 'Kevin t’invite à Ganvié dimanche 9 h', 'il y a 12 min', '/invitation/g1', unread: true, action: 'Voir'),
    _Notif(null, 'WeLovEya 2026 commence dans 2 h. Ton billet est prêt.', 'il y a 40 min', '/billet/weloveeya-2026', icon: WamiIcons.ticket, unread: true, action: 'Billet'),
    _Notif(Demo.sena, 'Sena et 12 autres ont aimé ta sortie à Fidjrossè', 'il y a 2 h', '/publication/p2'),
    _Notif(null, 'Course terminée avec Romuald. Note-le.', 'il y a 3 h', '/activites', icon: WamiIcons.moto, action: 'Noter'),
  ];
  static const _week = [
    _Notif(null, 'Saveurs du Littoral a publié : concert live vendredi', 'mer.', '/lieu/saveurs', icon: WamiIcons.food),
    _Notif(Demo.joel, 'Joël a commencé à te suivre', 'mar.', '/u/joel', action: 'Suivre'),
    _Notif(null, 'Ton lieu proposé « Jardin de Ouando » a été accepté', 'ven.', '/lieu/ganvie', icon: WamiIcons.verified),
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
    return InkWell(
      onTap: () => context.push(n.route),
      child: Container(
        color: n.unread ? WamiColors.accent.withValues(alpha: context.isDark ? 0.08 : 0.06) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          n.who != null
              ? Avatar(n.who!, size: 46)
              : Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: 0.16), shape: BoxShape.circle),
                  child: Center(child: WamiIcon(n.icon ?? WamiIcons.bell, size: 22, color: WamiColors.orange)),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.text, style: TextStyle(fontSize: 14.5, height: 1.3, fontWeight: n.unread ? FontWeight.w700 : FontWeight.w500, color: c.ink)),
              const SizedBox(height: 2),
              Text(n.when, style: TextStyle(color: c.muted, fontSize: 12.5)),
            ]),
          ),
          if (n.action != null) ...[
            const SizedBox(width: 10),
            n.action == 'Suivre'
                ? FilledButton(
                    onPressed: () => showWamiToast(context, 'Tu suis maintenant ${n.who?.name.split(' ').first ?? ''}'),
                    style: FilledButton.styleFrom(backgroundColor: WamiColors.nuit, foregroundColor: Colors.white, shape: const StadiumBorder(), minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 14)),
                    child: Text(n.action!, style: const TextStyle(fontWeight: FontWeight.w700)),
                  )
                : OutlinedButton(
                    onPressed: () => context.push(n.route),
                    style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 36), side: BorderSide(color: c.line), padding: const EdgeInsets.symmetric(horizontal: 14)),
                    child: Text(n.action!, style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
                  ),
          ] else if (n.unread)
            Container(width: 9, height: 9, decoration: const BoxDecoration(color: WamiColors.accent, shape: BoxShape.circle)),
        ]),
      ),
    );
  }
}
