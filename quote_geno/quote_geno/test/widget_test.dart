// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quote_geno/main.dart';

void main() {
  testWidgets('shows a quote and changes it with the button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('New Quote'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);

    final initialQuotes = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where((text) => text.startsWith('- '))
        .toList();
    expect(initialQuotes, isNotEmpty);
    final firstQuote = initialQuotes.first;

    await tester.tap(find.text('New Quote'));
    await tester.pump(const Duration(milliseconds: 400));

    final updatedQuotes = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where((text) => text.startsWith('- '))
        .toList();
    expect(updatedQuotes, isNotEmpty);
    expect(updatedQuotes.any((text) => text != firstQuote), isTrue);
  });
}
