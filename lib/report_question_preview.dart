/// Returns the question's position in the chapter's practice sequence.
int? reportQuestionNumber({
  required Map<String, dynamic> chapter,
  required String questionId,
  required int questionVersion,
}) {
  if (chapter['version'] != questionVersion) return null;
  final items = [
    ...?chapter['practiceItems'] as List<dynamic>?,
    ...?chapter['questions'] as List<dynamic>?,
  ];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item is! Map<String, dynamic>) continue;
    final id = item['id'] as String? ?? '${chapter['id']}_item_$index';
    if (id == questionId) return index + 1;
  }
  return null;
}

/// Resolves the exact question variant referenced by a report.
///
/// Older reports may refer to a content version that is no longer bundled.
/// In that case the caller should show an unavailable state.
Map<String, dynamic>? reportQuestionPreview({
  required Map<String, dynamic> chapter,
  required String questionId,
  required int variantIndex,
  required int questionVersion,
}) {
  if (chapter['version'] != questionVersion || variantIndex < 0) return null;
  final chapterId = chapter['id'];
  final items = [
    ...?chapter['practiceItems'] as List<dynamic>?,
    ...?chapter['questions'] as List<dynamic>?,
  ];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item is! Map<String, dynamic>) continue;
    final id = item['id'] as String? ?? '${chapterId}_item_$index';
    if (id != questionId) continue;
    final variants = item['variants'];
    if (variants is List<dynamic>) {
      if (variantIndex >= variants.length) return null;
      final variant = variants[variantIndex];
      return variant is Map<String, dynamic> ? variant : null;
    }
    if (variantIndex == 0) return item;
    final alternates = item['alternates'];
    if (alternates is! List<dynamic> ||
        variantIndex > alternates.length ||
        variantIndex > 5) {
      return null;
    }
    final variant = alternates[variantIndex - 1];
    return variant is Map<String, dynamic> ? variant : null;
  }
  return null;
}
