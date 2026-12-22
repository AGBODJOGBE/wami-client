import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/storage/key_value_store.dart';
import 'package:wami_client/core/theme/theme_cubit.dart';

void main() {
  test('nuit de 18 h 30 à 6 h 30', () {
    expect(ThemeCubit.isNight(DateTime(2026, 12, 22, 18, 29)), isFalse);
    expect(ThemeCubit.isNight(DateTime(2026, 12, 22, 18, 30)), isTrue);
    expect(ThemeCubit.isNight(DateTime(2026, 12, 23, 6, 29)), isTrue);
    expect(ThemeCubit.isNight(DateTime(2026, 12, 23, 6, 30)), isFalse);
  });

  test('automatique par défaut, suit l’heure', () async {
    final cubit = ThemeCubit(MemoryStore(), clock: () => DateTime(2026, 12, 22, 21));
    expect(cubit.state.mode, DisplayMode.auto);
    expect(cubit.state.resolved, ThemeMode.dark);
    await cubit.close();
  });

  test('le choix est enregistré', () async {
    final store = MemoryStore();
    final cubit = ThemeCubit(store, clock: () => DateTime(2026, 12, 22, 21));
    await cubit.setMode(DisplayMode.light);
    expect(cubit.state.resolved, ThemeMode.light);
    expect(store.getString(StoreKeys.theme), 'light');
    await cubit.close();
    final again = ThemeCubit(store);
    expect(again.state.mode, DisplayMode.light);
    await again.close();
  });
}
