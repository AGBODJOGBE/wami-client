import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'session_cubit.dart';

/// RG-61 : sans compte on peut tout regarder ; une action (Y aller, aimer,
/// commenter, publier, réserver, payer) demande d'abord la connexion par numéro.
///
/// Renvoie `true` si l'utilisateur est connecté (déjà, ou après la connexion).
/// [returnTo] : écran où revenir une fois connecté, pour reprendre l'action.
Future<bool> requireAccount(BuildContext context, {required String returnTo}) async {
  final session = context.read<SessionCubit>();
  if (session.state.isSignedIn) return true;
  await context.push<void>('/connexion', extra: returnTo);
  return session.state.isSignedIn;
}
