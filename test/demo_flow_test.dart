import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanees_app/screens/splash_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SplashScreen loads and displays branding', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.text('Wanees'), findsOneWidget);
  });
}
