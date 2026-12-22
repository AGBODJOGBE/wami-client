import 'package:shared_preferences/shared_preferences.dart';

/// Préférences légères, non sensibles (thème, intro vue, ville…).
/// Le jeton de session n'est jamais stocké ici : voir [SecureStore].
abstract interface class KeyValueStore {
  String? getString(String key);
  bool? getBool(String key);
  List<String>? getStringList(String key);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore(this._prefs);
  final SharedPreferences _prefs;

  static Future<SharedPrefsStore> open() async => SharedPrefsStore(await SharedPreferences.getInstance());

  @override
  String? getString(String key) => _prefs.getString(key);
  @override
  bool? getBool(String key) => _prefs.getBool(key);
  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);
  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  @override
  Future<void> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Version en mémoire, pour les tests.
class MemoryStore implements KeyValueStore {
  final Map<String, Object> _data = {};
  @override
  String? getString(String key) => _data[key] as String?;
  @override
  bool? getBool(String key) => _data[key] as bool?;
  @override
  List<String>? getStringList(String key) => (_data[key] as List<String>?)?.toList();
  @override
  Future<void> setString(String key, String value) async => _data[key] = value;
  @override
  Future<void> setBool(String key, bool value) async => _data[key] = value;
  @override
  Future<void> setStringList(String key, List<String> value) async => _data[key] = value.toList();
  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Clés utilisées dans l'app, en un seul endroit.
abstract final class StoreKeys {
  static const theme = 'wami-theme';
  static const introSeen = 'intro-seen';
  static const city = 'city';
  static const moods = 'moods';
  static const devPlatform = 'dev-platform';
}
