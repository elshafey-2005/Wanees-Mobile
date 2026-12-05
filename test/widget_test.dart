import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanees_app/main.dart';

void main() {
  testWidgets('WaneesApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WaneesApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
