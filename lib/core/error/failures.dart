import 'package:equatable/equatable.dart';

/// Erreurs vues par les couches *domain* et *presentation*.
/// Chaque échec porte un message prêt à afficher, en français.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Le service est momentanément indisponible.']);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Pas de connexion internet. Vérifiez votre réseau.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class InsufficientFundsFailure extends Failure {
  const InsufficientFundsFailure([super.message = 'Solde insuffisant. Rechargez votre portefeuille.']);
}

final class UnavailableFailure extends Failure {
  const UnavailableFailure([super.message = 'Ce choix n’est plus disponible.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Une erreur inattendue est survenue.']);
}

/// Code SMS refusé. [attemptsLeft] = essais restants avant blocage temporaire.
final class InvalidCodeFailure extends Failure {
  const InvalidCodeFailure(this.attemptsLeft)
      : super(attemptsLeft > 1
            ? 'Code incorrect. Il vous reste $attemptsLeft essais.'
            : attemptsLeft == 1
                ? 'Code incorrect. Il vous reste 1 essai.'
                : 'Trop d’essais. Réessayez dans 15 minutes.');
  final int attemptsLeft;

  @override
  List<Object?> get props => [message, attemptsLeft];
}

/// Numéro suspendu par la modération.
final class SuspendedFailure extends Failure {
  const SuspendedFailure([super.message = 'Ce numéro est suspendu. Contactez le support WAMI.']);
}

/// Permission refusée par l'utilisateur (position, photos…).
final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}
