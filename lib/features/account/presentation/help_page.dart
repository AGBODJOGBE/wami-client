import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/data/fake_catalog.dart';

/// 10.6 Aide et sécurité : numéros d'urgence du Bénin, contacts de
/// confiance, signalement, support.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    const reports = [
      (WamiIcons.moto, 'Une course'),
      (WamiIcons.food, 'Une commande'),
      (WamiIcons.image, 'Une publication'),
      (WamiIcons.user, 'Une personne'),
    ];
    return WamiPage(
      title: 'Aide et sécurité',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF3A0F0B), borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                WamiIcon(WamiIcons.alert, size: 22, color: Colors.white),
                SizedBox(width: 10),
                Text('En cas d’urgence', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
              const SizedBox(height: 8),
              const Text(
                'Pendant une course, le bouton Urgence prévient tes contacts de confiance avec ta position et appelle les secours.',
                style: TextStyle(color: Colors.white, height: 1.35),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _Emergency('Police 117', '117', strong: true),
                _Emergency('Pompiers 118', '118'),
                _Emergency('112', '112'),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(width: 56, child: AvatarStack(const [Demo.kevin, Demo.sena], size: 32)),
            title: Text('Contacts de confiance', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
            subtitle: const Text('Kevin et Sena reçoivent ta position en cas d’alerte'),
            trailing: WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            onTap: () => context.push('/messages'),
          ),
          const SizedBox(height: 8),
          const SectionTitle('Signaler un problème'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
            children: [
              for (final (icon, label) in reports)
                WamiCard(
                  onTap: () => context.push('/signaler', extra: label.toLowerCase()),
                  child: Row(children: [
                    WamiIcon(icon, size: 24, color: WamiColors.orange),
                    const SizedBox(width: 10),
                    Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: c.ink))),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(12)),
              child: Center(child: WamiIcon(WamiIcons.msg, size: 20, color: c.ink)),
            ),
            title: Text('Écrire au support', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
            subtitle: const Text('Réponse en moins de 15 min, 7 j/7 (à valider)'),
            trailing: WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            onTap: () => context.push('/messages'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Emergency extends StatelessWidget {
  const _Emergency(this.label, this.number, {this.strong = false});
  final String label;
  final String number;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => callNumber(context, number),
      style: FilledButton.styleFrom(
        backgroundColor: strong ? const Color(0xFFFF6B5B) : Colors.white.withValues(alpha: 0.14),
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 42),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}
