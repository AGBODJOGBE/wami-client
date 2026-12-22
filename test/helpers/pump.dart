import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/theme/wami_theme.dart';

/// Les deux rendus à vérifier pour chaque composant adaptatif.
const platforms = [TargetPlatform.iOS, TargetPlatform.android];

String name(TargetPlatform p) => p == TargetPlatform.iOS ? 'iPhone' : 'Android';

Future<void> pumpOn(WidgetTester tester, Widget child, {required TargetPlatform platform, bool dark = false}) async {
  await tester.pumpWidget(MaterialApp(
    theme: WamiTheme.light(platform: platform),
    darkTheme: WamiTheme.dark(platform: platform),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: child),
  ));
}
