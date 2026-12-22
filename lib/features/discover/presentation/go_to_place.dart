import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/require_account.dart';

/// « Y aller » depuis n'importe quel contenu : connexion si besoin (RG-61),
/// puis écran de commande de la course vers ce lieu.
Future<void> goToPlace(BuildContext context, String placeId, {String? returnTo}) async {
  final here = returnTo ?? GoRouterState.of(context).uri.toString();
  if (!await requireAccount(context, returnTo: here)) return;
  if (context.mounted) await context.push('/y-aller/$placeId');
}
