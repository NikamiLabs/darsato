import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('companion sound preference persists', (tester) async {
    SharedPreferences.setMockInitialValues({});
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
                'type': 'choice',
                'variants': [
                  {
                    'prompt': 'سؤال',
                    'hint': 'راهنما',
                    'explanation': 'پاسخ',
                    'choices': ['۱', '۲'],
                    'answer': 0,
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
    await tester.tap(find.byTooltip('تنظیمات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صدای همراه'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('feedback_sound_enabled'), isFalse);
    await tester.tap(find.text('صدای همراه'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('feedback_sound_enabled'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
