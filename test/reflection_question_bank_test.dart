import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chapter 1 question 5 has one correct reflection per variant', () {
    final pack =
        jsonDecode(
              File('assets/grade3_math/chapter_01.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final question = (pack['questions'] as List)[4] as Map<String, dynamic>;
    final variants = [question, ...question['alternates'] as List];

    Set<String> points(List polygon, {bool reflect = false}) => {
      for (final point in polygon)
        '${reflect ? -(point[0] as int) : point[0]},${point[1]}',
    };

    expect(variants, hasLength(6));
    for (final variant in variants) {
      final spec = variant['visualSpec'] as Map<String, dynamic>;
      expect(spec['type'], 'reflectionChoice');
      final reflected = points(spec['source'] as List, reflect: true);
      final candidates = spec['candidates'] as List;
      final matching = [
        for (var i = 0; i < candidates.length; i++)
          if (points(candidates[i] as List).containsAll(reflected) &&
              points(candidates[i] as List).length == reflected.length)
            i,
      ];
      expect(matching, [variant['answer']]);
      expect(variant['choices'], hasLength(candidates.length));
    }
  });
}
