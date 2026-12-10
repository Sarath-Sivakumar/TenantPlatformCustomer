import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/models/auth_session.dart';
import '../data/auth_repository.dart';
import '../data/mock_auth_repository.dart';
import '../domain/auth_models.dart';
import 'auth_state.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return FlutterSecureStorageService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Phase 1 uses MockAuthRepository when EnvConfig.isMockMode is true.
  // Live API implementation will be wired in Phase 5 once backend endpoints
  // are confirmed.
  if (EnvConfig.useMockRepositories) {
    return MockAuthRepository();
  }
  throw UnimplementedError(
    'Production AuthRepository is not yet wired. '
    'Run with USE_MOCK_REPOSITORIES=true until backend APIs are integrated.',
  );
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Coordinates customer authentication, mobile verification, secure session
/// persistence, and logout.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(restoreSession);
    return const AuthState.initializing();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  SecureStorageService get _storage => ref.read(secureStorageServiceProvider);

  Future<void> restoreSession() async {
    try {
      final rawSession = await _storage.read(key: StorageKeys.authSession);
      if (rawSession == null || rawSession.isEmpty) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      final session = AuthSession.fromRawJson(rawSession);
      if (session.isExpired) {
        await _clearStoredSession();
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          infoMessage: 'Your previous session expired. Please sign in again.',
        );
        return;
      }

      state = AuthState(
        status: AuthStatus.authenticated,
        session: session,
      );
    } catch (_) {
      await _clearStoredSession();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> startLogin({required String mobileNumber}) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final challenge = await _repository.requestLoginChallenge(
        mobileNumber: mobileNumber,
      );
      state = AuthState(
        status: AuthStatus.awaitingVerification,
        pendingChallenge: challenge,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isBusy: false,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isBusy: false,
        errorMessage: 'Unable to start sign-in. Please try again.',
      );
      return false;
    }
  }

  Future<bool> startRegistration(RegisterCustomerRequest request) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final challenge = await _repository.registerCustomer(request);
      state = AuthState(
        status: AuthStatus.awaitingVerification,
        pendingChallenge: challenge,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isBusy: false,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isBusy: false,
        errorMessage: 'Unable to complete registration. Please try again.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp({required String otpCode}) async {
    final challenge = state.pendingChallenge;
    if (challenge == null) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'No active verification session. Please try again.',
      );
      return false;
    }

    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final session = await _repository.verifyMobileChallenge(
        VerifyMobileRequest(
          challengeId: challenge.challengeId,
          mobileNumber: challenge.mobileNumber,
          otpCode: otpCode,
          flowType: challenge.flowType,
        ),
      );
      await _persistSession(session);
      state = AuthState(
        status: AuthStatus.authenticated,
        session: session,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Verification failed. Please try again.',
      );
      return false;
    }
  }

  Future<void> resendOtp() async {
    final challenge = state.pendingChallenge;
    if (challenge == null) return;

    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final updated = await _repository.resendChallenge(
        challengeId: challenge.challengeId,
        mobileNumber: challenge.mobileNumber,
        flowType: challenge.flowType,
      );
      state = state.copyWith(
        isBusy: false,
        pendingChallenge: updated,
        infoMessage: 'A new verification code has been sent.',
      );
    } on AppException catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Unable to resend code right now.',
      );
    }
  }

  void cancelVerification() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> logout() async {
    final token = state.session?.accessToken;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      if (token != null) {
        await _repository.logout(accessToken: token);
      }
    } catch (_) {
      // Proceed with local session cleanup even if remote revoke fails.
    } finally {
      await _clearStoredSession();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> handleSessionExpired() async {
    await _clearStoredSession();
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      infoMessage: 'Your session has expired. Please sign in again.',
    );
  }

  void clearMessages() {
    if (state.errorMessage != null || state.infoMessage != null) {
      state = state.copyWith(clearError: true, clearInfo: true);
    }
  }

  Future<void> _persistSession(AuthSession session) async {
    await _storage.write(
      key: StorageKeys.authSession,
      value: session.toRawJson(),
    );
    await _storage.write(
      key: StorageKeys.accessToken,
      value: session.accessToken,
    );
    if (session.refreshToken != null) {
      await _storage.write(
        key: StorageKeys.refreshToken,
        value: session.refreshToken!,
      );
    }
  }

  Future<void> _clearStoredSession() async {
    await _storage.delete(key: StorageKeys.authSession);
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
  }
}
