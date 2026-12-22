import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Jeton de session : Keychain sur iOS, Keystore chiffré sur Android.
abstract interface class SecureStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clear();
}

class DeviceSecureStore implements SecureStore {
  DeviceSecureStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );
  final FlutterSecureStorage _storage;
  static const _key = 'wami-session';

  @override
  Future<String?> readToken() => _storage.read(key: _key);
  @override
  Future<void> writeToken(String token) => _storage.write(key: _key, value: token);
  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class MemorySecureStore implements SecureStore {
  String? _token;
  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> writeToken(String token) async => _token = token;
  @override
  Future<void> clear() async => _token = null;
}
