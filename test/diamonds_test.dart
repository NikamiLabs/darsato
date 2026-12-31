import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const question = {
    'prompt': 'سؤال',
    'hint': 'راهنما',
    'explanation': 'پاسخ',
    'choices': ['پاسخ یک', 'پاسخ دو'],
    'answer': 0,
  };

  Future<void> showPractice(
    WidgetTester tester,
    SharedPreferences prefs, {
    int coins = 0,
    int diamonds = 0,
    VoidCallback? onExit,
  }) async {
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
                'variants': [question, question],
              },
              {
                'type': 'choice',
                'variants': [question],
              },
              {
                'type': 'choice',
                'variants': [question],
              },
            ],
            bankVersion: 1,
            chapter: const ChapterSummary('test', 'آزمون', '', Icons.school, 1),
            coinCount: coins,
            diamondCount: diamonds,
            onExit: onExit ?? () {},
            onFinish: (_, _) {},
          ),
        ),
      ),
    );
  }

  testWidgets('coins require a first correct attempt without help', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await showPractice(tester, prefs);
    await tester.tap(find.text('پاسخ یک'));
    await tester.tap(find.text('بررسی'));
    await tester.pump(const Duration(seconds: 2));
    expect(prefs.getStringList('earned_coins'), ['test:0:0']);
    expect(prefs.getStringList('earned_diamonds'), isNull);

    await tester.tap(find.text('یکی دیگه مثل این'));
    await tester.pump();
    await tester.tap(find.text('همراه، کمکم کن'));
    await tester.pump();
    await tester.tap(find.text('پاسخ یک'));
    await tester.tap(find.text('بررسی'));
    await tester.pump(const Duration(seconds: 2));
    expect(prefs.getStringList('earned_coins'), ['test:0:0']);

    await tester.tap(find.text('سؤال بعدی'));
    await tester.pump();
    await tester.tap(find.text('پاسخ دو'));
    await tester.tap(find.text('بررسی'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('پاسخ یک'));
    await tester.tap(find.text('بررسی'));
    await tester.pump(const Duration(seconds: 2));
    expect(prefs.getStringList('earned_coins'), ['test:0:0']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('settings saves progress before returning to chapters', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var exited = false;
    await showPractice(tester, prefs, onExit: () => exited = true);
    await tester.tap(find.text('پاسخ یک'));
    await tester.tap(find.text('بررسی'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('سؤال بعدی'));
    await tester.pump();
    await tester.tap(find.byTooltip('تنظیمات'));
    await tester.pump();
    await tester.ensureVisible(find.text('بازگشت به فصل‌ها'));
    await tester.tap(find.text('بازگشت به فصل‌ها'));
    await tester.pump();
    expect(exited, isTrue);
    expect(prefs.getString('practice_test'), contains('"index":1'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('header caps counts and Me shows full totals', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await showPractice(tester, prefs, coins: 123, diamonds: 101);
    expect(find.text('۱۰۰+'), findsNWidgets(2));
    await tester.tap(find.text('۱۰۰+').first);
    await tester.pump();
    expect(find.text('۱۲۳ سکه'), findsOneWidget);
    expect(find.text('۱۰۱ الماس'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
