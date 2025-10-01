// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:exercicio4/main.dart';

void main() {
  testWidgets('Renderiza título da Calculadora de IMC', (WidgetTester tester) async {
    // Constrói o app e dispara um frame.
    await tester.pumpWidget(const IMCApp());

    // Verifica se o título está visível.
    expect(find.text('Calculadora de IMC'), findsOneWidget);
  });
}
