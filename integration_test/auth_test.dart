import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:myapp/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('phone number login flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Find the phone number field and enter a test number.
      final phoneField = find.byKey(const ValueKey('phoneField'));
      await tester.enterText(phoneField, '+91 99999 99999');
      await tester.pumpAndSettle();

      // Tap the "Send OTP" button.
      // Note: In a real test, you'd need to mock the OTP service or use test credentials.
      // For this example, we assume the UI flow can proceed.
      final sendOtpButton = find.byKey(const ValueKey('sendOtpButton'));
      await tester.tap(sendOtpButton);
      await tester.pumpAndSettle();

      // Find the OTP field and enter a test OTP.
      final otpField = find.byKey(const ValueKey('otpField'));
      await tester.enterText(otpField, '123456');
      await tester.pumpAndSettle();

      // Tap the "Verify & Sign In" button.
      final verifyOtpButton = find.byKey(const ValueKey('verifyOtpButton'));
      await tester.tap(verifyOtpButton);
      await tester.pumpAndSettle(const Duration(seconds: 3)); // Wait for login to complete

      // Verify that the app has navigated to the HomeScreen.
      final welcomeMessage = find.byKey(const ValueKey('welcomeMessage'));
      expect(welcomeMessage, findsOneWidget);
      expect(find.text('Welcome, +91 99999 99999!'), findsOneWidget);
    });
  });
}
