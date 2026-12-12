import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_calculator/main.dart';

void main() {
  testWidgets('calculates addition', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const Key('button_1')));
    await tester.tap(find.byKey(const Key('button_2')));
    await tester.tap(find.byKey(const Key('button_+')));
    await tester.tap(find.byKey(const Key('button_7')));
    await tester.tap(find.byKey(const Key('button_=')));
    await tester.pumpAndSettle();

    expect(_displayValue(tester), '19');
  });

  testWidgets('handles negative second operand', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const Key('button_8')));
    await tester.tap(find.byKey(const Key('button_+')));
    await tester.tap(find.byKey(const Key('button_±')));
    await tester.tap(find.byKey(const Key('button_2')));
    await tester.tap(find.byKey(const Key('button_=')));
    await tester.pumpAndSettle();

    expect(_displayValue(tester), '6');
  });

  testWidgets('shows an error for division by zero and recovers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const Key('button_8')));
    await tester.tap(find.byKey(const Key('button_÷')));
    await tester.tap(find.byKey(const Key('button_0')));
    await tester.tap(find.byKey(const Key('button_=')));
    await tester.pumpAndSettle();

    expect(_displayValue(tester), 'Error');

    await tester.tap(find.byKey(const Key('button_5')));
    await tester.pumpAndSettle();

    expect(_displayValue(tester), '5');
  });
}

String? _displayValue(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('calculator_display'))).data;
}
