import 'dart:convert';

import 'package:darsato/admin_reports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final row = <String, dynamic>{
    'id': 'report-1',
    'chapter_id': 'chapter_01',
    'question_id': 'q2',
    'variant_index': 1,
    'question_version': 13,
    'issue_type': 'answer',
    'message': 'Please check',
    'status': 'new',
  };
  final url = Uri.parse('https://example.test/rest/v1/question_reports');

  test('loads report fields from the table', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.queryParameters['order'], 'created_at.desc,id.desc');
      return http.Response(jsonEncode([row]), 200);
    });
    final reports = await AdminReportsRepository(client, url).load();
    expect(reports.single.questionId, 'q2');
    expect(reports.single.variantIndex, 1);
    expect(reports.single.status, ReportStatus.newReport);
    expect(reports.single.message, 'Please check');
    client.close();
  });

  test('updates a single report status', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.queryParameters['id'], 'eq.report-1');
      expect(jsonDecode(request.body), {'status': 'resolved'});
      return http.Response(
        jsonEncode([
          {...row, 'status': 'resolved'},
        ]),
        200,
      );
    });
    await AdminReportsRepository(
      client,
      url,
    ).updateStatus('report-1', ReportStatus.resolved);
    client.close();
  });

  test('reports unsuccessful updates', () async {
    final client = MockClient((_) async => http.Response('[]', 200));
    await expectLater(
      AdminReportsRepository(
        client,
        url,
      ).updateStatus('report-1', ReportStatus.reviewing),
      throwsException,
    );
    client.close();
  });
}
