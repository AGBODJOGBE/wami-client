import '../../../../core/utils/result.dart';
import '../entities/onboarding_entities.dart';

abstract interface class AuthRepository {
  /// `POST /auth/otp/request` — envoie un code à 6 chiffres par SMS.
  Future<Result<OtpTicket>> requestCode(PhoneNumber phone);

  /// `POST /auth/otp/verify` — vérifie le code ; ouvre la session si juste.
  Future<Result<AuthResult>> verifyCode(OtpTicket ticket, String code);
}

abstract interface class ProfileRepository {
  /// `PATCH /me` — prénom, nom, pseudo public, déclaration 18 ans et plus,
  /// version des conditions acceptée.
  Future<Result<void>> completeProfile({required String firstName, String lastName = '', String? handle, required bool isAdult, required String termsVersion});

  /// Les 12 envies proposées.
  Future<Result<List<Mood>>> moods();

  /// `PATCH /me` — envies choisies (au moins 3).
  Future<Result<void>> saveMoods(List<String> moodIds);

  /// `PATCH /me` — ville principale.
  Future<Result<void>> saveCity(City city);

  /// Villes proposées quand on choisit à la main.
  List<City> cities();
}

/// Position de l'utilisateur, pendant l'utilisation seulement.
abstract interface class LocationRepository {
  /// Demande la permission puis renvoie la ville la plus proche.
  Future<Result<City>> locateCity();
}
