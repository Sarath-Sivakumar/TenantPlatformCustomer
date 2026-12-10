import 'package:customer_app/core/storage/secure_storage_service.dart';
import 'package:customer_app/features/authentication/application/auth_controller.dart';
import 'package:customer_app/features/authentication/application/auth_state.dart';
import 'package:customer_app/features/authentication/data/mock_auth_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/shared/models/auth_session.dart';
import 'package:customer_app/shared/models/customer_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemorySecureStorageService implements SecureStorageService {
  final Map<String, String> _store = {};

  @override
  Future<void> delete({required String key}) async => _store.remove(key);

  @override
  Future<void> deleteAll() async => _store.clear();

  @override
  Future<String?> read({required String key}) async => _store[key];

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }
}

void main() {
  late InMemorySecureStorageService storage;
  late ProviderContainer container;

  setUp(() {
    storage = InMemorySecureStorageService();
    container = ProviderContainer(
      overrides: [
        secureStorageServiceProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(
          MockAuthRepository(simulatedDelay: Duration.zero),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('restores unauthenticated state when storage is empty', () async {
    container.read(authControllerProvider);
    await container.read(authControllerProvider.notifier).restoreSession();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.session, isNull);
  });

  test('completes login, verification, secure persistence, and logout', () async {
    final notifier = container.read(authControllerProvider.notifier);
    await notifier.restoreSession();

    final started = await notifier.startLogin(
      mobileNumber: MockAuthRepository.demoRegisteredMobile,
    );
    expect(started, isTrue);
    expect(
      container.read(authControllerProvider).status,
      AuthStatus.awaitingVerification,
    );

    final verified = await notifier.verifyOtp(
      otpCode: MockAuthRepository.demoVerificationCode,
    );
    expect(verified, isTrue);

    final authedState = container.read(authControllerProvider);
    expect(authedState.status, AuthStatus.authenticated);
    expect(authedState.customer?.fullName, 'Aarav Menon');
    expect(await storage.read(key: StorageKeys.accessToken), isNotNull);

    await notifier.logout();
    final loggedOutState = container.read(authControllerProvider);
    expect(loggedOutState.status, AuthStatus.unauthenticated);
    expect(await storage.read(key: StorageKeys.authSession), isNull);
  });

  test('clears expired session safely on restore', () async {
    final expiredSession = AuthSession(
      accessToken: 'expired_token',
      expiresAt: DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
      customer: const CustomerProfile(
        id: 'cust_1',
        fullName: 'Expired User',
        mobileNumber: '+919000000000',
        isMobileVerified: true,
      ),
      isMockSession: true,
    );
    await storage.write(
      key: StorageKeys.authSession,
      value: expiredSession.toRawJson(),
    );

    final notifier = container.read(authControllerProvider.notifier);
    await notifier.restoreSession();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.infoMessage, isNotNull);
    expect(await storage.read(key: StorageKeys.authSession), isNull);
  });

  test('handles registration flow end-to-end', () async {
    final notifier = container.read(authControllerProvider.notifier);
    await notifier.restoreSession();

    final started = await notifier.startRegistration(
      const RegisterCustomerRequest(
        fullName: 'Rohan Varma',
        mobileNumber: '+919988776655',
      ),
    );
    expect(started, isTrue);

    final verified = await notifier.verifyOtp(
      otpCode: MockAuthRepository.demoVerificationCode,
    );
    expect(verified, isTrue);
    expect(
      container.read(authControllerProvider).customer?.fullName,
      'Rohan Varma',
    );
  });
}
