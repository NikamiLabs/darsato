import 'dart:convert';

import 'package:darsato/admin_reports.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('renders all reports returned by the repository', (tester) async {
    final client = MockClient((_) async => http.Response(
      jsonEncode([
        for (var i = 0; i < 4; i++)
          {
            'id': 'report-$i',
            'chapter_id': 'sample',
            'question_id': i == 1 ? 'p1' : 'clock_reading_01',
            'variant_index': 0,
            'question_version': 13,
            'issue_type': 'options',
            'status': 'new',
            'message': null,
          },
      ]),
      200,
    ));
    addTearDown(client.close);
    await tester.pumpWidget(MaterialApp(
      home: AdminReportsPage(
        repository: AdminReportsRepository(
          client,
          Uri.parse('https://example.test/reports'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(tester.widget<DataTable>(find.byType(DataTable)).rows, hasLength(4));
    expect(find.text('گزارش‌های در انتظار رسیدگی: ۴'), findsOneWidget);
    expect(find.text('گزارشی یافت نشد.'), findsNothing);
  });
}
