import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('chapter map locks future chapters and opens available ones', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    String? opened;
    var meOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DesignedCourseMapScreen(
            prefs: prefs,
            profile: const LearnerProfile(nickname: 'دوست', companion: 'نیکا'),
            downloaded: const {},
            completed: const {'chapter_01'},
            installing: const {},
            diamondCount: 1,
            onChapterTap: (chapter) => opened = chapter.id,
            onInstallAll: () {},
            onSettings: () {},
            onMe: () => meOpened = true,
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('شروع فصل'));
    await tester.tap(find.text('شروع فصل'));
    expect(opened, 'chapter_02');
    expect(find.text('با ۲ الماس باز می‌شود'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('الماس‌های من')));
    expect(meOpened, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
