import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'persian_digits.dart';
import 'question_diagram.dart';
import 'question_reports.dart';
import 'report_question_preview.dart';

enum ReportStatus {
  newReport('new', 'جدید'),
  reviewing('reviewing', 'در حال بررسی'),
  resolved('resolved', 'حل‌شده'),
  ignored('ignored', 'نادیده گرفته‌شده');

  const ReportStatus(this.value, this.label);
  final String value;
  final String label;
}

const reportIssueLabels = {
  'answer': 'پاسخ درست نیست',
  'image': 'مشکل تصویر',
  'unclear': 'سؤال نامفهوم است',
  'options': 'مشکل گزینه‌ها',
  'other': 'مورد دیگر',
};

class AdminReport {
  const AdminReport({
    required this.id,
    required this.chapterId,
    required this.questionId,
    required this.variantIndex,
    required this.questionVersion,
    this.schoolLevel,
    this.course,
    required this.issueType,
    required this.status,
    this.message,
  });

  final String id, chapterId, questionId, issueType;
  final String? schoolLevel, course;
  final int variantIndex, questionVersion;
  final ReportStatus status;
  final String? message;

  factory AdminReport.fromJson(Map<String, dynamic> json) => AdminReport(
    id: json['id'] as String,
    chapterId: json['chapter_id'] as String,
    questionId: json['question_id'] as String,
    variantIndex: json['variant_index'] as int,
    questionVersion: json['question_version'] as int,
    schoolLevel: json['school_level'] as String?,
    course: json['course'] as String?,
    issueType: json['issue_type'] as String,
    status: ReportStatus.values.firstWhere(
      (status) => status.value == json['status'],
    ),
    message: json['message'] as String?,
  );
}

/// Data operations for a caller-provided HTTP client.
class AdminReportsRepository {
  const AdminReportsRepository(
    this.client,
    this.tableUrl, {
    this.headers = const {},
    this.accessToken,
  });
  final http.Client client;
  final Uri tableUrl;
  final Map<String, String> headers;
  final Future<String> Function()? accessToken;

  Future<Map<String, String>> _requestHeaders() async => {
    ...headers,
    if (accessToken != null) 'Authorization': 'Bearer ${await accessToken!()}',
  };

  Future<List<AdminReport>> load() async {
    final reports = <AdminReport>[];
    const pageSize = 500;
    for (var offset = 0; ; offset += pageSize) {
      final response = await client.get(
        tableUrl.replace(
          queryParameters: {
            'select': '*',
            'order': 'created_at.desc,id.desc',
            'limit': '$pageSize',
            'offset': '$offset',
          },
        ),
        headers: await _requestHeaders(),
      );
      if (response.statusCode != 200) {
        throw Exception('Reports request failed (${response.statusCode})');
      }
      final rows = jsonDecode(response.body) as List<dynamic>;
      reports.addAll(
        rows.cast<Map<String, dynamic>>().map(AdminReport.fromJson),
      );
      if (rows.length < pageSize) break;
    }
    return reports;
  }

  Future<void> updateStatus(String id, ReportStatus status) async {
    final response = await client.patch(
      tableUrl.replace(queryParameters: {'id': 'eq.$id'}),
      headers: {
        ...await _requestHeaders(),
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      },
      body: jsonEncode({'status': status.value}),
    );
    if (response.statusCode != 200 ||
        (jsonDecode(response.body) as List<dynamic>).length != 1) {
      throw Exception('Report update failed');
    }
  }

  Future<void> updateStatuses(List<String> ids, ReportStatus status) async {
    if (ids.isEmpty) return;
    final response = await client.patch(
      tableUrl.replace(queryParameters: {'id': 'in.(${ids.join(',')})'}),
      headers: {
        ...await _requestHeaders(),
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      },
      body: jsonEncode({'status': status.value}),
    );
    if (response.statusCode != 200 ||
        (jsonDecode(response.body) as List<dynamic>).length != ids.length) {
      throw Exception('Bulk report update failed');
    }
  }

  Future<void> deleteReports(List<String> ids) async {
    if (ids.isEmpty) return;
    final response = await client.delete(
      tableUrl.replace(queryParameters: {'id': 'in.(${ids.join(',')})'}),
      headers: {...await _requestHeaders(), 'Prefer': 'return=representation'},
    );
    if (response.statusCode != 200 ||
        (jsonDecode(response.body) as List<dynamic>).length != ids.length) {
      throw Exception('Bulk report delete failed');
    }
  }
}

