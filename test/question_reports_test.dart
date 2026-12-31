import 'package:darsato/question_reports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'failed uploads stay queued and successful retries remove them',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var status = 503;
      final client = MockClient((request) async => http.Response('', status));
      final reports = QuestionReportService(prefs, client: client);
      final id = await reports.enqueue(
        chapterId: 'chapter_01',
        questionId: 'p4',
        variantIndex: 2,
        questionVersion: 13,
        issueType: 'image',
        message: '',
      );
      await reports.flush();
      expect(reports.isPending(id), isTrue);
      expect(reports.lastUploadError, 'HTTP 503');
      status = 201;
      await reports.flush();
      expect(reports.isPending(id), isFalse);
      expect(reports.lastUploadError, isNull);
      client.close();
    },
  );

  test('reports stay queued until the backend is configured', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final reports = QuestionReportService(prefs);
    final id = await reports.enqueue(
      chapterId: 'chapter_01',
      questionId: 'p4',
      variantIndex: 2,
      questionVersion: 13,
      issueType: 'image',
      message: '  تصویر واضح نیست  ',
    );
    expect(reports.isPending(id), isTrue);
    expect(reports.hasPending, isTrue);
    expect(
      prefs.getString('question_report_queue_v1'),
      contains('تصویر واضح نیست'),
    );
  });
}
