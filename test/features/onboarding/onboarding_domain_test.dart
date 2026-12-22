import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/error/failures.dart';
import 'package:wami_client/features/onboarding/data/datasources/auth_data_sources.dart';
import 'package:wami_client/features/onboarding/data/repositories/onboarding_repositories_impl.dart';
import 'package:wami_client/features/onboarding/domain/entities/onboarding_entities.dart';
import 'package:wami_client/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:wami_client/features/onboarding/presentation/intro/intro_timeline.dart';

void main() {
  group('Numéro béninois', () {
    test('10 chiffres commençant par 01', () {
      expect(PhoneNumber.tryParse('01 97 45 23 18')?.e164, '+2290197452318');
      expect(PhoneNumber.tryParse('97452318'), isNull);
      expect(PhoneNumber.tryParse('0297452318'), isNull);
    });
    test('affichage groupé par deux', () {
      expect(PhoneNumber.tryParse('0197452318')!.display, '01 97 45 23 18');
    });
  });

  group('Code SMS (serveur simulé)', () {
    final repo = AuthRepositoryImpl(AuthFakeDataSource(latency: Duration.zero));
    final request = RequestCode(repo);
    final verify = VerifyCode(repo);

    test('nouveau numéro → isNewUser', () async {
      final ticket = (await request('0197452318')).valueOrNull!;
      final res = (await verify(ticket, AuthFakeDataSource.demoCode)).valueOrNull!;
      expect(res.isNewUser, isTrue);
    });

    test('RG-62 : numéro déjà inscrit → pas de nouvelle inscription', () async {
      final ticket = (await request('0197450000')).valueOrNull!;
      final res = (await verify(ticket, AuthFakeDataSource.demoCode)).valueOrNull!;
      expect(res.isNewUser, isFalse);
    });

    test('code faux → essais restants', () async {
      final ticket = (await request('0197452318')).valueOrNull!;
      final r = await verify(ticket, '000000');
      r.fold((f) => expect(f, isA<InvalidCodeFailure>().having((x) => x.attemptsLeft, 'essais', 4)), (_) => fail('devait échouer'));
    });

    test('numéro suspendu', () async {
      final r = await request('0197452399');
      r.fold((f) => expect(f, isA<SuspendedFailure>()), (_) => fail('devait échouer'));
    });
  });

  group('Intro animée', () {
    test('le trajet finit sur le point d’arrivée du logo', () {
      expect(IntroTimeline.positionAt(1), IntroTimeline.points.last);
      expect(IntroTimeline.positionAt(0), IntroTimeline.points.first);
    });
    test('la caméra se pose sur le centre du logo', () {
      final (focus, scale) = IntroTimeline.camera(IntroTimeline.total);
      expect(focus, IntroTimeline.logoCenter);
      expect(scale, closeTo(IntroTimeline.finalScale, 1e-9));
    });
    test('quatre segments, trois virages', () {
      expect(IntroTimeline.headings.length, 4);
      expect(IntroTimeline.corners.length, 5);
    });
  });
}
