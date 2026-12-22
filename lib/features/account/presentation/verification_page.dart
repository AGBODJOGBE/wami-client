import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';

/// 7.4 Vérification du profil (badge) : pièce d'identité, selfie, examen
/// humain (RG-04 : motif en cas de refus, 3 tentatives par mois au plus).
/// La pièce n'est jamais montrée aux autres utilisateurs.
class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  int _step = 0; // 0 pièce, 1 selfie, 2 en examen
  String? _doc;

  Future<void> _pickDoc() async {
    final d = await showWamiActionSheet<String>(context, title: 'Votre pièce', actions: const [
      WamiDialogAction(label: 'Carte d’identité (CNI ou CIP)', value: 'CNI'),
      WamiDialogAction(label: 'Passeport', value: 'Passeport'),
      WamiDialogAction(label: 'Permis de conduire', value: 'Permis'),
    ]);
    if (d == null || !mounted) return;
    // À brancher : appareil photo du système (cadre guidé recto/verso).
    WamiHaptics.tap(context);
    setState(() {
      _doc = d;
      _step = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final steps = [('Pièce d’identité', _doc ?? 'Photo recto et verso'), ('Selfie', 'Pour vérifier que c’est bien vous'), ('Examen', 'Par l’équipe WAMI, sous 48 h')];
    return WamiPage(
      title: 'Vérifier mon profil',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Text('Le badge vérifié rassure les personnes avec qui vous sortez.', style: WamiText.callout.copyWith(color: c.ink)),
          const SizedBox(height: 16),
          for (var i = 0; i < steps.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: i < _step ? WamiColors.orange : (i == _step ? WamiColors.accent.withValues(alpha: 0.2) : c.bg2),
                child: i < _step ? const WamiIcon(WamiIcons.check, color: Colors.white, size: 18, strokeWidth: 3) : Text('${i + 1}', style: TextStyle(color: c.ink, fontWeight: FontWeight.w700)),
              ),
              title: Text(steps[i].$1, style: TextStyle(fontWeight: i == _step ? FontWeight.w700 : FontWeight.w500)),
              subtitle: Text(steps[i].$2),
            ),
          const SizedBox(height: 12),
          WamiCard(
            child: Row(children: [
              const WamiIcon(WamiIcons.lock, color: WamiColors.orange),
              const SizedBox(width: 10),
              Expanded(child: Text('Votre pièce n’est jamais montrée aux autres. Elle est supprimée après l’examen.', style: TextStyle(color: c.ink, fontSize: 13.5))),
            ]),
          ),
          if (_step == 2) ...[
            const SizedBox(height: 16),
            const EmptyState(text: 'Merci ! Vous recevrez une notification dès que votre profil est vérifié.'),
          ],
          const SizedBox(height: 90),
        ],
      ),
      bottom: switch (_step) {
        0 => WamiButton(label: 'Photographier ma pièce', onPressed: _pickDoc),
        1 => WamiButton(label: 'Faire le selfie', onPressed: () {
            WamiHaptics.success(context);
            setState(() => _step = 2);
          }),
        _ => WamiButton.secondary(label: 'Retour au profil', onPressed: () => context.pop()),
      },
    );
  }
}
