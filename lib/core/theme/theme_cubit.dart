import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/key_value_store.dart';

/// Choix d'affichage de l'utilisateur (Réglages › Affichage).
enum DisplayMode { light, dark, auto }

class ThemeState extends Equatable {
  const ThemeState({required this.mode, required this.resolved, this.platformOverride});

  final DisplayMode mode;

  /// Mode réellement appliqué (en « auto », dépend de l'heure).
  final ThemeMode resolved;

  /// Outil de développement : force le rendu iPhone ou Android.
  final TargetPlatform? platformOverride;

  @override
  List<Object?> get props => [mode, resolved, platformOverride];
}

/// Thème clair, sombre ou automatique. En automatique, l'app passe en sombre
/// de 18 h 30 à 6 h 30 (règle validée avec la direction produit).
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._store, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        super(const ThemeState(mode: DisplayMode.light, resolved: ThemeMode.light)) {
    final saved = DisplayMode.values.where((m) => m.name == _store.getString(StoreKeys.theme)).firstOrNull;
    final platform = switch (_store.getString(StoreKeys.devPlatform)) {
      'ios' => TargetPlatform.iOS,
      'android' => TargetPlatform.android,
      _ => null,
    };
    _apply(saved ?? DisplayMode.auto, platform);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (state.mode == DisplayMode.auto) _apply(DisplayMode.auto, state.platformOverride);
    });
  }

  final KeyValueStore _store;
  final DateTime Function() _clock;
  Timer? _timer;

  static bool isNight(DateTime t) {
    final h = t.hour + t.minute / 60;
    return h >= 18.5 || h < 6.5;
  }

  Future<void> setMode(DisplayMode mode) async {
    _apply(mode, state.platformOverride);
    await _store.setString(StoreKeys.theme, mode.name);
  }

  /// Bascule rapide clair ↔ sombre (bouton soleil/lune du profil).
  Future<void> toggle() => setMode(state.resolved == ThemeMode.dark ? DisplayMode.light : DisplayMode.dark);

  /// Outil de développement uniquement.
  Future<void> setPlatformOverride(TargetPlatform? platform) async {
    _apply(state.mode, platform);
    if (platform == null) {
      await _store.remove(StoreKeys.devPlatform);
    } else {
      await _store.setString(StoreKeys.devPlatform, platform == TargetPlatform.iOS ? 'ios' : 'android');
    }
  }

  void _apply(DisplayMode mode, TargetPlatform? platform) {
    final resolved = switch (mode) {
      DisplayMode.light => ThemeMode.light,
      DisplayMode.dark => ThemeMode.dark,
      DisplayMode.auto => isNight(_clock()) ? ThemeMode.dark : ThemeMode.light,
    };
    emit(ThemeState(mode: mode, resolved: resolved, platformOverride: platform));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
