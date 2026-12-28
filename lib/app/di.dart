import 'package:get_it/get_it.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/network/auth_interceptor.dart';
import '../core/session/session_cubit.dart';
import '../core/storage/key_value_store.dart';
import '../core/storage/secure_store.dart';
import '../core/theme/theme_cubit.dart';
import '../features/activities/data/fake_activity_repository.dart';
import '../features/activities/domain/activity.dart';
import '../features/bus/data/fake_bus_repository.dart';
import '../features/bus/domain/bus.dart';
import '../features/community/data/fake_community_repository.dart';
import '../features/community/domain/community.dart';
import '../features/delivery/data/fake_delivery_repository.dart';
import '../features/delivery/domain/delivery.dart';
import '../features/lodging/data/fake_lodging_repository.dart';
import '../features/lodging/domain/lodging.dart';
import '../features/mobility/data/fake_mobility_repository.dart';
import '../features/mobility/domain/mobility.dart';
import '../features/onboarding/data/datasources/auth_data_sources.dart';
import '../features/payment/data/payment_repository.dart';
import '../shared/data/fake_catalog.dart';
import '../shared/domain/catalog_repository.dart';
import '../features/onboarding/data/repositories/onboarding_repositories_impl.dart';
import '../features/onboarding/domain/repositories/onboarding_repositories.dart';
import '../features/onboarding/domain/usecases/onboarding_usecases.dart';

final sl = GetIt.instance;

/// Enregistre les dépendances. [store] et [secure] sont remplaçables pour les tests.
Future<void> configureDependencies({AppConfig? config, KeyValueStore? store, SecureStore? secure}) async {
  final cfg = config ?? AppConfig.fromEnvironment();
  sl
    ..registerSingleton<AppConfig>(cfg)
    ..registerSingleton<KeyValueStore>(store ?? await SharedPrefsStore.open())
    ..registerSingleton<SecureStore>(secure ?? DeviceSecureStore())
    ..registerSingleton<AuthInterceptor>(AuthInterceptor())
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl(), sl(), unwrapEnvelope: true));

  // Session et thème : partagés par toute l'app.
  sl
    ..registerSingleton<SessionCubit>(SessionCubit(sl(), sl()))
    ..registerSingleton<ThemeCubit>(ThemeCubit(sl()));

  // Premiers pas.
  sl
    ..registerLazySingleton<AuthDataSource>(
      () => cfg.useFakeBackend ? AuthFakeDataSource(latency: cfg.fakeLatency) : AuthRemoteDataSource(sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<LocationRepository>(() => LocationRepositoryImpl())
    ..registerFactory(() => RequestCode(sl()))
    ..registerFactory(() => VerifyCode(sl()))
    ..registerFactory(() => CompleteProfile(sl()))
    ..registerFactory(() => SaveMoods(sl()));

  // Contenus, déplacements, paiements. Démo : implémentations simulées.
  // À brancher sur l'API (section 12) : une implémentation distante par interface.
  sl
    ..registerLazySingleton<CatalogRepository>(() => FakeCatalogRepository(latency: cfg.fakeLatency ~/ 2))
    ..registerLazySingleton<MobilityRepository>(() => FakeMobilityRepository(latency: cfg.fakeLatency ~/ 2))
    ..registerLazySingleton<PaymentRepository>(() => FakePaymentRepository())
    ..registerLazySingleton<BusRepository>(() => FakeBusRepository(latency: cfg.fakeLatency ~/ 2))
    ..registerLazySingleton<DeliveryRepository>(() => FakeDeliveryRepository())
    ..registerLazySingleton<LodgingRepository>(() => FakeLodgingRepository())
    ..registerLazySingleton<CommunityRepository>(() => FakeCommunityRepository())
    ..registerLazySingleton<ActivityRepository>(() => FakeActivityRepository(latency: cfg.fakeLatency ~/ 2));
}
