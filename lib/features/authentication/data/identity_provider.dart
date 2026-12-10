/// Abstraction over the external or central identity provider (for example,
/// Firebase Authentication, subject to final architecture approval).
///
/// The mobile app obtains a verified identity token from the [IdentityProvider]
/// and exchanges/validates it with the shared platform backend. The backend
/// remains the authority for validating tokens, resolving roles, and enforcing
/// customer, merchant, branch, and platform-owner permissions.
abstract class IdentityProvider {
  Future<IdentityChallengeResult> sendMobileVerificationCode({
    required String mobileNumber,
  });

  Future<IdentityTokenResult> verifyMobileCode({
    required String verificationId,
    required String code,
  });

  Future<void> signOut();
}

class IdentityChallengeResult {
  const IdentityChallengeResult({
    required this.verificationId,
    this.resendAfterSeconds = 30,
    this.demoCodeHint,
  });

  final String verificationId;
  final int resendAfterSeconds;

  /// Populated ONLY by [MockIdentityProvider] in Phase 1 mock mode.
  final String? demoCodeHint;
}

class IdentityTokenResult {
  const IdentityTokenResult({
    required this.providerUserId,
    required this.idToken,
    required this.mobileNumber,
  });

  final String providerUserId;
  final String idToken;
  final String mobileNumber;
}
