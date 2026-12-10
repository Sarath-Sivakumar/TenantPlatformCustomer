import 'package:customer_app/app/app.dart';
import 'package:customer_app/features/authentication/application/auth_controller.dart';
import 'package:customer_app/features/authentication/data/mock_auth_repository.dart';
import 'package:customer_app/shared/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_controller_test.dart';

void main() {
  testWidgets('Welcome -> Sign In -> Verify -> Home -> Sign Out flow', (
    tester,
  ) async {
    final storage = InMemorySecureStorageService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageServiceProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(
            MockAuthRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const CustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Welcome screen
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Login screen: tap demo chip and submit
    await tester.tap(find.byType(ActionChip));
    await tester.pump();
    await tester.tap(find.text('Send Verification Code'));
    await tester.pumpAndSettle();

    // Mobile verification screen
    expect(find.text('Enter verification code'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField),
      MockAuthRepository.demoVerificationCode,
    );
    await tester.tap(find.text('Verify & Continue'));
    await tester.pumpAndSettle();

    // Authenticated Phase 1 home shell
    expect(find.text('Hello, Aarav Menon'), findsOneWidget);
    expect(find.text('Phase 1 Foundation Ready'), findsOneWidget);

    // Sign out
    final signOutButton = find.widgetWithText(OutlinedButton, 'Sign Out');
    await tester.ensureVisible(signOutButton);
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('Reusable state views render expected content', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorView(
            message: 'Network unavailable',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Network unavailable'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
