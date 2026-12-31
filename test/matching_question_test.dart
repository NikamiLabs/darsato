import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a connected shape can be selected and reassigned', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'feedback_helper_enabled': false});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DesignedPracticeScreen(
            profile: const LearnerProfile(nickname: 'دوست', companion: 'نیکا'),
            prefs: prefs,
            items: const [
              {
                'type': 'connectors',
                'variants': [
                  {
                    'prompt': 'اول کسر را بزن، بعد شکلش را',
                    'hint': 'راهنما',
                    'explanation': 'پاسخ',
                    'words': ['نصف', 'یک‌چهارم', 'سه‌چهارم'],
                    'degrees': [180, 90, 270],
                    'shapeOrder': [90, 270, 180],
                  },
                ],
              },
            ],
            bankVersion: 1,
            chapter: const ChapterSummary('test', 'آزمون', '', Icons.school, 1),
            onExit: () {},
            onFinish: (_, _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final shapes = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_MiniPie',
    );
    await tester.tap(find.text('نصف'));
    await tester.tap(shapes.at(0)); // Initially connect half to a quarter.
    await tester.tap(shapes.at(0)); // Select the existing connection.
    await tester.tap(shapes.at(2)); // Move half to the correct shape.
    await tester.tap(find.text('یک‌چهارم'));
    await tester.tap(shapes.at(0));
    await tester.tap(find.text('سه‌چهارم'));
    await tester.tap(shapes.at(1));
    await tester.tap(find.text('بررسی'));
    await tester.pump();
    expect(find.text('آفرین! درست بود.'), findsOneWidget);
  });
}
