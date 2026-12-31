import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'persian_digits.dart';

const questionReportsUrl =
    'https://gvzecocppqjdizmdombu.supabase.co/rest/v1/question_reports';
const questionReportsPublishableKey = String.fromEnvironment(
  'DARSATO_SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable_b0C5UGFovSsNrdlvXP7sUA_iQmAw4vI',
);

class QuestionReportService {
  QuestionReportService(this.prefs, {this.client});

  final SharedPreferences prefs;
  final http.Client? client;
  String? lastUploadError;
  static const _queueKey = 'question_report_queue_v1';
  static const _reportedQuestionsKey = 'question_reported_questions_v1';
  static const _publishableKey = questionReportsPublishableKey;
  static Future<void>? _inFlight;

  bool get configured => _publishableKey.isNotEmpty;
  bool get hasPending => _read().isNotEmpty;

  bool hasReportedQuestion(String chapterId, String questionId) {
    final key = _questionKey(chapterId, questionId);
    return (prefs.getStringList(_reportedQuestionsKey) ?? const []).contains(
          key,
        ) ||
        _read().any(
          (report) =>
              report['chapter_id'] == chapterId &&
              report['question_id'] == questionId,
        );
  }

  Future<void> markQuestionReported(String chapterId, String questionId) async {
    final keys = prefs.getStringList(_reportedQuestionsKey) ?? <String>[];
    final key = _questionKey(chapterId, questionId);
    if (keys.contains(key)) return;
    await prefs.setStringList(_reportedQuestionsKey, [...keys, key]);
  }

  String _questionKey(String chapterId, String questionId) =>
      '$chapterId::$questionId';

  List<Map<String, dynamic>> _read() {
    final raw = prefs.getString(_queueKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _write(List<Map<String, dynamic>> reports) async {
    await prefs.setString(_queueKey, jsonEncode(reports));
  }

  Future<String> enqueue({
    required String chapterId,
    required String questionId,
    required int variantIndex,
    required int questionVersion,
    required String issueType,
    required String message,
    String schoolLevel = 'سوم',
    String course = 'ریاضی',
  }) async {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final id =
        '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
    final reports = _read()
      ..add({
        'id': id,
        'chapter_id': chapterId,
        'question_id': questionId,
        'variant_index': variantIndex,
        'question_version': questionVersion,
        'school_level': schoolLevel,
        'course': course,
        'issue_type': issueType,
        'message': message.trim().isEmpty ? null : message.trim(),
      });
    await _write(reports);
    return id;
  }

  bool isPending(String id) => _read().any((report) => report['id'] == id);

  Future<void> flush() {
    if (_publishableKey.isEmpty) return Future.value();
    return _inFlight ??= _sendPending().whenComplete(() => _inFlight = null);
  }

  Future<void> _sendPending() async {
    lastUploadError = null;
    for (final report in _read()) {
      try {
        final post = client?.post ?? http.post;
        final response = await post(
          Uri.parse(questionReportsUrl),
          headers: {
            'apikey': _publishableKey,
            'Content-Type': 'application/json',
            'Prefer': 'return=minimal',
          },
          body: jsonEncode(report),
        ).timeout(const Duration(seconds: 10));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          lastUploadError = 'HTTP ${response.statusCode}';
          debugPrint('Question report upload failed: $lastUploadError');
          continue;
        }
        await _write(
          _read().where((item) => item['id'] != report['id']).toList(),
        );
      } on Exception catch (error) {
        lastUploadError = error.runtimeType.toString();
        debugPrint('Question report upload failed: $lastUploadError');
      }
    }
  }
}

class QuestionReportDraft {
  const QuestionReportDraft(this.issueType, this.message);
  final String issueType;
  final String message;
}

Future<void> showQuestionReportSheet(
  BuildContext context, {
  required int questionNumber,
  required int questionCount,
  required Future<bool> Function(QuestionReportDraft) onSubmit,
}) => showModalBottomSheet<QuestionReportDraft>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  barrierColor: Colors.black54,
  constraints: const BoxConstraints(maxWidth: 390),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  clipBehavior: Clip.antiAlias,
  builder: (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _QuestionReportSheet(
      questionNumber: questionNumber,
      questionCount: questionCount,
      onSubmit: onSubmit,
    ),
  ),
).then((_) {});

