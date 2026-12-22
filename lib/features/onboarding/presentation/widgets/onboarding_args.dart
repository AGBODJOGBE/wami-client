import '../../domain/entities/onboarding_entities.dart';

/// Passé d'écran en écran pendant la connexion.
///
/// [returnTo] non nul : connexion demandée au milieu d'une action (RG-61) ;
/// à la fin on revient à cet écran au lieu de continuer vers les envies.
class CodeArgs {
  const CodeArgs({required this.ticket, this.returnTo});
  final OtpTicket ticket;
  final String? returnTo;
}
