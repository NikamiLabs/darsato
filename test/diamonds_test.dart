import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'solving an alternate saves one diamond and opens its profile card',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const question = {
        'prompt': 'سؤال',
        'hint': 'راهنما',
        'explanation': 'پاسخ',
        'choices': ['۱', '۲'],
        'answer': 0,
      };
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: DesignedPracticeScreen(
              profile: const LearnerProfile(
                nickname: 'دوست',
                companion: 'نیکا',
              ),
              prefs: prefs,
              items: const [
                {
                  'type': 'choice',
                  'variants': [question, question],
                },
              ],
              bankVersion: 1,
              chapter: const ChapterSummary(
                'test',
                'آزمون',
                '',
                Icons.school,
                1,
              ),
              onExit: () {},
              onFinish: (_, _) {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('۱'));
      await tester.tap(find.text('بررسی'));
      await tester.pump(const Duration(seconds: 2));
      expect(prefs.getStringList('earned_diamonds'), isNull);
      await tester.tap(find.text('یکی دیگه مثل این'));
      await tester.pump();
      await tester.tap(find.text('۱'));
      await tester.tap(find.text('بررسی'));
      await tester.pump(const Duration(seconds: 2));
      expect(prefs.getStringList('earned_diamonds'), ['test:0:1']);
      await tester.tap(find.byTooltip('تنظیمات'));
      await tester.pump();
      expect(find.text('همراه'), findsOneWidget);
      await tester.tap(find.text('من'));
      await tester.pump();
      expect(find.text('ورود با گوگل'), findsOneWidget);
      expect(find.text('الماس‌های من'), findsOneWidget);
      expect(find.text('۱'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