class _QuestionReportSheet extends StatefulWidget {
  const _QuestionReportSheet({
    required this.questionNumber,
    required this.questionCount,
    required this.onSubmit,
  });
  final int questionNumber, questionCount;
  final Future<bool> Function(QuestionReportDraft) onSubmit;
  @override
  State<_QuestionReportSheet> createState() => _QuestionReportSheetState();
}

class _QuestionReportSheetState extends State<_QuestionReportSheet> {
  static const issues = {
    'answer': 'پاسخ درست نیست',
    'image': 'تصویر مشکل دارد',
    'unclear': 'سؤال نامفهوم است',
    'options': 'گزینه‌ها مشکل دارند',
    'other': 'مورد دیگر',
  };
  String selected = 'answer';
  bool submitting = false;
  bool sent = false;
  Timer? _dismissTimer;
  final message = TextEditingController();

  Future<void> submit() async {
    if (sent) {
      Navigator.pop(context);
      return;
    }
    if (submitting) return;
    setState(() => submitting = true);
    try {
      final uploaded = await widget.onSubmit(
        QuestionReportDraft(selected, message.text),
      );
      if (!mounted) return;
      if (uploaded) {
        setState(() {
          sent = true;
          submitting = false;
        });
        _dismissTimer = Timer(const Duration(seconds: 3), () {
          if (mounted && ModalRoute.of(context)?.isCurrent == true) {
            Navigator.of(context).pop();
          }
        });
      } else {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ذخیرهٔ گزارش انجام نشد. دوباره امتحان کن.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff15324a);
    const muted = Color(0xff56707f);
    const teal = Color(0xff1f7a72);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Vazirmatn', color: ink),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: 40,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xffcfdada),
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'گزارش مشکل سؤال',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'سؤال ${persianDigits(widget.questionNumber)} از ${persianDigits(widget.questionCount)} · چه مشکلی دیدی؟',
                          style: const TextStyle(fontSize: 13, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    label: 'بستن',
                    button: true,
                    child: Material(
                      color: const Color(0xffeef3f3),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.pop(context),
                        child: const SizedBox.square(
                          dimension: 44,
                          child: Center(
                            child: Text(
                              '×',
                              style: TextStyle(fontSize: 22, color: ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final entry in issues.entries) ...[
                Semantics(
                  button: true,
                  selected: selected == entry.key,
                  child: Material(
                    color: selected == entry.key
                        ? const Color(0xffe6f4f2)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        width: 2,
                        color: selected == entry.key
                            ? teal
                            : const Color(0xffdbe5e5),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: submitting || sent
                          ? null
                          : () => setState(() => selected = entry.key),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 50),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected == entry.key
                                        ? teal
                                        : const Color(0xff9db0b0),
                                    width: selected == entry.key ? 6 : 2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              const Text(
                'توضیح بیشتر (اختیاری)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: message,
                enabled: !sent && !submitting,
                maxLines: 3,
                maxLength: 500,
                style: const TextStyle(fontSize: 14, color: ink),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'مثلاً: جواب درست در گزینه‌ها نیست',
                  hintStyle: TextStyle(fontSize: 14, color: muted),
                  filled: true,
                  fillColor: Color(0xfff7faf9),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide(color: Color(0xffc5d3d3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide(color: Color(0xffc5d3d3)),
                  ),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${persianDigits(message.text.length)} / ۵۰۰',
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: submitting ? null : submit,
                  child: Text(sent ? 'گزارش ارسال شد ✓' : 'ارسال گزارش'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
