import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over secure key-value storage so authentication tokens and
/// session payloads are never stored in plain preferences and can be mocked in
/// unit tests.
abstract class SecureStorageService {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
}

/// Production secure storage backed by [FlutterSecureStorage] (Android
/// Keystore / EncryptedSharedPreferences and iOS Keychain).
class FlutterSecureStorageService implements SecureStorageService {
  FlutterSecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) {
    return _storage.read(key: key);
  }

  @override
  Future<void> delete({required String key}) {
    return _storage.delete(key: key);
  }

  @override
  Future<void> deleteAll() {
    return _storage.deleteAll();
  }
}

/// Keys used in secure storage.
abstract final class StorageKeys {
  static const String authSession = 'triarch_customer_auth_session';
  static const String accessToken = 'triarch_customer_access_token';
  static const String refreshToken = 'triarch_customer_refresh_token';
}
