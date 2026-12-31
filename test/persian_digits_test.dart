import 'package:darsato/persian_digits.dart';
import 'package:darsato/question_diagram.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats mixed digits without changing punctuation', () {
    expect(persianDigits('0۲:30 − ٤'), '۰۲:۳۰ − ۴');
    expect(persianDigits(-16), '-۱۶');
  });

  testWidgets('machine diagram uses Persian digits', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuestionDiagram(
            spec: {'type': 'machine', 'input': 16, 'operation': '−4'},
          ),
        ),
      ),
    );
    expect(find.text('۱۶'), findsOneWidget);
    expect(find.text('−۴'), findsOneWidget);
    expect(find.text('16'), findsNothing);
  });
}
