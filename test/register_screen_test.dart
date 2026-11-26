import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_mobile/routes/app_route.dart';
import 'package:pos_mobile/screens/login_screen.dart';
import 'package:pos_mobile/screens/register_screen.dart';

void main() {
  testWidgets('login opens register and empty form shows validation errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: AppRoute.login,
        routes: {
          AppRoute.login: (context) => const LoginScreen(),
          AppRoute.register: (context) => const RegisterScreen(),
        },
      ),
    );

    final registerLink = find.widgetWithText(TextButton, 'Register');
    await tester.ensureVisible(registerLink);
    await tester.tap(registerLink);
    await tester.pumpAndSettle();

    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    final createAccountButton = find.widgetWithText(
      ElevatedButton,
      'Create Account',
    );
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);
  });
}
