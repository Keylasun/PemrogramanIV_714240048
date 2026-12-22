import 'dart:convert';

import 'package:dio_contact/main.dart';
import 'package:dio_contact/services/auth_manager.dart';
import 'package:dio_contact/view/screen/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _buildJwt(int expSeconds) {
  String encode(Map<String, dynamic> map) =>
      base64Url.encode(utf8.encode(json.encode(map))).replaceAll('=', '');

  final header = encode({'alg': 'HS256', 'typ': 'JWT'});
  final payload = encode({'username': 'ulbi', 'exp': expSeconds});
  return '$header.$payload.signature';
}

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

  test('AuthManager validates JWT exp claim and clears session on logout',
      () async {
    expect(await AuthManager.isLoggedIn(), isFalse);

    final futureExp =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
            1000;
    final validToken = _buildJwt(futureExp);

    await AuthManager.login('ulbi', validToken);
    expect(await AuthManager.isLoggedIn(), isTrue);
    expect(await AuthManager.getToken(), validToken);

    await AuthManager.logout();
    expect(await AuthManager.isLoggedIn(), isFalse);
    expect(await AuthManager.getToken(), isNull);
  });

  test('AuthManager rejects expired or malformed JWT tokens', () async {
    final expiredExp =
        DateTime.now().subtract(const Duration(minutes: 5)).millisecondsSinceEpoch ~/
            1000;
    await AuthManager.login('ulbi', _buildJwt(expiredExp));
    expect(await AuthManager.isLoggedIn(), isFalse);
    expect(await AuthManager.getToken(), isNull);

    await AuthManager.login('ulbi', 'invalid.token');
    expect(await AuthManager.isLoggedIn(), isFalse);
  });

  testWidgets('HomePage displays username, camera avatar, and QR scan button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      AuthManager.loginStatusKey: true,
      AuthManager.usernameKey: 'ulbi',
      AuthManager.tokenKey: _buildJwt(
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
            1000,
      ),
    });

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Contacts API'), findsOneWidget);
    expect(find.text('Login sebagai : ulbi'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });
}