/// Supabase password auth used by the private reports route.
class AdminAuthSession {
  AdminAuthSession(this.client, this.prefs);

  final http.Client client;
  final SharedPreferences prefs;

  static const _accessKey = 'admin_reports_access_token_v1';
  static const _refreshKey = 'admin_reports_refresh_token_v1';
  static const _expiresKey = 'admin_reports_expires_at_v1';

  String? get accessToken => prefs.getString(_accessKey);

  Future<void> signIn(String email, String password) async {
    final response = await client.post(
      _authUrl('token', {'grant_type': 'password'}),
      headers: {
        'apikey': questionReportsPublishableKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );
    if (response.statusCode != 200) {
      throw Exception('ورود انجام نشد. ایمیل و گذرواژه را بررسی کنید.');
    }
    await _store(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<String> validAccessToken() async {
    final token = accessToken;
    if (token == null) throw Exception('ابتدا وارد حساب شوید.');
    final expiresAt = prefs.getInt(_expiresKey) ?? 0;
    if (expiresAt > DateTime.now().millisecondsSinceEpoch + 60000) {
      return token;
    }
    final refreshToken = prefs.getString(_refreshKey);
    if (refreshToken == null) {
      await signOut();
      throw Exception('نشست پایان یافته است. دوباره وارد شوید.');
    }
    final response = await client.post(
      _authUrl('token', {'grant_type': 'refresh_token'}),
      headers: {
        'apikey': questionReportsPublishableKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'refresh_token': refreshToken}),
    );
    if (response.statusCode != 200) {
      await signOut();
      throw Exception('نشست پایان یافته است. دوباره وارد شوید.');
    }
    await _store(jsonDecode(response.body) as Map<String, dynamic>);
    return accessToken!;
  }

  Future<void> signOut() async {
    final token = accessToken;
    if (token != null) {
      try {
        await client.post(
          _authUrl('logout', const {}),
          headers: {
            'apikey': questionReportsPublishableKey,
            'Authorization': 'Bearer $token',
          },
        );
      } on Exception {
        // Clear the local session even when the network is unavailable.
      }
    }
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
    await prefs.remove(_expiresKey);
  }

  Future<void> _store(Map<String, dynamic> session) async {
    final expiresIn = session['expires_in'] as int? ?? 3600;
    await prefs.setString(_accessKey, session['access_token'] as String);
    await prefs.setString(_refreshKey, session['refresh_token'] as String);
    await prefs.setInt(
      _expiresKey,
      DateTime.now().millisecondsSinceEpoch + expiresIn * 1000,
    );
  }

  Uri _authUrl(String endpoint, Map<String, String> query) {
    final base = Uri.parse(questionReportsUrl);
    return base.replace(
      path: '/auth/v1/$endpoint',
      queryParameters: query.isEmpty ? null : query,
    );
  }
}

/// Owns the HTTP client for the reports route.
class AdminReportsRoute extends StatefulWidget {
  const AdminReportsRoute({super.key});

  @override
  State<AdminReportsRoute> createState() => _AdminReportsRouteState();
}

class _AdminReportsRouteState extends State<AdminReportsRoute> {
  final client = http.Client();
  late final Future<SharedPreferences> preferences =
      SharedPreferences.getInstance();

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SharedPreferences>(
    future: preferences,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const _AdminLoginPage(loadError: true);
      }
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final session = AdminAuthSession(client, snapshot.data!);
      return _AdminReportsGate(session: session, client: client);
    },
  );
}

class _AdminReportsGate extends StatefulWidget {
  const _AdminReportsGate({required this.session, required this.client});
  final AdminAuthSession session;
  final http.Client client;

  @override
  State<_AdminReportsGate> createState() => _AdminReportsGateState();
}

class _AdminReportsGateState extends State<_AdminReportsGate> {
  bool authenticated = false;
  bool checking = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final token = widget.session.accessToken;
    if (token != null) {
      try {
        await widget.session.validAccessToken();
        authenticated = true;
      } on Exception {
        authenticated = false;
      }
    }
    if (mounted) setState(() => checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!authenticated) {
      return _AdminLoginPage(
        session: widget.session,
        onSignedIn: () => setState(() => authenticated = true),
      );
    }
    return AdminReportsPage(
      repository: AdminReportsRepository(
        widget.client,
        Uri.parse(questionReportsUrl),
        headers: {'apikey': questionReportsPublishableKey},
        accessToken: widget.session.validAccessToken,
      ),
      onSignOut: () async {
        await widget.session.signOut();
        if (mounted) setState(() => authenticated = false);
      },
    );
  }
}

