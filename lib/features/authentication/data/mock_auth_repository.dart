import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/validators.dart';
import '../../../shared/models/auth_session.dart';
import '../../../shared/models/customer_profile.dart';
import '../domain/auth_models.dart';
import 'auth_repository.dart';

/// Phase 1 mock implementation of [AuthRepository].
///
/// IMPORTANT: This repository exists solely for local development and UI
/// verification until the shared backend authentication API specification is
/// supplied. It must never be presented or deployed as production
/// authentication.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    this.simulatedDelay = const Duration(milliseconds: 350),
  });

  static const String demoVerificationCode = '123456';
  static const String demoRegisteredMobile = '+919876543210';

  final Duration simulatedDelay;

  final Map<String, CustomerProfile> _customersByMobile = {
    demoRegisteredMobile: CustomerProfile(
      id: 'cust_demo_001',
      fullName: 'Aarav Menon',
      mobileNumber: demoRegisteredMobile,
      isMobileVerified: true,
      email: 'aarav.menon@example.com',
      createdAt: DateTime.utc(2026, 1, 15),
    ),
  };

  final Map<String, RegisterCustomerRequest> _pendingRegistrations = {};
  CustomerProfile? _activeCustomer;
  int _challengeCounter = 0;

  @override
  Future<AuthChallenge> requestLoginChallenge({
    required String mobileNumber,
  }) async {
    await _delay();
    final normalized = Validators.normalizeMobileNumber(mobileNumber);
    if (!_customersByMobile.containsKey(normalized)) {
      throw const ValidationException(
        'No account found for this mobile number. Try registering first, or '
        'use the Phase 1 demo number $demoRegisteredMobile.',
      );
    }

    _challengeCounter += 1;
    return AuthChallenge(
      challengeId: 'mock_login_$_challengeCounter',
      mobileNumber: normalized,
      flowType: AuthFlowType.login,
      resendAfterSeconds: 30,
      demoOtpHint: demoVerificationCode,
    );
  }

  @override
  Future<AuthChallenge> registerCustomer(
    RegisterCustomerRequest request,
  ) async {
    await _delay();
    final normalized = Validators.normalizeMobileNumber(request.mobileNumber);
    if (_customersByMobile.containsKey(normalized)) {
      throw const ConflictException(
        'This mobile number is already registered. Please sign in instead.',
      );
    }

    _pendingRegistrations[normalized] = RegisterCustomerRequest(
      fullName: request.fullName.trim(),
      mobileNumber: normalized,
      email: request.email?.trim().isEmpty == true ? null : request.email?.trim(),
    );

    _challengeCounter += 1;
    return AuthChallenge(
      challengeId: 'mock_reg_$_challengeCounter',
      mobileNumber: normalized,
      flowType: AuthFlowType.register,
      resendAfterSeconds: 30,
      demoOtpHint: demoVerificationCode,
    );
  }

  @override
  Future<AuthSession> verifyMobileChallenge(VerifyMobileRequest request) async {
    await _delay();
    final normalized = Validators.normalizeMobileNumber(request.mobileNumber);
    if (request.otpCode.trim() != demoVerificationCode) {
      throw const ValidationException(
        'Invalid verification code. Enter $demoVerificationCode in mock mode.',
      );
    }

    CustomerProfile profile;
    if (request.flowType == AuthFlowType.register) {
      final pending = _pendingRegistrations.remove(normalized);
      if (pending == null) {
        throw const ValidationException(
          'Registration session expired. Please submit your details again.',
        );
      }
      profile = CustomerProfile(
        id: 'cust_mock_${_customersByMobile.length + 1}',
        fullName: pending.fullName,
        mobileNumber: normalized,
        isMobileVerified: true,
        email: pending.email,
        createdAt: DateTime.now().toUtc(),
      );
      _customersByMobile[normalized] = profile;
    } else {
      final existing = _customersByMobile[normalized];
      if (existing == null) {
        throw const ValidationException(
          'Customer record not found. Please register again.',
        );
      }
      profile = existing;
    }

    _activeCustomer = profile;
    return AuthSession(
      accessToken: 'mock_access_token_${profile.id}',
      refreshToken: 'mock_refresh_token_${profile.id}',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 24)),
      customer: profile,
      isMockSession: true,
    );
  }

  @override
  Future<AuthChallenge> resendChallenge({
    required String challengeId,
    required String mobileNumber,
    required AuthFlowType flowType,
  }) async {
    await _delay();
    _challengeCounter += 1;
    return AuthChallenge(
      challengeId: 'mock_resend_$_challengeCounter',
      mobileNumber: Validators.normalizeMobileNumber(mobileNumber),
      flowType: flowType,
      resendAfterSeconds: 30,
      demoOtpHint: demoVerificationCode,
    );
  }

  @override
  Future<CustomerProfile> fetchCurrentCustomer() async {
    await _delay();
    final customer = _activeCustomer;
    if (customer == null) {
      throw const UnauthorizedException('No active mock customer session.');
    }
    return customer;
  }

  @override
  Future<void> logout({required String accessToken}) async {
    await _delay();
    _activeCustomer = null;
  }

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }
}
