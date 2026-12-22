import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/storage/key_value_store.dart';
import 'package:wami_client/features/onboarding/data/datasources/auth_data_sources.dart';
import 'package:wami_client/features/onboarding/data/repositories/onboarding_repositories_impl.dart';
import 'package:wami_client/features/onboarding/domain/entities/onboarding_entities.dart';
import 'package:wami_client/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:wami_client/features/onboarding/presentation/code/code_cubit.dart';
import 'package:wami_client/features/onboarding/presentation/consent/consent_cubit.dart';
import 'package:wami_client/features/onboarding/presentation/moods/moods_cubit.dart';
import 'package:wami_client/features/onboarding/presentation/welcome/phone_cubit.dart';

void main() {
  final source = AuthFakeDataSource(latency: Duration.zero);
  final auth = AuthRepositoryImpl(source);
  final profile = ProfileRepositoryImpl(source, MemoryStore());
  final ticket = OtpTicket(requestId: 'req', phone: PhoneNumber.tryParse('0197452318')!);

  blocTest<PhoneCubit, PhoneState>(
    'numéro complet → code envoyé',
    build: () => PhoneCubit(RequestCode(auth)),
    act: (c) async {
      c.changed('01 97 45 23 18');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, PhoneStatus.sent);
      expect(c.state.ticket?.phone.digits, '0197452318');
    },
  );

  blocTest<PhoneCubit, PhoneState>(
    'numéro incomplet → rien n’est envoyé',
    build: () => PhoneCubit(RequestCode(auth)),
    act: (c) async {
      c.changed('01 97');
      await c.submit();
    },
    verify: (c) => expect(c.state.status, PhoneStatus.editing),
  );

  test('le 6e chiffre lance la vérification', () async {
    final cubit = CodeCubit(VerifyCode(auth), RequestCode(auth), ticket);
    await cubit.changed(AuthFakeDataSource.demoCode);
    expect(cubit.state.status, CodeStatus.success);
    expect(cubit.state.result?.isNewUser, isTrue);
    await cubit.close();
  });

  test('code faux → cases vidées et message', () async {
    final cubit = CodeCubit(VerifyCode(auth), RequestCode(auth), ticket);
    await cubit.changed('111111');
    expect(cubit.state.code, isEmpty);
    expect(cubit.state.error, contains('Code incorrect'));
    expect(cubit.state.errorCount, 1);
    await cubit.close();
  });

  blocTest<ConsentCubit, ConsentState>(
    'Continuer exige prénom, 18 ans et conditions (RG-01)',
    build: () => ConsentCubit(CompleteProfile(profile)),
    act: (c) async {
      c.nameChanged('Afi');
      c.adultChanged(true);
      expect(c.state.canContinue, isFalse);
      c.termsChanged(true);
      expect(c.state.canContinue, isTrue);
      await c.submit();
    },
    verify: (c) {
      expect(c.state.done, isTrue);
      expect(source.me['terms_version'], currentTermsVersion);
    },
  );

  blocTest<MoodsCubit, MoodsState>(
    'au moins 3 envies',
    build: () => MoodsCubit(profile, SaveMoods(profile)),
    act: (c) async {
      await c.load();
      c.toggle('plage');
      c.toggle('maquis');
      expect(c.state.missing, 1);
      c.toggle('concerts');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.all.length, 12);
      expect(c.state.done, isTrue);
    },
  );
}
