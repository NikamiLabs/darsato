import 'package:darsato/report_question_preview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final chapter = <String, dynamic>{
    'id': 'chapter_01',
    'version': 13,
    'practiceItems': [
      {
        'id': 'interactive',
        'variants': [
          {'prompt': 'Original'},
          {'prompt': 'Alternative'},
        ],
      },
    ],
    'questions': [
      {
        'id': 'q1',
        'prompt': 'First',
        'alternates': [
          {'prompt': 'Second'},
        ],
      },
      {'prompt': 'Unnamed'},
    ],
  };

  Map<String, dynamic>? lookup(String id, int variant, [int version = 13]) =>
      reportQuestionPreview(
        chapter: chapter,
        questionId: id,
        variantIndex: variant,
        questionVersion: version,
      );

  test('resolves interactive and choice variants', () {
    expect(lookup('interactive', 1)?['prompt'], 'Alternative');
    expect(lookup('q1', 0)?['prompt'], 'First');
    expect(lookup('q1', 1)?['prompt'], 'Second');
    expect(lookup('chapter_01_item_2', 0)?['prompt'], 'Unnamed');
    expect(
      reportQuestionNumber(
        chapter: chapter,
        questionId: 'q1',
        questionVersion: 13,
      ),
      2,
    );
  });

  test('does not substitute a different version or variant', () {
    expect(lookup('q1', 0, 12), isNull);
    expect(lookup('q1', 2), isNull);
    expect(lookup('interactive', -1), isNull);
    expect(lookup('missing', 0), isNull);
  });
}
