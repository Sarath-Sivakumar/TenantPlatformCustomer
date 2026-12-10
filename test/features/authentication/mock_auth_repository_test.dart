import 'package:customer_app/core/errors/app_exception.dart';
import 'package:customer_app/features/authentication/data/mock_auth_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository(simulatedDelay: Duration.zero);
  });

  group('MockAuthRepository', () {
    test('allows login challenge and verification for seeded demo customer', () async {
      final challenge = await repository.requestLoginChallenge(
        mobileNumber: MockAuthRepository.demoRegisteredMobile,
      );
      expect(challenge.flowType, AuthFlowType.login);
      expect(challenge.demoOtpHint, MockAuthRepository.demoVerificationCode);

      final session = await repository.verifyMobileChallenge(
        VerifyMobileRequest(
          challengeId: challenge.challengeId,
          mobileNumber: challenge.mobileNumber,
          otpCode: MockAuthRepository.demoVerificationCode,
          flowType: challenge.flowType,
        ),
      );

      expect(session.isMockSession, isTrue);
      expect(session.customer.mobileNumber, MockAuthRepository.demoRegisteredMobile);
      expect(session.customer.isMobileVerified, isTrue);
    });

    test('registers a new customer and initializes profile on verification', () async {
      final challenge = await repository.registerCustomer(
        const RegisterCustomerRequest(
          fullName: 'Meera Krishnan',
          mobileNumber: '+91 91234 56789',
          email: 'meera@example.com',
        ),
      );
      expect(challenge.flowType, AuthFlowType.register);

      final session = await repository.verifyMobileChallenge(
        VerifyMobileRequest(
          challengeId: challenge.challengeId,
          mobileNumber: challenge.mobileNumber,
          otpCode: MockAuthRepository.demoVerificationCode,
          flowType: AuthFlowType.register,
        ),
      );

      expect(session.customer.fullName, 'Meera Krishnan');
      expect(session.customer.mobileNumber, '+919123456789');
      expect(session.customer.email, 'meera@example.com');
    });

    test('throws ConflictException when registering an existing mobile number', () async {
      await expectLater(
        repository.registerCustomer(
          const RegisterCustomerRequest(
            fullName: 'Duplicate User',
            mobileNumber: MockAuthRepository.demoRegisteredMobile,
          ),
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('throws ValidationException on invalid verification code', () async {
      final challenge = await repository.requestLoginChallenge(
        mobileNumber: MockAuthRepository.demoRegisteredMobile,
      );

      await expectLater(
        repository.verifyMobileChallenge(
          VerifyMobileRequest(
            challengeId: challenge.challengeId,
            mobileNumber: challenge.mobileNumber,
            otpCode: '000000',
            flowType: challenge.flowType,
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
