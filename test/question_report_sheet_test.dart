import 'package:darsato/question_reports.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('report sheet shows question position and submits selection', (
    tester,
  ) async {
    QuestionReportDraft? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showQuestionReportSheet(
                context,
                questionNumber: 2,
                questionCount: 15,
                onSubmit: (draft) async {
                  submitted = draft;
                  return true;
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال ۲ از ۱۵ · چه مشکلی دیدی؟'), findsOneWidget);
    await tester.ensureVisible(find.text('تصویر مشکل دارد'));
    await tester.tap(find.text('تصویر مشکل دارد'));
    await tester.enterText(find.byType(TextField), 'تصویر واضح نیست');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ارسال گزارش'));
    await tester.tap(find.text('ارسال گزارش'));
    await tester.pumpAndSettle();
    expect(submitted?.issueType, 'image');
    expect(submitted?.message, 'تصویر واضح نیست');
    expect(find.text('گزارش ارسال شد ✓'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('گزارش ارسال شد ✓'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });
}
