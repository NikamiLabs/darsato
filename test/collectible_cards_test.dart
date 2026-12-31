import 'package:darsato/collectible_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('new prices preserve previous purchases', () async {
    SharedPreferences.setMockInitialValues({
      'earned_coins': List.generate(50, (i) => 'question:$i'),
      'owned_collectible_cards': ['dolphin'],
    });
    final prefs = await SharedPreferences.getInstance();
    expect(collectibleCards.map((card) => card.price), [
      10,
      30,
      60,
      100,
      150,
      210,
      280,
      360,
      450,
      550,
    ]);
    expect(coinBalance(prefs), 35);
  });

  testWidgets('buying a card saves ownership and deducts coins once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'earned_coins': List.generate(12, (i) => 'question:$i'),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              child: CollectibleCollection(prefs: prefs, onChanged: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('جغد دانا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پشت کارت'));
    await tester.pumpAndSettle();
    expect(find.text('روی کارت'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('flip-card')));
    await tester.pumpAndSettle();
    expect(find.text('پشت کارت'), findsOneWidget);
    await tester.tap(find.text('خرید کارت'));
    await tester.pumpAndSettle();
    expect(ownedCards(prefs), {'owl'});
    expect(coinBalance(prefs), 2);
    expect(find.text('کارت برای توست'), findsOneWidget);
    await tester.tap(find.text('بستن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دلفین باهوش'));
    await tester.pumpAndSettle();
    expect(find.text('سکه کافی نیست'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'خرید کارت'))
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
