import '../../../shared/models/auth_session.dart';
import '../../../shared/models/customer_profile.dart';
import '../domain/auth_models.dart';

enum AuthStatus {
  initializing,
  unauthenticated,
  awaitingVerification,
  authenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.pendingChallenge,
    this.isBusy = false,
    this.errorMessage,
    this.infoMessage,
  });

  const AuthState.initializing()
      : status = AuthStatus.initializing,
        session = null,
        pendingChallenge = null,
        isBusy = false,
        errorMessage = null,
        infoMessage = null;

  final AuthStatus status;
  final AuthSession? session;
  final AuthChallenge? pendingChallenge;
  final bool isBusy;
  final String? errorMessage;
  final String? infoMessage;

  CustomerProfile? get customer => session?.customer;
  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    AuthChallenge? pendingChallenge,
    bool clearChallenge = false,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      pendingChallenge:
          clearChallenge ? null : (pendingChallenge ?? this.pendingChallenge),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}
