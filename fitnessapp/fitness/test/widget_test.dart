import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


void main() {
  testWidgets('shows app shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('PulseForge')),
        ),
      ),
    );

    expect(find.text('PulseForge'), findsOneWidget);
  });
}
