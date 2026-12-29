import 'dart:ui' show Color;

import 'package:geolocator/geolocator.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/repository_guard.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/onboarding_entities.dart';
import '../../domain/repositories/onboarding_repositories.dart';
import '../datasources/auth_data_sources.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._source);
  final AuthDataSource _source;

  @override
  Future<Result<OtpTicket>> requestCode(PhoneNumber phone) => guard(() => _source.requestCode(phone));

  @override
  Future<Result<AuthResult>> verifyCode(OtpTicket ticket, String code) async {
    try {
      return Ok(await _source.verifyCode(ticket, code));
    } on BusinessRuleException catch (e) {
      if (e.code == 'invalid_code') return Err(InvalidCodeFailure(int.tryParse(e.message ?? '') ?? 0));
      return guard<AuthResult>(() => Future.error(e));
    } catch (e) {
      return guard<AuthResult>(() => Future.error(e));
    }
  }
}

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._source, this._store);
  final AuthDataSource _source;
  final KeyValueStore _store;

  @override
  Future<Result<void>> completeProfile({required String firstName, String lastName = '', String? handle, required bool isAdult, required String termsVersion}) {
    return guard(() => _source.updateMe({
          'first_name': firstName,
          if (lastName.isNotEmpty) 'last_name': lastName,
          if (handle != null) 'handle': handle,
          'is_adult': isAdult,
          'terms_version': termsVersion,
          'terms_accepted_at': DateTime.now().toUtc().toIso8601String(),
        }));
  }

  // À valider : liste servie par l'API quand elle existera (GET /moods).
  static const _moods = [
    Mood(id: 'plage', label: 'Plage', color: Color(0xFF4FB3C9)),
    Mood(id: 'maquis', label: 'Maquis', color: Color(0xFFE9A14B)),
    Mood(id: 'concerts', label: 'Concerts', color: Color(0xFF8F6BFF)),
    Mood(id: 'restaurants', label: 'Restaurants', color: Color(0xFFE24E1B)),
    Mood(id: 'nature', label: 'Nature', color: Color(0xFF5FAE6E)),
    Mood(id: 'culture', label: 'Culture et histoire', color: Color(0xFFC9A06A)),
    Mood(id: 'sport', label: 'Sport', color: Color(0xFF3D5AA8)),
    Mood(id: 'marches', label: 'Marchés', color: Color(0xFFF2B233)),
    Mood(id: 'famille', label: 'En famille', color: Color(0xFFFF8FA3)),
    Mood(id: 'soirees', label: 'Soirées', color: Color(0xFFC93C5B)),
    Mood(id: 'petit-budget', label: 'Petit budget', color: Color(0xFF1F7A4D)),
    Mood(id: 'week-end', label: 'Week-end hors ville', color: Color(0xFF2F7D6D)),
  ];

  @override
  Future<Result<List<Mood>>> moods() async => const Ok(_moods);

  @override
  Future<Result<void>> saveMoods(List<String> moodIds) async {
    final r = await guard(() => _source.updateMe({'moods': moodIds}));
    if (r.isOk) await _store.setStringList(StoreKeys.moods, moodIds);
    return r;
  }

  @override
  Future<Result<void>> saveCity(City city) async {
    final r = await guard(() => _source.updateMe({'city': city.id}));
    if (r.isOk) await _store.setString(StoreKeys.city, city.id);
    return r;
  }

  @override
  List<City> cities() => beninCities;
}

/// Villes proposées au lancement (à compléter avec la direction produit).
const beninCities = [
  City(id: 'cotonou', name: 'Cotonou', lat: 6.3703, lng: 2.3912),
  City(id: 'abomey-calavi', name: 'Abomey-Calavi', lat: 6.4485, lng: 2.3557),
  City(id: 'porto-novo', name: 'Porto-Novo', lat: 6.4969, lng: 2.6289),
  City(id: 'ouidah', name: 'Ouidah', lat: 6.3631, lng: 2.0851),
  City(id: 'parakou', name: 'Parakou', lat: 9.3372, lng: 2.6303),
];

/// Position pendant l'utilisation seulement. L'app client ne demande jamais
/// la position en arrière-plan (réservée à WAMI Pro).
class LocationRepositoryImpl implements LocationRepository {
  @override
  Future<Result<City>> locateCity() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Err(PermissionFailure('Activez la localisation du téléphone, ou choisissez votre ville.'));
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return const Err(PermissionFailure('Sans la localisation, choisissez votre ville à la main.'));
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
      );
      return Ok(nearestCity(pos.latitude, pos.longitude));
    } catch (_) {
      return const Err(PermissionFailure('Position introuvable. Choisissez votre ville.'));
    }
  }

  static City nearestCity(double lat, double lng) {
    double d(City c) => (c.lat - lat) * (c.lat - lat) + (c.lng - lng) * (c.lng - lng);
    return beninCities.reduce((a, b) => d(a) <= d(b) ? a : b);
  }
}

/// Version simulée (tests, développement sur simulateur sans position).
class FakeLocationRepository implements LocationRepository {
  @override
  Future<Result<City>> locateCity() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const Ok(City(id: 'cotonou', name: 'Cotonou', lat: 6.3703, lng: 2.3912));
  }
}