class _AdminLoginPage extends StatefulWidget {
  const _AdminLoginPage({
    this.session,
    this.onSignedIn,
    this.loadError = false,
  });
  final AdminAuthSession? session;
  final VoidCallback? onSignedIn;
  final bool loadError;

  @override
  State<_AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<_AdminLoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool submitting = false;
  bool obscure = true;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final session = widget.session;
    if (submitting || widget.onSignedIn == null || session == null) return;
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      await session.signIn(email.text, password.text);
      if (mounted) widget.onSignedIn!();
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.lock_outline, size: 40),
                  const SizedBox(height: 16),
                  Text(
                    'ورود به مدیریت گزارش‌ها',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  if (widget.loadError)
                    const Text(
                      'راه‌اندازی ورود انجام نشد. صفحه را دوباره بارگذاری کنید.',
                    ),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.username],
                    decoration: const InputDecoration(
                      labelText: 'ایمیل',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: obscure,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      labelText: 'گذرواژه',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: submitting || widget.onSignedIn == null
                        ? null
                        : submit,
                    child: submitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('ورود'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<Map<String, dynamic>?> loadReportPreview(AdminReport report) async {
  final assetPath = _reportChapterAsset(report.chapterId);
  if (assetPath == null) return null;
  try {
    final source = await rootBundle.loadString(assetPath);
    return reportQuestionPreview(
      chapter: jsonDecode(source) as Map<String, dynamic>,
      questionId: report.questionId,
      variantIndex: report.variantIndex,
      questionVersion: report.questionVersion,
    );
  } on FlutterError {
    return null;
  }
}

String? _reportChapterAsset(String id) {
  if (RegExp(r'^chapter_\d{2}$').hasMatch(id)) {
    return 'assets/grade3_math/$id.json';
  }
  if (RegExp(r'^farsi_chapter_\d{2}$').hasMatch(id)) {
    return 'assets/grade3_farsi/$id.json';
  }
  return null;
}

/// Report management view. The host supplies the repository and navigation.
class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({required this.repository, this.onSignOut, super.key});
  final AdminReportsRepository repository;
  final Future<void> Function()? onSignOut;

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  List<AdminReport> reports = [];
  Map<String, int> questionNumbers = {};
  String? chapter, issue, schoolLevel, course;
  ReportStatus? status;
  ReportStatus selectedStatus = ReportStatus.resolved;
  final Set<String> selectedIds = {};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.repository.load();
      final chapters = <String, Map<String, dynamic>>{};
      for (final id in result.map((r) => r.chapterId).toSet()) {
        final assetPath = _reportChapterAsset(id);
        if (assetPath == null) continue;
        try {
          final source = await rootBundle.loadString(assetPath);
          chapters[id] = jsonDecode(source) as Map<String, dynamic>;
        } on FlutterError {
          // Keep the report visible when its chapter is unavailable.
        }
      }
      final numbers = <String, int>{};
      for (final report in result) {
        final chapter = chapters[report.chapterId];
        if (chapter == null) continue;
        final number = reportQuestionNumber(
          chapter: chapter,
          questionId: report.questionId,
          questionVersion: report.questionVersion,
        );
        if (number != null) numbers[report.id] = number;
      }
      if (!mounted) return;
      setState(() {
        reports = result;
        questionNumbers = numbers;
        selectedIds.removeWhere(
          (id) => !result.any((report) => report.id == id),
        );
        chapter = null;
        issue = null;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'دریافت گزارش‌ها انجام نشد.';
      });
    }
  }

  Future<void> openReport(AdminReport report) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _ReportDetails(report: report, repository: widget.repository),
    );
    if (updated == true && mounted) await reload();
  }

  Future<void> applySelectedStatus() async {
    final ids = selectedIds.toList();
    try {
      await widget.repository.updateStatuses(ids, selectedStatus);
      if (!mounted) return;
      setState(selectedIds.clear);
      await reload();
    } catch (_) {
      if (mounted) {
        setState(() => error = 'تغییر وضعیت گزارش‌ها انجام نشد.');
      }
    }
  }

  Future<void> deleteSelected() async {
    final ids = selectedIds.toList();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف گزارش‌ها'),
        content: Text('حذف ${persianDigits(ids.length)} گزارش انتخاب‌شده؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.repository.deleteReports(ids);
      if (!mounted) return;
      setState(selectedIds.clear);
      await reload();
    } catch (_) {
      if (mounted) {
        setState(() => error = 'حذف گزارش‌ها انجام نشد.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapters = reports.map((r) => r.chapterId).toSet().toList()..sort();
    final issues = reports.map((r) => r.issueType).toSet().toList()..sort();
    final schoolLevels =
        reports.map((r) => r.schoolLevel).whereType<String>().toSet().toList()
          ..sort();
    final courses =
        reports.map((r) => r.course).whereType<String>().toSet().toList()
          ..sort();
    final filtered = reports
        .where(
          (r) =>
              (schoolLevel == null || r.schoolLevel == schoolLevel) &&
              (course == null || r.course == course) &&
              (chapter == null || r.chapterId == chapter) &&
              (issue == null || r.issueType == issue) &&
              (status == null || r.status == status),
        )
        .toList();
    final pending = reports
        .where(
          (r) =>
              r.status != ReportStatus.resolved &&
              r.status != ReportStatus.ignored,
        )
        .length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'مدیریت گزارش‌ها',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: 'بازخوانی',
                          onPressed: loading ? null : reload,
                          icon: const Icon(Icons.refresh),
                        ),
                        if (widget.onSignOut != null)
                          IconButton(
                            tooltip: 'خروج',
                            onPressed: widget.onSignOut,
                            icon: const Icon(Icons.logout),
                          ),
                      ],
                    ),
                    Text(
                      'گزارش‌های در انتظار رسیدگی: ${persianDigits(pending)}',
                    ),
                    if (selectedIds.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${persianDigits(selectedIds.length)} انتخاب‌شده',
                          ),
                          DropdownButton<ReportStatus>(
                            value: selectedStatus,
                            items: [
                              for (final s in ReportStatus.values)
                                DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => selectedStatus = value);
                              }
                            },
                          ),
                          FilledButton.tonal(
                            onPressed: applySelectedStatus,
                            child: const Text('اعمال وضعیت'),
                          ),
                          OutlinedButton.icon(
                            onPressed: deleteSelected,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('حذف'),
                          ),
                          TextButton(
                            onPressed: () => setState(selectedIds.clear),
                            child: const Text('لغو انتخاب'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DropdownButton<String>(
                          value: schoolLevel,
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('همه پایه‌ها'),
                            ),
                            for (final level in schoolLevels)
                              DropdownMenuItem(
                                value: level,
                                child: Text(level),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => schoolLevel = value),
                        ),
                        DropdownButton<String>(
                          value: course,
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('همه درس‌ها'),
                            ),
                            for (final item in courses)
                              DropdownMenuItem(value: item, child: Text(item)),
                          ],
                          onChanged: (value) => setState(() => course = value),
                        ),
                        DropdownButton<String>(
                          value: chapter,
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('همه فصل‌ها'),
                            ),
                            for (final c in chapters)
                              DropdownMenuItem(
                                value: c,
                                child: Text(_chapterLabel(c)),
                              ),
                          ],
                          onChanged: (v) => setState(() => chapter = v),
                        ),
                        DropdownButton<String>(
                          value: issue,
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('همه مشکلات'),
                            ),
                            for (final i in issues)
                              DropdownMenuItem(
                                value: i,
                                child: Text(reportIssueLabels[i] ?? i),
                              ),
                          ],
                          onChanged: (v) => setState(() => issue = v),
                        ),
                        DropdownButton<ReportStatus>(
                          value: status,
                          items: [
                            const DropdownMenuItem<ReportStatus>(
                              value: null,
                              child: Text('همه وضعیت‌ها'),
                            ),
                            for (final s in ReportStatus.values)
                              DropdownMenuItem(value: s, child: Text(s.label)),
                          ],
                          onChanged: (v) => setState(() => status = v),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            schoolLevel = null;
                            course = null;
                            chapter = null;
                            issue = null;
                            status = null;
                          }),
                          child: const Text('پاک کردن فیلترها'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (loading)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (error != null)
                      Expanded(child: Center(child: Text(error!)))
                    else if (filtered.isEmpty)
                      const Expanded(
                        child: Center(child: Text('گزارشی یافت نشد.')),
                      )
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('پایه')),
                                DataColumn(label: Text('درس')),
                                DataColumn(label: Text('فصل')),
                                DataColumn(label: Text('سؤال')),
                                DataColumn(label: Text('مشکل')),
                                DataColumn(label: Text('وضعیت')),
                                DataColumn(label: Text('جزئیات')),
                              ],
                              rows: [
                                for (final r in filtered)
                                  DataRow(
                                    selected: selectedIds.contains(r.id),
                                    onSelectChanged: (selected) {
                                      setState(() {
                                        if (selected == true) {
                                          selectedIds.add(r.id);
                                        } else {
                                          selectedIds.remove(r.id);
                                        }
                                      });
                                    },
                                    cells: [
                                      DataCell(
                                        Text(r.schoolLevel ?? '—'),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        Text(r.course ?? '—'),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        Text(_chapterLabel(r.chapterId)),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        Text(
                                          questionNumbers[r.id] == null
                                              ? r.questionId
                                              : persianDigits(
                                                  questionNumbers[r.id]!,
                                                ),
                                        ),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        Text(
                                          reportIssueLabels[r.issueType] ??
                                              r.issueType,
                                        ),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        _StatusBadge(r.status),
                                        onTap: () {},
                                      ),
                                      DataCell(
                                        IconButton(
                                          tooltip: 'مشاهده گزارش',
                                          onPressed: () => openReport(r),
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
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
    );
  }
}

String _chapterLabel(String id) {
  final match = RegExp(r'^(?:farsi_)?chapter_(\d+)$').firstMatch(id);
  return match == null
      ? id
      : 'فصل ${persianDigits(int.parse(match.group(1)!))}';
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final ReportStatus status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ReportStatus.newReport => Colors.amber,
      ReportStatus.reviewing => Colors.blue,
      ReportStatus.resolved => Colors.green,
      ReportStatus.ignored => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(status.label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _ReportDetails extends StatefulWidget {
  const _ReportDetails({required this.report, required this.repository});
  final AdminReport report;
  final AdminReportsRepository repository;
  @override
  State<_ReportDetails> createState() => _ReportDetailsState();
}

class _ReportDetailsState extends State<_ReportDetails> {
  late final Future<Map<String, dynamic>?> preview = loadReportPreview(
    widget.report,
  );
  late ReportStatus status = widget.report.status;
  bool saving = false;
  String? error;

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.repository.updateStatus(widget.report.id, status);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'ذخیره وضعیت انجام نشد.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: AlertDialog(
      title: const Text('جزئیات گزارش'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_chapterLabel(widget.report.chapterId)} · ${widget.report.questionId}',
              ),
              const SizedBox(height: 12),
              FutureBuilder<Map<String, dynamic>?>(
                future: preview,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LinearProgressIndicator();
                  }
                  final data = snapshot.data;
                  if (data == null) {
                    return const Text('نسخه دقیق این سؤال در دسترس نیست.');
                  }
                  final spec = data['visualSpec'];
                  final choices = data['choices'] as List<dynamic>? ?? [];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        data['prompt']?.toString() ?? '',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (spec is Map<String, dynamic>)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: QuestionDiagram(spec: spec),
                        ),
                      if ((data['visualText'] as String? ?? '').isNotEmpty)
                        Text(data['visualText'] as String),
                      for (var i = 0; i < choices.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '${persianDigits(i + 1)}. ${choices[i]}${data['answer'] == i ? ' ✓' : ''}',
                          ),
                        ),
                      if (data['explanation'] is String)
                        Text(data['explanation'] as String),
                    ],
                  );
                },
              ),
              const Divider(height: 24),
              Text(
                'نوع مشکل: ${reportIssueLabels[widget.report.issueType] ?? widget.report.issueType}',
              ),
              const SizedBox(height: 8),
              const Text('توضیح دانش‌آموز'),
              Text(
                widget.report.message?.trim().isNotEmpty == true
                    ? widget.report.message!
                    : 'توضیحی ثبت نشده است.',
              ),
              const SizedBox(height: 16),
              DropdownButton<ReportStatus>(
                value: status,
                items: [
                  for (final s in ReportStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: saving
                    ? null
                    : (s) {
                        if (s != null) setState(() => status = s);
                      },
              ),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('بستن'),
        ),
        FilledButton(
          onPressed: saving || status == widget.report.status ? null : save,
          child: const Text('ذخیره'),
        ),
      ],
    ),
  );
}
