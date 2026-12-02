import 'package:flutter_test/flutter_test.dart';
import 'package:nephora_app/authentication/login_page.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Login page renders cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Nomor Rekam Medis'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
  });
}
