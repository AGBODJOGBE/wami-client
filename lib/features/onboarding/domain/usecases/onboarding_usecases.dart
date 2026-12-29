import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/onboarding_entities.dart';
import '../repositories/onboarding_repositories.dart';

class RequestCode {
  const RequestCode(this._repo);
  final AuthRepository _repo;

  Future<Result<OtpTicket>> call(String rawPhone) async {
    final phone = PhoneNumber.tryParse(rawPhone);
    if (phone == null) return const Err(ValidationFailure('Entre un numéro à 10 chiffres commençant par 01.'));
    return _repo.requestCode(phone);
  }
}

class VerifyCode {
  const VerifyCode(this._repo);
  final AuthRepository _repo;

  Future<Result<AuthResult>> call(OtpTicket ticket, String code) {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return Future.value(const Err(ValidationFailure('Le code contient 6 chiffres.')));
    }
    return _repo.verifyCode(ticket, code);
  }
}

class CompleteProfile {
  const CompleteProfile(this._repo);
  final ProfileRepository _repo;

  /// RG-01 : réservé aux 18 ans et plus au lancement, par déclaration cochée.
  Future<Result<void>> call({required String firstName, String lastName = '', String? handle, required bool isAdult, required bool acceptsTerms}) {
    final name = firstName.trim();
    if (name.length < 2) return Future.value(const Err(ValidationFailure('Entre ton prénom.')));
    if (!isAdult) return Future.value(const Err(ValidationFailure('WAMI est réservé aux 18 ans et plus.')));
    if (!acceptsTerms) return Future.value(const Err(ValidationFailure('Accepte les conditions pour continuer.')));
    return _repo.completeProfile(firstName: name, lastName: lastName.trim(), handle: handle, isAdult: true, termsVersion: currentTermsVersion);
  }
}

class SaveMoods {
  const SaveMoods(this._repo);
  final ProfileRepository _repo;
  static const minimum = 3;

  Future<Result<void>> call(List<String> ids) {
    if (ids.length < minimum) return Future.value(const Err(ValidationFailure('Choisis au moins 3 envies.')));
    return _repo.saveMoods(ids);
  }
}
