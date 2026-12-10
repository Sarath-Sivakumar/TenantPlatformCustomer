import '../../../shared/models/auth_session.dart';
import '../../../shared/models/customer_profile.dart';
import '../domain/auth_models.dart';

/// Contract for customer authentication against the shared loyalty platform
/// backend.
///
/// Designed to stay adaptable to the backend's confirmed verification method
/// (e.g. OTP/SMS, magic code, or future token exchange) without assuming
/// password-based authentication.
abstract class AuthRepository {
  Future<AuthChallenge> requestLoginChallenge({
    required String mobileNumber,
  });

  Future<AuthChallenge> registerCustomer(RegisterCustomerRequest request);

  Future<AuthSession> verifyMobileChallenge(VerifyMobileRequest request);

  Future<AuthChallenge> resendChallenge({
    required String challengeId,
    required String mobileNumber,
    required AuthFlowType flowType,
  });

  Future<CustomerProfile> fetchCurrentCustomer();

  Future<void> logout({required String accessToken});
}
