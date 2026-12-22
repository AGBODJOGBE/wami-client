import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/adaptive/buttons.dart';
import 'package:wami_client/core/theme/wami_theme.dart';
import 'package:wami_client/features/onboarding/data/datasources/auth_data_sources.dart';
import 'package:wami_client/features/onboarding/data/repositories/onboarding_repositories_impl.dart';
import 'package:wami_client/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:wami_client/features/onboarding/presentation/welcome/phone_cubit.dart';
import 'package:wami_client/features/onboarding/presentation/welcome/welcome_page.dart';

import '../../helpers/pump.dart';

void main() {
  for (final p in platforms) {
    testWidgets('Bienvenue : le bouton s’active à 10 chiffres — ${name(p)}', (tester) async {
      final repo = AuthRepositoryImpl(AuthFakeDataSource(latency: Duration.zero));
      await tester.pumpWidget(MaterialApp(
        theme: WamiTheme.light(platform: p),
        home: BlocProvider(create: (_) => PhoneCubit(RequestCode(repo)), child: const WelcomePage()),
      ));
      await tester.pumpAndSettle();

      WamiButton button() => tester.widget<WamiButton>(find.byType(WamiButton));
      expect(button().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '0197452318');
      await tester.pump();
      expect(find.text('01 97 45 23 18'), findsOneWidget);
      expect(button().onPressed, isNotNull);
      expect(find.text('Regarder d’abord, sans compte'), findsOneWidget);
    });
  }
}
