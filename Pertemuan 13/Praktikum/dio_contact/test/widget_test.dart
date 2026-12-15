import 'package:dio_contact/main.dart';
import 'package:dio_contact/model/login_model.dart';
import 'package:dio_contact/services/auth_manager.dart';
import 'package:dio_contact/view/screen/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MyApp starts on LoginPage when not logged in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Login Page'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  test('AuthManager stores and clears username and token properly', () async {
    expect(await AuthManager.isLoggedIn(), isFalse);

    await AuthManager.login('ulbi', 'sample.jwt.token');
    expect(await AuthManager.isLoggedIn(), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AuthManager.usernameKey), 'ulbi');
    expect(prefs.getString(AuthManager.tokenKey), 'sample.jwt.token');

    await AuthManager.logout();
    expect(await AuthManager.isLoggedIn(), isFalse);
    expect(prefs.getString(AuthManager.usernameKey), isNull);
    expect(prefs.getString(AuthManager.tokenKey), isNull);
  });

  test('LoginResponse parses token, message, and status from JSON', () {
    final ok = LoginResponse.fromJson({
      'message': 'Login successful',
      'status': 200,
      'token': 'jwt_abc_123',
    });
    expect(ok.status, 200);
    expect(ok.message, 'Login successful');
    expect(ok.token, 'jwt_abc_123');

    final fail = LoginResponse.fromJson({
      'message': 'Invalid credentials',
      'status': 401,
    });
    expect(fail.status, 401);
    expect(fail.message, 'Invalid credentials');
    expect(fail.token, isNull);
  });

  testWidgets('HomePage displays username and token from SharedPreferences',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      AuthManager.loginStatusKey: true,
      AuthManager.loginTimeKey: DateTime.now().toString(),
      AuthManager.usernameKey: 'ulbi',
      AuthManager.tokenKey: 'eyJhbGciOiJIUzI1NiJ9.test',
    });

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Contacts API'), findsOneWidget);
    expect(find.text('Login sebagai : ulbi'), findsOneWidget);
    expect(find.text('Token : eyJhbGciOiJIUzI1NiJ9.test'), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });
}
