import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/buttons.dart';
import '../../../../core/adaptive/dialogs.dart';
import '../../../../core/adaptive/haptics.dart';
import '../../../../core/session/session_cubit.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/wami_colors.dart';
import '../../../../core/theme/wami_text.dart';
import '../../../../core/widgets/wami_field.dart';
import '../../../../core/widgets/wami_icon.dart';
import '../widgets/onboarding_scaffold.dart';
import 'consent_cubit.dart';

/// 1.4 Identité (nouveau numéro) : photo facultative, prénom, nom, pseudo
/// public. Le numéro n'est jamais montré aux autres.
class IdentityPage extends StatefulWidget {
  const IdentityPage({super.key, this.returnTo});
  final String? returnTo;

  @override
  State<IdentityPage> createState() => _IdentityPageState();
}

class _IdentityPageState extends State<IdentityPage> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _handle = TextEditingController();
  bool _photo = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _handle.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    // À brancher : image_picker (appareil photo ou galerie), puis envoi signé.
    final choice = await showWamiActionSheet<bool>(context, title: 'Photo de profil', actions: const [
      WamiDialogAction(label: 'Prendre une photo', value: true),
      WamiDialogAction(label: 'Choisir dans la galerie', value: true),
    ]);
    if (choice == true && mounted) setState(() => _photo = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return BlocConsumer<ConsentCubit, ConsentState>(
      listenWhen: (a, b) => a.done != b.done,
      listener: (context, s) {
        if (!s.done) return;
        WamiHaptics.success(context);
        context.read<SessionCubit>().updateFirstName(s.firstName.trim());
        // Connexion au milieu d'une action : on y retourne. Sinon : envies.
        context.go(widget.returnTo ?? '/envies');
      },
      builder: (context, s) {
        final cubit = context.read<ConsentCubit>();
        final typed = s.handle.trim().isNotEmpty;
        final (status, color) = !s.handleValid
            ? ('3 caractères minimum', c.muted)
            : s.handleFree
                ? ('Libre', const Color(0xFF1B6E45))
                : ('Déjà pris', Theme.of(context).colorScheme.error);
        return OnboardingScaffold(
          step: 3,
          // Le numéro est déjà vérifié : pas de retour au code.
          canPop: false,
          title: 'Comment on t’appelle ?',
          children: [
            Semantics(
              button: true,
              label: _photo ? 'Photo ajoutée, changer' : 'Ajouter une photo',
              excludeSemantics: true,
              child: InkWell(
                onTap: _pickPhoto,
                borderRadius: BorderRadius.circular(20),
                child: Row(children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _photo ? WamiColors.accent : c.bg2,
                      border: Border.all(color: _photo ? WamiColors.orange : c.line, width: 2),
                    ),
                    child: Center(
                      child: _photo
                          ? Text(s.firstName.isEmpty ? '?' : s.firstName.trim()[0].toUpperCase(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: WamiColors.nuit))
                          : WamiIcon(WamiIcons.camera, size: 26, color: c.ink),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_photo ? 'Photo ajoutée' : 'Ajouter une photo', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                      Text('Les gens te reconnaissent plus vite dans une sortie de groupe.', style: WamiText.footnote.copyWith(color: c.muted)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: WamiField(
                  controller: _first,
                  autofocus: true,
                  semanticLabel: 'Prénom',
                  hint: 'Prénom',
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.givenName],
                  textInputAction: TextInputAction.next,
                  onChanged: cubit.nameChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: WamiField(
                  controller: _last,
                  semanticLabel: 'Nom',
                  hint: 'Nom',
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.familyName],
                  textInputAction: TextInputAction.next,
                  onChanged: cubit.lastNameChanged,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            WamiField(
              controller: _handle,
              semanticLabel: 'Pseudo public',
              prefix: Text('@', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
              hint: s.firstName.trim().length >= 2 ? s.effectiveHandle : 'pseudo',
              textInputAction: TextInputAction.done,
              onChanged: cubit.handleChanged,
              onSubmitted: (_) => cubit.submit(),
            ),
            const SizedBox(height: 8),
            Row(children: [
              if (typed || s.firstName.trim().length >= 2) ...[
                Text(status, style: WamiText.footnote.copyWith(color: color, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text('Ton pseudo est public. Ton numéro, jamais.', style: WamiText.footnote.copyWith(color: c.muted))),
            ]),
            if (s.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(s.error!, style: WamiText.footnote.copyWith(color: Theme.of(context).colorScheme.error)),
              ),
          ],
          bottom: WamiButton(label: 'Continuer', loading: s.saving, onPressed: s.canContinue ? cubit.submit : null),
        );
      },
    );
  }
}
