import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/app/app.dart';
import 'package:wami_client/app/di.dart';
import 'package:wami_client/core/config/app_config.dart';
import 'package:wami_client/core/session/session_cubit.dart';
import 'package:wami_client/core/storage/key_value_store.dart';
import 'package:wami_client/core/storage/secure_store.dart';
import 'package:wami_client/core/theme/theme_cubit.dart';

/// Parcours rapide : l'app démarre sur le Fil, les 4 onglets et Partir s'ouvrent.
void main() {
  testWidgets('les 4 onglets s’affichent', (tester) async {
    final store = MemoryStore();
    await store.setBool(StoreKeys.introSeen, true);
    await configureDependencies(
      config: const AppConfig(apiBaseUrl: 'http://localhost', useFakeBackend: true, showDevTools: true, fakeLatency: Duration.zero),
      store: store,
      secure: MemorySecureStore(),
    );
    await sl<SessionCubit>().restore();

    await tester.pumpWidget(const WamiApp(initialLocation: '/fil'));
    await tester.pumpAndSettle();
    expect(find.text('Cotonou'), findsWidgets);
    expect(find.text('Pour toi'), findsOneWidget);

    await tester.tap(find.text('Lieux').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Chercher un lieu'), findsOneWidget);

    await tester.tap(find.text('Activités').last);
    await tester.pumpAndSettle();
    expect(find.text('Mes activités'), findsWidgets);

    await tester.tap(find.text('Moi').last);
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('^Partir')));
    await tester.pumpAndSettle();
    expect(find.text('Où vas-tu ?'), findsOneWidget);

    await sl<ThemeCubit>().close();
    await sl.reset();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
