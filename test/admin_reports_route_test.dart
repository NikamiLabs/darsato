import 'package:darsato/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('reports URL opens the reports view', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.defaultRouteNameTestValue = '/admin/reports';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(const DarsatoApp());
    await tester.pumpAndSettle();

    expect(find.text('ورود به مدیریت گزارش‌ها'), findsOneWidget);
  });
}
