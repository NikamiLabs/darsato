import 'package:darsato/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Google sign-in section appears only in Settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: ProfileSettingsPage(
              profile: const LearnerProfile(
                nickname: 'دوست',
                companion: 'نیکا',
              ),
              prefs: prefs,
              diamondCount: 0,
              onBack: () {},
              onProfileChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ورود با گوگل'), findsNothing);
    await tester.tap(find.text('تنظیمات'));
    await tester.pumpAndSettle();
    expect(find.text('پیشرفتت در دستگاه‌های دیگر هم می‌ماند'), findsOneWidget);
    expect(find.text('ورود با گوگل'), findsOneWidget);
    await tester.tap(find.text('من'));
    await tester.pumpAndSettle();
    expect(find.text('ورود با گوگل'), findsNothing);
  });
}
