import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cash_mobile/main.dart';

Future<void> _pumpUntil(WidgetTester tester, Finder finder, {int attempts = 80}) async {
  for (var i = 0; i < attempts; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw StateError('Не дождались виджета: ' + finder.toString());
}

void main() {
  testWidgets('Экран входа: два поля, демо-доступы, кнопка входа', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CashMobileApp());
    await _pumpUntil(tester, find.byType(TextField));

    expect(find.text('Демо-доступы'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('cashier.a'), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
  });
}
