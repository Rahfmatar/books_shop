import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/screens/splash_screen.dart';

void main() {
  testWidgets('BORA Splash Screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('BORA'), findsOneWidget);
    expect(find.text('مكتبة الكتب'), findsOneWidget);
    expect(find.text('جاري التحقق من الحساب...'), findsOneWidget);
  });
}
