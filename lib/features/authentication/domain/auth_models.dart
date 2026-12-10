/// Distinguishes between existing-customer sign-in and new-customer
/// registration verification flows.
enum AuthFlowType {
  login,
  register,
}

/// Verification challenge returned by the authentication backend after
/// initiating login or registration.
class AuthChallenge {
  const AuthChallenge({
    required this.challengeId,
    required this.mobileNumber,
    required this.flowType,
    this.resendAfterSeconds = 30,
    this.demoOtpHint,
  });

  final String challengeId;
  final String mobileNumber;
  final AuthFlowType flowType;
  final int resendAfterSeconds;

  /// Populated ONLY by the Phase 1 mock repository for local testing.
  /// Always `null` in production backend responses.
  final String? demoOtpHint;
}

/// Payload for initiating customer registration.
class RegisterCustomerRequest {
  const RegisterCustomerRequest({
    required this.fullName,
    required this.mobileNumber,
    this.email,
  });

  final String fullName;
  final String mobileNumber;
  final String? email;
}

/// Payload for verifying a customer's mobile number challenge.
class VerifyMobileRequest {
  const VerifyMobileRequest({
    required this.challengeId,
    required this.mobileNumber,
    required this.otpCode,
    required this.flowType,
  });

  final String challengeId;
  final String mobileNumber;
  final String otpCode;
  final AuthFlowType flowType;
}
