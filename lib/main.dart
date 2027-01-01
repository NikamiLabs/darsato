import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin_reports.dart';
import 'question_diagram.dart';
import 'question_reports.dart';
import 'collectible_cards.dart';
import 'persian_digits.dart';
import 'feedback_voice.dart';
import 'github_release.dart';

const _ink = Color(0xFF17324D);
const _blue = Color(0xFF5FD4F4);
const _teal = Color(0xFF1FA6A0);
const _gold = Color(0xFFF6B73C);
const _paper = Color(0xFFFAF9F5);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  usePathUrlStrategy();
  runApp(const DarsatoApp());
}

class DarsatoApp extends StatelessWidget {
  const DarsatoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'درساتو',
    builder: (context, child) {
      final size = MediaQuery.sizeOf(context);
      if (kIsWeb &&
          size.width > size.height &&
          size.width < 1100 &&
          size.shortestSide < 700) {
        return const _PortraitOrientationPrompt();
      }
      return child ?? const SizedBox.shrink();
    },
    routes: {'/admin/reports': (_) => const AdminReportsRoute()},
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      scaffoldBackgroundColor: _paper,
      colorScheme: ColorScheme.fromSeed(seedColor: _teal),
      textTheme: ThemeData.light().textTheme.apply(
        fontFamily: 'Vazirmatn',
        bodyColor: _ink,
        displayColor: _ink,
      ),
    ),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: kDebugMode && Uri.base.queryParameters['preview'] == 'clock'
          ? const ClockQuestionPreview()
          : const DarsatoRoot(),
    ),
  );
}

class _PortraitOrientationPrompt extends StatelessWidget {
  const _PortraitOrientationPrompt();

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.screen_rotation_rounded,
                  size: 64,
                  color: _teal,
                ),
                const SizedBox(height: 18),
                const Text(
                  'لطفاً صفحه را عمودی کن',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                const Text(
                  'برای دیدن درست تمرین‌ها، گوشی را به حالت عمودی برگردان.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.7, color: _ink),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ChapterSummary {
  const ChapterSummary(
    this.id,
    this.title,
    this.subtitle,
    this.icon,
    this.size, {
    this.course = 'ریاضی',
  });
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final int size;
  final String course;
}

const _mathChapters = <ChapterSummary>[
  ChapterSummary(
    'chapter_01',
    'الگوها',
    'شمارش، ماشین عدد، ساعت و تقارن',
    Icons.auto_awesome_rounded,
    3,
  ),
  ChapterSummary(
    'chapter_02',
    'عددهای چهاررقمی',
    'هزار، ارزش مکانی، پول و تقریب',
    Icons.pin_rounded,
    2,
  ),
  ChapterSummary(
    'chapter_03',
    'عددهای کسری',
    'کسرها در شکل و اندازه‌گیری',
    Icons.pie_chart_rounded,
    2,
  ),
  ChapterSummary(
    'chapter_04',
    'ضرب و تقسیم',
    'دسته‌های مساوی و محاسبه',
    Icons.grid_view_rounded,
    1,
  ),
  ChapterSummary(
    'chapter_05',
    'محیط و مساحت',
    'خط، دور شکل و اندازهٔ سطح',
    Icons.crop_square_rounded,
    1,
  ),
  ChapterSummary(
    'chapter_06',
    'جمع و تفریق',
    'عددها را مقایسه و حساب کن',
    Icons.calculate_rounded,
    1,
  ),
  ChapterSummary(
    'chapter_07',
    'آمار و احتمال',
    'داده‌ها، نمودار و شانس',
    Icons.bar_chart_rounded,
    2,
  ),
  ChapterSummary(
    'chapter_08',
    'ضرب عددها',
    'ضرب در ۱۰ و تقسیم با باقی‌مانده',
    Icons.functions_rounded,
    1,
  ),
];

const _farsiChapters = <ChapterSummary>[
  ChapterSummary(
    'farsi_chapter_01',
    'نهادها',
    'محله‌ی ما و زنگ ورزش',
    Icons.holiday_village_rounded,
    69,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_02',
    'بهداشت',
    'آسمان آبی و آواز گنجشک',
    Icons.health_and_safety_rounded,
    88,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_03',
    'اخلاق فردی و اجتماعی',
    'بلدرچین، فداکاران و کار نیک',
    Icons.volunteer_activism_rounded,
    100,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_04',
    'راه زندگی',
    'از همه مهربان‌تر و بوی نرگس',
    Icons.route_rounded,
    66,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_05',
    'هنر و ادب',
    'یار مهربان، نویسنده و شاعر',
    Icons.auto_stories_rounded,
    112,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_06',
    'ایران من',
    'ایران عزیز و ایران آباد',
    Icons.flag_rounded,
    74,
    course: 'فارسی',
  ),
  ChapterSummary(
    'farsi_chapter_07',
    'طبیعت',
    'دریا، جنگل و چشم‌های آسمان',
    Icons.forest_rounded,
    93,
    course: 'فارسی',
  ),
];

const _chapters = _mathChapters;

class LearnerProfile {
  const LearnerProfile({
    required this.nickname,
    required this.companion,
    this.grade = 'سوم',
    this.course = 'ریاضی',
  });
  final String nickname;
  final String companion;
  final String grade;
  final String course;

  Map<String, String> toJson() => {
    'nickname': nickname,
    'companion': companion,
    'grade': grade,
    'course': course,
  };
  factory LearnerProfile.fromJson(Map<String, dynamic> json) => LearnerProfile(
    nickname: json['nickname'] as String? ?? 'دوست من',
    companion: json['companion'] as String? ?? 'نیکا',
    grade: json['grade'] as String? ?? 'سوم',
    course: json['course'] as String? ?? 'ریاضی',
  );
}

class Question {
  const Question({
    required this.id,
    required this.skill,
    required this.visual,
    required this.visualText,
    required this.prompt,
    required this.hint,
    required this.explanation,
    required this.choices,
    required this.answer,
  });
  final String id;
  final String skill;
  final String visual;
  final String visualText;
  final String prompt;
  final String hint;
  final String explanation;
  final List<String> choices;
  final int answer;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'] as String,
    skill: json['skill'] as String,
    visual: json['visual'] as String? ?? 'none',
    visualText: persianDigits(json['visualText'] as String? ?? ''),
    prompt: persianDigits(json['prompt'] as String),
    hint: persianDigits(json['hint'] as String),
    explanation: persianDigits(json['explanation'] as String),
    choices: (json['choices'] as List<dynamic>)
        .cast<String>()
        .map(persianDigits)
        .toList(),
    answer: json['answer'] as int,
  );
}

class DarsatoRoot extends StatefulWidget {
  const DarsatoRoot({super.key});

  @override
  State<DarsatoRoot> createState() => _DarsatoRootState();
}

class _DarsatoRootState extends State<DarsatoRoot> {
  List<ChapterSummary> get _chapters =>
      _profile?.course == 'فارسی' ? _farsiChapters : _mathChapters;

  String _assetPath(ChapterSummary chapter) =>
      'assets/${chapter.course == 'فارسی' ? 'grade3_farsi' : 'grade3_math'}/${chapter.id}.json';

  SharedPreferences? _prefs;
  int get _diamondCount =>
      _chapters.where((chapter) => _completed.contains(chapter.id)).length;
  int get _coinCount => _prefs == null ? 0 : coinBalance(_prefs!);
  LearnerProfile? _profile;
  final Set<String> _downloaded = {};
  final Set<String> _completed = {};
  final Set<String> _installing = {};
  bool _loading = true;
  String? _activeChapter;
  List<Question> _questions = const [];
  int _questionIndex = 0;
  int? _selection;
  int _attempts = 0;
  int _score = 0;
  int _missionTotal = 0;
  List<Map<String, dynamic>> _practiceItems = [];
  int _practiceVersion = 0;
  int _contentVersion = 0;
  String? _feedback;
  bool _answerCorrect = false;
  String? _reaction;
  Timer? _reactionTimer;
  bool _showReward = false;
  bool _showSettings = false;
  bool _openMeTab = false;

  @override
  void initState() {
    super.initState();
    _loadLocalState();
  }

  Future<void> _loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString('learner_profile');
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _profile = profileJson == null
          ? null
          : LearnerProfile.fromJson(
              jsonDecode(profileJson) as Map<String, dynamic>,
            );
      _downloaded.addAll(
        prefs.getStringList('downloaded_chapters') ?? const [],
      );
      _completed.addAll(prefs.getStringList('completed_chapters') ?? const []);
    });
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    final activeId = prefs.getString('active_chapter');
    if (_profile != null &&
        activeId != null &&
        _downloaded.contains(activeId)) {
      final chapter = _chapters.where((item) => item.id == activeId);
      if (chapter.isNotEmpty) await _startChapter(chapter.first);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _finishOnboarding(LearnerProfile profile) async {
    final prefs = _prefs!;
    await prefs.setString('learner_profile', jsonEncode(profile.toJson()));
    if (!mounted) return;
    setState(() => _profile = profile);
    if (!_downloaded.contains(_chapters.first.id)) {
      await _installChapter(_chapters.first);
    }
  }

  Future<void> _installChapter(ChapterSummary chapter) async {
    if (_installing.contains(chapter.id) || _downloaded.contains(chapter.id)) {
      return;
    }
    setState(() => _installing.add(chapter.id));
    try {
      final source = await rootBundle.loadString(_assetPath(chapter));
      final parsed = jsonDecode(source) as Map<String, dynamic>;
      final questions = parsed['questions'] as List<dynamic>;
      if (questions.isEmpty) {
        throw const FormatException('Chapter pack has no questions');
      }
      await _prefs!.setString('chapter_pack_${chapter.id}', source);
      _downloaded.add(chapter.id);
      await _prefs!.setStringList('downloaded_chapters', _downloaded.toList());
    } catch (_) {
      _showMessage('ذخیرهٔ بسته انجام نشد. دوباره تلاش کن.');
    } finally {
      if (mounted) setState(() => _installing.remove(chapter.id));
    }
  }

  Future<void> _installAll() async {
    for (final chapter in _chapters) {
      await _installChapter(chapter);
    }
  }

  Future<void> _startChapter(ChapterSummary chapter) async {
    if (!_downloaded.contains(chapter.id)) {
      await _installChapter(chapter);
      if (!_downloaded.contains(chapter.id)) return;
    }
    var source = _prefs!.getString('chapter_pack_${chapter.id}');
    if (source == null) return;
    var pack = jsonDecode(source) as Map<String, dynamic>;
    // Refresh installed packs when the bundled question bank has a newer version.
    try {
      final bundled = await rootBundle.loadString(_assetPath(chapter));
      final bundledPack = jsonDecode(bundled) as Map<String, dynamic>;
      if ((bundledPack['version'] as int? ?? 0) >
          (pack['version'] as int? ?? 0)) {
        await _prefs!.setString('chapter_pack_${chapter.id}', bundled);
        source = bundled;
        pack = bundledPack;
      }
    } on Exception {
      // Continue using the installed copy if the bundled pack is unavailable.
    }
    final questionData = pack['questions'] as List<dynamic>;
    final interactiveItems = (pack['practiceItems'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final choiceItems = questionData.cast<Map<String, dynamic>>().map((
      question,
    ) {
      final alternatives = (question['alternates'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      return <String, dynamic>{
        if (question['id'] != null) 'id': question['id'],
        'type': question['type'] as String? ?? 'choice',
        'variants': [question, ...alternatives.take(5)],
      };
    });
    final practiceItems = [...interactiveItems, ...choiceItems];
    await _prefs!.setString('active_chapter', chapter.id);
    if (!mounted) return;
    setState(() {
      _activeChapter = chapter.id;
      _practiceItems = practiceItems;
      _practiceVersion =
          pack['progressVersion'] as int? ?? pack['version'] as int? ?? 0;
      _contentVersion = pack['version'] as int? ?? 0;
      _questions = questionData
          .cast<Map<String, dynamic>>()
          .where((item) => item['choices'] is List && item['answer'] is int)
          .map(Question.fromJson)
          .toList();
      _questionIndex = 0;
      _selection = null;
      _attempts = 0;
      _score = 0;
      _feedback = null;
      _answerCorrect = false;
      _showReward = false;
    });
  }

  void _checkAnswer() {
    if (_selection == null) return;
    final question = _questions[_questionIndex];
    final correct = _selection == question.answer;
    setState(() {
      _attempts++;
      _answerCorrect = correct;
      _reaction = correct ? 'happy' : 'sad';
      if (correct) {
        _score++;
        _feedback = 'آفرین! درست جواب دادی.';
      } else if (_attempts == 1) {
        _feedback = 'دوباره فکر کن. یک راهنمایی داری.';
      } else {
        _feedback = question.explanation;
      }
    });
    _reactionTimer?.cancel();
    _reactionTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _reaction = null);
    });
  }

  @override
  void dispose() {
    _reactionTimer?.cancel();
    super.dispose();
  }

  Future<void> _advanceQuestion() async {
    if (_questionIndex + 1 < _questions.length) {
      setState(() {
        _questionIndex++;
        _selection = null;
        _attempts = 0;
        _feedback = null;
        _answerCorrect = false;
      });
      return;
    }
    _completed.add(_activeChapter!);
    await _prefs!.setStringList('completed_chapters', _completed.toList());
    setState(() => _showReward = true);
  }

  void _returnToMap() {
    _prefs?.remove('active_chapter');
    setState(() {
      _activeChapter = null;
      _showReward = false;
    });
  }

  Future<void> _completeDesignedMission(int score, int total) async {
    _completed.add(_activeChapter!);
    await _prefs!.setStringList('completed_chapters', _completed.toList());
    await _prefs!.remove('practice_${_activeChapter!}');
    await _prefs!.remove('active_chapter');
    if (!mounted) return;
    setState(() {
      _score = score;
      _missionTotal = total;
      _showReward = true;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _updateProfile(LearnerProfile profile) {
    _prefs!.setString('learner_profile', jsonEncode(profile.toJson()));
    if (mounted) setState(() => _profile = profile);
  }

  void _changeCourse(String course) {
    final profile = _profile;
    if (profile == null || profile.course == course) return;
    _updateProfile(
      LearnerProfile(
        nickname: profile.nickname,
        companion: profile.companion,
        grade: profile.grade,
        course: course,
      ),
    );
  }

  void _openSettings({bool me = false}) {
    setState(() {
      _openMeTab = me;
      _showSettings = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SplashScreen();
    if (_profile == null) {
      return DesignedOnboardingScreen(onComplete: _finishOnboarding);
    }
    if (_showSettings) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: SizedBox(
              width: 390,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: ProfileSettingsPage(
                  profile: _profile!,
                  prefs: _prefs!,
                  diamondCount: _diamondCount,
                  coinCount: _coinCount,
                  initialMeTab: _openMeTab,
                  onProfileChanged: _updateProfile,
                  onBack: () => setState(() => _showSettings = false),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (_showReward) {
      return DesignedRewardScreen(
        nickname: _profile!.nickname,
        score: _score,
        total: _missionTotal,
        chapter: _chapters.firstWhere((item) => item.id == _activeChapter),
        onContinue: _returnToMap,
      );
    }
    if (_activeChapter != null && _questions.isNotEmpty) {
      return DesignedPracticeScreen(
        profile: _profile!,
        prefs: _prefs!,
        items: _practiceItems,
        bankVersion: _practiceVersion,
        contentVersion: _contentVersion,
        diamondCount: _diamondCount,
        coinCount: _coinCount,
        onProfileChanged: _updateProfile,
        chapter: _chapters.firstWhere((item) => item.id == _activeChapter),
        onExit: _returnToMap,
        onFinish: _completeDesignedMission,
      );
    }
    return DesignedCourseMapScreen(
      prefs: _prefs!,
      profile: _profile!,
      chapters: _chapters,
      completed: _completed,
      diamondCount: _diamondCount,
      onSettings: () => _openSettings(),
      onMe: () => _openSettings(me: true),
      onCourseChanged: _changeCourse,
      installing: _installing,
      onChapterTap: _startChapter,
      onInstallAll: _installAll,
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onComplete, super.key});
  final ValueChanged<LearnerProfile> onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  final _companions = const [
    'روباه دانا',
    'خرس کوچولو',
    'گربهٔ کنجکاو',
    'جغد باهوش',
  ];
  String _companion = 'روباه دانا';
  int _step = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            color: const Color(0xFFE6F5FB),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandMark(),
                const SizedBox(height: 22),
                OnboardingProgress(step: _step),
                const SizedBox(height: 26),
                Expanded(child: _step == 0 ? _identityStep() : _courseStep()),
                PrimaryButton(
                  label: _step == 0 ? 'بعدی' : 'بزن بریم',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (_step == 0) {
                      setState(() => _step = 1);
                    } else {
                      final nickname = _name.text.trim().isEmpty
                          ? 'دوست من'
                          : _name.text.trim();
                      widget.onComplete(
                        LearnerProfile(
                          nickname: nickname,
                          companion: _companion,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _identityStep() => ListView(
    children: [
      const Text(
        'سلام! اسمت رو بهمون می‌گی؟',
        style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 10),
      const Text(
        'یه همراه انتخاب کن تا توی ماموریت‌ها کنارت باشه.',
        style: TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF627486)),
      ),
      const SizedBox(height: 24),
      const Text(
        'اسم یا لقب تو',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _name,
        maxLength: 20,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: 'مثلاً نیک',
          filled: true,
          fillColor: Colors.white,
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFC5DDE8), width: 2),
          ),
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'همراهت رو انتخاب کن',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _companions.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.65,
        ),
        itemBuilder: (context, index) {
          final selected = _companion == _companions[index];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _companion = _companions[index]),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? _gold : const Color(0xFFDDE6EA),
                  width: selected ? 3 : 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CompanionPortrait(
                    companion: _companions[index],
                    mood: CompanionMood.neutral,
                    size: 68,
                  ),
                  Text(
                    _companions[index],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );

  Widget _courseStep() => ListView(
    children: [
      const Text(
        'از کجا شروع کنیم؟',
        style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 10),
      const Text(
        'پایه و درس رو انتخاب کن. ریاضی و فارسیِ سوم آماده‌اند.',
        style: TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF627486)),
      ),
      const SizedBox(height: 26),
      const Text('پایه', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F7FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _teal, width: 2),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: _teal),
            SizedBox(width: 12),
            Text(
              'پایهٔ سوم دبستان',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      const Text('درس', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _gold, width: 2),
        ),
        child: const Row(
          children: [
            Icon(Icons.calculate_rounded, color: _teal),
            SizedBox(width: 12),
            Text(
              'ریاضی',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Spacer(),
            Icon(Icons.check_circle_rounded, color: _teal),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const NoteCard(
        icon: Icons.download_for_offline_rounded,
        text:
            'بسته‌های درس را می‌توانی ذخیره کنی و بعد بدون اینترنت تمرین کنی.',
      ),
    ],
  );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFF1E3A5F),
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              height: 165,
              child: CustomPaint(painter: BookGemPainter()),
            ),
            SizedBox(height: 22),
            Text(
              'درساتو',
              style: TextStyle(
                color: Colors.white,
                fontSize: 54,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'DARSATO',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: Color(0xFF8BE2F9),
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 6,
              ),
            ),
            SizedBox(height: 22),
            Text(
              'درس‌هایت را گنج کن',
              style: TextStyle(color: Colors.white, fontSize: 19),
            ),
          ],
        ),
      ),
    ),
  );
}

class OnboardingProgress extends StatelessWidget {
  const OnboardingProgress({required this.step, super.key});
  final int step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Text(
            'شروع یادگیری',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const Spacer(),
          Text(
            'مرحلهٔ ${_fa(step + 1)} از ۲',
            style: const TextStyle(
              color: Color(0xFF536B7D),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 9),
      Row(
        children: List.generate(
          2,
          (index) => Expanded(
            child: Container(
              margin: EdgeInsetsDirectional.only(end: index == 0 ? 6 : 0),
              height: 9,
              decoration: BoxDecoration(
                color: index <= step ? _teal : const Color(0xFFC8D9E2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 5),
      Row(
        children: [
          Text(
            'اسم و همراه',
            style: TextStyle(
              color: step == 0 ? _ink : const Color(0xFF71838E),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Text(
            'پایه و درس',
            style: TextStyle(
              color: step == 1 ? _ink : const Color(0xFF71838E),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ],
  );
}

class BookGemPainter extends CustomPainter {
  const BookGemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 220);
    final paint = Paint();
    void shape(Path path, Color color) {
      canvas.drawPath(path, paint..color = color);
    }

    shape(
      Path()
        ..moveTo(90, 20)
        ..lineTo(170, 20)
        ..lineTo(205, 62)
        ..lineTo(130, 139)
        ..lineTo(55, 62)
        ..close(),
      const Color(0xFF5FD4F4),
    );
    shape(
      Path()
        ..moveTo(90, 20)
        ..lineTo(170, 20)
        ..lineTo(130, 62)
        ..close(),
      const Color(0xFFE3FAFF),
    );
    shape(
      Path()
        ..moveTo(55, 62)
        ..lineTo(130, 62)
        ..lineTo(130, 139)
        ..close(),
      const Color(0xFF3BB8E0),
    );
    shape(
      Path()
        ..moveTo(20, 129)
        ..quadraticBezierTo(68, 112, 120, 153)
        ..lineTo(120, 202)
        ..quadraticBezierTo(70, 166, 20, 177)
        ..close(),
      Colors.white,
    );
    shape(
      Path()
        ..moveTo(240, 129)
        ..quadraticBezierTo(192, 112, 140, 153)
        ..lineTo(140, 202)
        ..quadraticBezierTo(190, 166, 240, 177)
        ..close(),
      Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(25, 184)
        ..quadraticBezierTo(69, 175, 120, 211)
        ..moveTo(235, 184)
        ..quadraticBezierTo(191, 175, 140, 211),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GemPainter extends CustomPainter {
  const GemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 240;
    final scaleY = size.height / 220;
    canvas.save();
    canvas.scale(scaleX, scaleY);
    _drawGemFace(canvas, const [
      Offset(60, 20),
      Offset(180, 20),
      Offset(230, 80),
      Offset(120, 205),
      Offset(10, 80),
    ], const Color(0xFF5FD4F4));
    _drawGemFace(canvas, const [
      Offset(60, 20),
      Offset(120, 80),
      Offset(10, 80),
    ], const Color(0xFFB5EEFC));
    _drawGemFace(canvas, const [
      Offset(180, 20),
      Offset(230, 80),
      Offset(120, 80),
    ], const Color(0xFF8BE2F9));
    _drawGemFace(canvas, const [
      Offset(60, 20),
      Offset(180, 20),
      Offset(120, 80),
    ], const Color(0xFFE3FAFF));
    _drawGemFace(canvas, const [
      Offset(10, 80),
      Offset(120, 80),
      Offset(120, 205),
    ], const Color(0xFF3BB8E0));
    canvas.restore();
  }

  void _drawGemFace(Canvas canvas, List<Offset> points, Color color) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CourseMapScreen extends StatelessWidget {
  const CourseMapScreen({
    required this.profile,
    required this.downloaded,
    required this.completed,
    required this.installing,
    required this.onChapterTap,
    required this.onInstallAll,
    required this.onResetProfile,
    super.key,
  });
  final LearnerProfile profile;
  final Set<String> downloaded;
  final Set<String> completed;
  final Set<String> installing;
  final ValueChanged<ChapterSummary> onChapterTap;
  final VoidCallback onInstallAll;
  final VoidCallback onResetProfile;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        const BrandMark(),
                        const Spacer(),
                        IconButton(
                          onPressed: onResetProfile,
                          tooltip: 'ویرایش مشخصات',
                          icon: const Icon(Icons.manage_accounts_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'سلام ${profile.nickname}!',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'همراهت ${profile.companion} آمادهٔ ماجراجوییه.',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF627486),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: _blue.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.calculate_rounded,
                              color: _blue,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ریاضی · پایهٔ سوم',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  '۸ فصل · تمرین‌های کوتاه و تعاملی',
                                  style: TextStyle(color: Color(0xFFD8E4EB)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'نقشهٔ یادگیری',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onInstallAll,
                          icon: const Icon(Icons.download_rounded, size: 19),
                          label: const Text('ذخیرهٔ همه'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ..._chapters.map(
                      (chapter) => ChapterTile(
                        chapter: chapter,
                        installed: downloaded.contains(chapter.id),
                        completed: completed.contains(chapter.id),
                        installing: installing.contains(chapter.id),
                        onTap: () => onChapterTap(chapter),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const NoteCard(
                      icon: Icons.wifi_off_rounded,
                      text:
                          'فصل‌های ذخیره‌شده بدون اینترنت باز می‌شوند. پیشرفتت هم روی همین دستگاه می‌ماند.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ChapterTile extends StatelessWidget {
  const ChapterTile({
    required this.chapter,
    required this.installed,
    required this.completed,
    required this.installing,
    required this.onTap,
    super.key,
  });
  final ChapterSummary chapter;
  final bool installed;
  final bool completed;
  final bool installing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: completed ? _teal : const Color(0xFFE1E8E9),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: completed
                    ? const Color(0xFFE2F6EF)
                    : const Color(0xFFEAF8FB),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(chapter.icon, color: completed ? _teal : _ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    chapter.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF647789),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_fa(chapter.size)} KB · ${completed
                        ? 'ماموریت انجام شد'
                        : installed
                        ? 'آمادهٔ آفلاین'
                        : 'برای ذخیره آفلاین'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: completed ? _teal : const Color(0xFF7D8D99),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (installing)
              const SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else
              Icon(
                installed
                    ? Icons.play_circle_fill_rounded
                    : Icons.download_for_offline_rounded,
                color: installed ? _teal : _ink,
                size: 29,
              ),
          ],
        ),
      ),
    ),
  );
}

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({
    required this.profile,
    required this.chapter,
    required this.questions,
    required this.questionIndex,
    required this.selection,
    required this.feedback,
    required this.answerCorrect,
    required this.reaction,
    required this.attempts,
    required this.score,
    required this.onSelect,
    required this.onCheck,
    required this.onAdvance,
    required this.onExit,
    super.key,
  });
  final LearnerProfile profile;
  final ChapterSummary chapter;
  final List<Question> questions;
  final int questionIndex;
  final int? selection;
  final String? feedback;
  final bool answerCorrect;
  final String? reaction;
  final int attempts;
  final int score;
  final ValueChanged<int> onSelect;
  final VoidCallback onCheck;
  final VoidCallback onAdvance;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final question = questions[questionIndex];
    final resolved = feedback != null && (answerCorrect || attempts >= 2);
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: onExit,
                            icon: const Icon(Icons.close_rounded),
                          ),
                          Expanded(
                            child: Text(
                              chapter.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1CB),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              '⭐ ${_fa(score)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: (questionIndex + 1) / questions.length,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE5ECEE),
                          color: _teal,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'پرسش ${_fa(questionIndex + 1)} از ${_fa(questions.length)} · ${question.skill}',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF687C8B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: ListView(
                          children: [
                            Text(
                              question.prompt,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                height: 1.55,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 14),
                            QuestionVisual(question: question),
                            const SizedBox(height: 16),
                            ...List.generate(
                              question.choices.length,
                              (index) => _ChoiceTile(
                                index: index,
                                label: question.choices[index],
                                selected: selection == index,
                                correct: resolved && index == question.answer,
                                wrong:
                                    feedback != null &&
                                    !answerCorrect &&
                                    selection == index,
                                onTap:
                                    feedback == null ||
                                        (feedback != null && !resolved)
                                    ? () => onSelect(index)
                                    : null,
                              ),
                            ),
                            if (feedback != null) ...[
                              const SizedBox(height: 8),
                              NoteCard(
                                icon: answerCorrect
                                    ? Icons.celebration_rounded
                                    : Icons.lightbulb_rounded,
                                text: answerCorrect
                                    ? feedback!
                                    : attempts == 1
                                    ? '${feedback!} ${question.hint}'
                                    : feedback!,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: feedback == null
                            ? 'بررسی پاسخ'
                            : resolved
                            ? 'ادامهٔ ماموریت'
                            : 'دوباره بررسی کن',
                        icon: feedback == null
                            ? Icons.check_rounded
                            : resolved
                            ? Icons.arrow_forward_rounded
                            : Icons.refresh_rounded,
                        onPressed: selection == null
                            ? null
                            : feedback == null
                            ? onCheck
                            : resolved
                            ? onAdvance
                            : onCheck,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'همراهت ${profile.companion} اینجاست؛ هر وقت خواستی راهنمایی رو بخون.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF778894),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (reaction != null)
            Positioned.fill(
              child: IgnorePointer(
                child: CompanionReaction(
                  companion: profile.companion,
                  happy: reaction == 'happy',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CompanionReaction extends StatelessWidget {
  const CompanionReaction({
    required this.companion,
    required this.happy,
    super.key,
  });
  final String companion;
  final bool happy;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white.withValues(alpha: .78),
      child: Center(
        child: TweenAnimationBuilder<double>(
          key: ValueKey('$companion-$happy'),
          tween: Tween(begin: .35, end: 1),
          duration: const Duration(milliseconds: 360),
          curve: Curves.elasticOut,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DesignedAvatar(
                name: companion,
                mood: happy ? CompanionMood.happy : CompanionMood.sad,
                size: 250,
              ),
              const SizedBox(height: 8),
              Text(
                happy ? 'آفرین!' : 'اشکال ندارد',
                style: const TextStyle(
                  fontSize: 28,
                  color: _ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum CompanionMood { neutral, happy, sad }

class CompanionPortrait extends StatelessWidget {
  const CompanionPortrait({
    required this.companion,
    required this.mood,
    required this.size,
    super.key,
  });
  final String companion;
  final CompanionMood mood;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _CompanionPainter(companion: companion, mood: mood),
  );
}

class _CompanionPainter extends CustomPainter {
  const _CompanionPainter({required this.companion, required this.mood});
  final String companion;
  final CompanionMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 100;
    canvas.save();
    canvas.scale(scale);
    const center = Offset(50, 52);
    final isBear = companion == 'خرس کوچولو';
    final isCat = companion == 'گربهٔ کنجکاو';
    final isOwl = companion == 'جغد باهوش';
    final accent = isBear
        ? const Color(0xFFB77B4B)
        : isCat
        ? const Color(0xFF8A6FD1)
        : isOwl
        ? const Color(0xFFF28C28)
        : const Color(0xFFE98138);
    final accentPaint = Paint()..color = accent;
    final creamPaint = Paint()..color = const Color(0xFFFFE9C9);
    final inkPaint = Paint()..color = _ink;

    canvas.drawCircle(center, 47, Paint()..color = const Color(0xFFEAF8FB));
    if (isBear) {
      canvas.drawCircle(const Offset(24, 28), 18, accentPaint);
      canvas.drawCircle(const Offset(76, 28), 18, accentPaint);
      canvas.drawCircle(const Offset(24, 28), 8, creamPaint);
      canvas.drawCircle(const Offset(76, 28), 8, creamPaint);
    } else {
      _triangle(canvas, const [
        Offset(18, 40),
        Offset(25, 5),
        Offset(45, 28),
      ], accentPaint);
      _triangle(canvas, const [
        Offset(55, 28),
        Offset(75, 5),
        Offset(82, 40),
      ], accentPaint);
      if (isCat) {
        _triangle(canvas, const [
          Offset(24, 34),
          Offset(27, 15),
          Offset(39, 30),
        ], creamPaint);
        _triangle(canvas, const [
          Offset(61, 30),
          Offset(73, 15),
          Offset(76, 34),
        ], creamPaint);
      }
    }
    canvas.drawCircle(center, 37, accentPaint);
    if (isOwl) {
      canvas.drawCircle(const Offset(36, 45), 14, creamPaint);
      canvas.drawCircle(const Offset(64, 45), 14, creamPaint);
      canvas.drawCircle(const Offset(36, 45), 4, inkPaint);
      canvas.drawCircle(const Offset(64, 45), 4, inkPaint);
      _triangle(canvas, const [
        Offset(45, 55),
        Offset(55, 55),
        Offset(50, 64),
      ], Paint()..color = _gold);
    } else {
      canvas.drawOval(const Rect.fromLTRB(34, 47, 66, 70), creamPaint);
      canvas.drawCircle(const Offset(37, 43), 3.5, inkPaint);
      canvas.drawCircle(const Offset(63, 43), 3.5, inkPaint);
      canvas.drawCircle(const Offset(50, 56), 3, inkPaint);
    }
    if (isCat) {
      final whiskerPaint = Paint()
        ..color = creamPaint.color
        ..strokeWidth = 1.5;
      canvas.drawLine(const Offset(13, 56), const Offset(34, 59), whiskerPaint);
      canvas.drawLine(const Offset(66, 59), const Offset(87, 56), whiskerPaint);
    }
    final mouth = Path()
      ..moveTo(43, isOwl ? 65 : 63)
      ..quadraticBezierTo(
        50,
        mood == CompanionMood.happy
            ? 76
            : mood == CompanionMood.sad
            ? 54
            : 66,
        57,
        isOwl ? 65 : 63,
      );
    canvas.drawPath(
      mouth,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _triangle(Canvas canvas, List<Offset> points, Paint paint) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CompanionPainter oldDelegate) =>
      oldDelegate.companion != companion || oldDelegate.mood != mood;
}

class QuestionVisual extends StatelessWidget {
  const QuestionVisual({required this.question, super.key});
  final Question question;

  @override
  Widget build(BuildContext context) {
    final visual = question.visual;
    Widget child;
    if (visual == 'fraction') {
      child = const CustomPaint(
        size: Size(132, 132),
        painter: _FractionPainter(),
      );
    } else if (visual == 'clock') {
      child = const CustomPaint(size: Size(126, 126), painter: _ClockPainter());
    } else if (visual == 'array' && question.id == 'm1') {
      child = Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: List.generate(
          12,
          (i) => const Icon(Icons.star_rounded, color: _gold, size: 25),
        ),
      );
    } else if (visual == 'pattern') {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          '۲',
          '۴',
          '۶',
          '۸',
          '؟',
        ].map((number) => _NumberChip(number)).toList(),
      );
    } else if (visual == 'machine') {
      child = const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MachineBox(text: '۴'),
          Icon(Icons.arrow_forward_rounded),
          _MachineBox(text: '+۳'),
          Icon(Icons.arrow_forward_rounded),
          _MachineBox(text: '?'),
        ],
      );
    } else if (visual == 'symmetry') {
      child = const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.change_history_rounded, size: 56, color: _teal),
          SizedBox(width: 7),
          SizedBox(height: 64, child: VerticalDivider(width: 2, color: _ink)),
          SizedBox(width: 7),
          Icon(Icons.change_history_rounded, size: 56, color: _gold),
        ],
      );
    } else {
      child = Text(
        question.visualText,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          height: 1.5,
        ),
      );
    }
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8FB),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(child: child),
    );
  }
}

class _NumberChip extends StatelessWidget {
  const _NumberChip(this.number);
  final String number;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 2),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      number,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
    ),
  );
}

class _MachineBox extends StatelessWidget {
  const _MachineBox({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _teal, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
    ),
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.index,
    required this.label,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final int index;
  final String label;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final color = correct
        ? _teal
        : wrong
        ? const Color(0xFFDF6D5D)
        : selected
        ? _gold
        : const Color(0xFFD9E4E9);
    const letters = ['الف', 'ب', 'پ', 'ت'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: correct
                ? const Color(0xFFE6F7F0)
                : wrong
                ? const Color(0xFFFFEFEC)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color,
              width: selected || correct || wrong ? 2.5 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .13),
                  shape: BoxShape.circle,
                ),
                child: correct
                    ? Icon(Icons.check_rounded, size: 18, color: color)
                    : Text(
                        letters[index % letters.length],
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RewardScreen extends StatelessWidget {
  const RewardScreen({
    required this.nickname,
    required this.score,
    required this.total,
    required this.chapter,
    required this.onContinue,
    super.key,
  });
  final String nickname;
  final int score;
  final int total;
  final ChapterSummary chapter;
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 84)),
                const SizedBox(height: 16),
                Text(
                  'آفرین، $nickname!',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ماموریت «${chapter.title}» رو تموم کردی.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1CB),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    '⭐ ${_fa(score)} از ${_fa(total)} پاسخ درست',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                PrimaryButton(
                  label: 'برگشت به نقشه',
                  icon: Icons.map_rounded,
                  onPressed: onContinue,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF1E3A5F),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Padding(
          padding: EdgeInsets.all(5),
          child: CustomPaint(painter: BookGemPainter()),
        ),
      ),
      const SizedBox(width: 9),
      const Text(
        'درساتو',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: _ink,
        ),
      ),
    ],
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: _gold,
        foregroundColor: _ink,
        disabledBackgroundColor: const Color(0xFFE6E8E6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
      ),
    ),
  );
}

class NoteCard extends StatelessWidget {
  const NoteCard({required this.icon, required this.text, super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5DD),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _ink, size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _FractionPainter extends CustomPainter {
  const _FractionPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 4;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 4; i++) {
      paint.color = i < 3 ? _gold : Colors.white;
      final start = -3.141592653589793 / 2 + i * 3.141592653589793 / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        3.141592653589793 / 2,
        true,
        paint,
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFC9853B),
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      Paint()
        ..strokeWidth = 2
        ..color = const Color(0xFFC9853B),
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      Paint()
        ..strokeWidth = 2
        ..color = const Color(0xFFC9853B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 6;
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = _teal,
    );
    for (var i = 0; i < 12; i++) {
      final angle = i * 3.141592653589793 / 6;
      final dot = Offset(
        center.dx + (radius - 15) * math.cos(angle),
        center.dy + (radius - 15) * math.sin(angle),
      );
      canvas.drawCircle(dot, 2.5, Paint()..color = _ink);
    }
    final hour = Offset(center.dx + radius * .42, center.dy - radius * .42);
    final minute = Offset(center.dx, center.dy - radius * .68);
    canvas.drawLine(
      center,
      hour,
      Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = _ink,
    );
    canvas.drawLine(
      center,
      minute,
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = _ink,
    );
    canvas.drawCircle(center, 4, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _fa(int value) => persianDigits(value);

class DesignedOnboardingScreen extends StatefulWidget {
  const DesignedOnboardingScreen({required this.onComplete, super.key});
  final ValueChanged<LearnerProfile> onComplete;

  @override
  State<DesignedOnboardingScreen> createState() =>
      _DesignedOnboardingScreenState();
}

class _DesignedOnboardingScreenState extends State<DesignedOnboardingScreen> {
  final _name = TextEditingController(text: 'سارا');
  final _avatars = const ['نیکا', 'آوا', 'آرش', 'تندر'];
  final _grades = const ['اول', 'دوم', 'سوم', 'چهارم', 'پنجم', 'ششم'];
  String _avatar = 'نیکا';
  String _grade = 'سوم';
  String _course = 'ریاضی';
  bool _showCourse = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _showCourse ? Colors.white : const Color(0xFFE6F5FB),
    body: SafeArea(
      child: Center(
        child: SizedBox(
          width: 390,
          height: 844,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _showCourse ? _coursePage() : _namePage(),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _namePage() => [
    const Text(
      'اسمت را چه صدا کنیم؟',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
    ),
    const SizedBox(height: 14),
    const Text('اسم تو', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    TextField(
      controller: _name,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFC5DDE8), width: 3),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFC5DDE8), width: 3),
        ),
      ),
      style: const TextStyle(fontSize: 22),
    ),
    const SizedBox(height: 28),
    const Text(
      'همراهت را انتخاب کن',
      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
    ),
    const SizedBox(height: 12),
    GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _avatars.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        mainAxisExtent: 130,
      ),
      itemBuilder: (context, index) {
        final name = _avatars[index];
        final selected = _avatar == name;
        return InkWell(
          onTap: () => setState(() => _avatar = name),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected
                    ? const Color(0xFFF28C28)
                    : const Color(0xFFC5DDE8),
                width: 4,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DesignedAvatar(
                  name: name,
                  mood: CompanionMood.neutral,
                  size: 84,
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
    const Spacer(),
    SizedBox(
      height: 60,
      child: FilledButton(
        onPressed: () => setState(() => _showCourse = true),
        style: FilledButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: _ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'ادامه',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
    ),
  ];

  List<Widget> _coursePage() => [
    const Text(
      'کلاس چندمی؟',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
    ),
    const SizedBox(height: 20),
    GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _grades.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 64,
      ),
      itemBuilder: (context, index) {
        final grade = _grades[index];
        final selected = grade == _grade;
        return OutlinedButton(
          onPressed: selected ? () => setState(() => _grade = grade) : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? const Color(0xFFFFF4D9) : Colors.white,
            side: BorderSide(
              color: selected
                  ? const Color(0xFFF28C28)
                  : const Color(0xFFC5DDE8),
              width: 3,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            grade,
            style: const TextStyle(
              color: _ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      },
    ),
    const SizedBox(height: 16),
    const Text(
      'کدام درس؟',
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
    ),
    const SizedBox(height: 14),
    for (final course in ['ریاضی', 'فارسی']) ...[
      SizedBox(
        height: 72,
        child: OutlinedButton(
          onPressed: () => setState(() => _course = course),
          style: OutlinedButton.styleFrom(
            backgroundColor: _course == course
                ? const Color(0xFFFFF4D9)
                : Colors.white,
            side: BorderSide(
              color: _course == course
                  ? const Color(0xFFF28C28)
                  : const Color(0xFFC5DDE8),
              width: _course == course ? 4 : 3,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: Text(
            course,
            style: const TextStyle(
              color: _ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
    ],
    _comingSoon('علوم (به‌زودی)'),
    const Spacer(),
    SizedBox(
      height: 60,
      child: FilledButton(
        onPressed: () => widget.onComplete(
          LearnerProfile(
            nickname: _name.text.trim().isEmpty ? 'سارا' : _name.text.trim(),
            companion: _avatar,
            grade: _grade,
            course: _course,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: _ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'برویم سراغ نقشه',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
    ),
  ];

  Widget _comingSoon(String label) => SizedBox(
    height: 72,
    child: OutlinedButton(
      onPressed: null,
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFF4F7F9),
        side: const BorderSide(
          color: Color(0xFF9AAAB5),
          width: 3,
          style: BorderStyle.solid,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFF4D6275), fontSize: 18),
      ),
    ),
  );
}

class DesignedAvatar extends StatelessWidget {
  const DesignedAvatar({
    required this.name,
    required this.mood,
    required this.size,
    super.key,
  });
  final String name;
  final CompanionMood mood;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DesignedAvatarPainter(name, mood),
  );
}

class _DesignedAvatarPainter extends CustomPainter {
  const _DesignedAvatarPainter(this.name, this.mood);
  final String name;
  final CompanionMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 80;
    canvas.save();
    canvas.scale(s);
    final color = switch (name) {
      'آوا' => const Color(0xFF8A6FD1),
      'آرش' => const Color(0xFF1FA6A0),
      'تندر' => const Color(0xFFF28C28),
      _ => const Color(0xFFE4578A),
    };
    final hair = switch (name) {
      'آوا' => const Color(0xFF2B1B17),
      'آرش' => const Color(0xFF3A261C),
      'تندر' => const Color(0xFF17120F),
      _ => const Color(0xFF4A2C1D),
    };
    if (name == 'نیکا') {
      final back = Path()
        ..moveTo(14, 66)
        ..quadraticBezierTo(8, 10, 40, 10)
        ..quadraticBezierTo(72, 10, 66, 66)
        ..close();
      canvas.drawPath(back, Paint()..color = hair);
    }
    final body = Path()
      ..moveTo(16, 80)
      ..quadraticBezierTo(18, 60, 40, 60)
      ..quadraticBezierTo(62, 60, 64, 80)
      ..close();
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawCircle(
      const Offset(40, 40),
      22,
      Paint()..color = const Color(0xFFF6C9A0),
    );
    if (name == 'نیکا') {
      final front = Path()
        ..moveTo(18, 36)
        ..quadraticBezierTo(22, 16, 44, 17)
        ..quadraticBezierTo(60, 20, 62, 36)
        ..quadraticBezierTo(44, 34, 36, 24)
        ..quadraticBezierTo(30, 34, 18, 36)
        ..close();
      canvas.drawPath(front, Paint()..color = hair);
      canvas.drawCircle(const Offset(61, 13), 5, Paint()..color = color);
      canvas.drawCircle(const Offset(49, 13), 5, Paint()..color = color);
    } else if (name == 'آوا') {
      canvas.drawCircle(const Offset(15, 46), 11, Paint()..color = hair);
      canvas.drawCircle(const Offset(65, 46), 11, Paint()..color = hair);
      final front = Path()
        ..moveTo(18, 38)
        ..quadraticBezierTo(18, 15, 40, 16)
        ..quadraticBezierTo(62, 15, 62, 38)
        ..quadraticBezierTo(52, 26, 40, 30)
        ..quadraticBezierTo(28, 26, 18, 38)
        ..close();
      canvas.drawPath(front, Paint()..color = hair);
    } else if (name == 'آرش') {
      final front = Path()
        ..moveTo(18, 36)
        ..quadraticBezierTo(16, 14, 40, 14)
        ..quadraticBezierTo(66, 12, 62, 36)
        ..quadraticBezierTo(52, 24, 18, 36)
        ..close();
      canvas.drawPath(front, Paint()..color = hair);
    } else {
      final front = Path()
        ..moveTo(18, 36)
        ..quadraticBezierTo(14, 18, 30, 18)
        ..lineTo(28, 8)
        ..lineTo(40, 16)
        ..lineTo(50, 6)
        ..lineTo(52, 18)
        ..quadraticBezierTo(66, 20, 62, 36)
        ..quadraticBezierTo(40, 24, 18, 36)
        ..close();
      canvas.drawPath(front, Paint()..color = hair);
      final glasses = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(22, 37, 38, 49),
          const Radius.circular(4),
        ),
        glasses,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(42, 37, 58, 49),
          const Radius.circular(4),
        ),
        glasses,
      );
      canvas.drawLine(const Offset(38, 42), const Offset(42, 42), glasses);
    }
    final eyes = Paint()..color = const Color(0xFF17324D);
    canvas.drawCircle(const Offset(32, 42), 3, eyes);
    canvas.drawCircle(const Offset(48, 42), 3, eyes);
    final mouth = Path()
      ..moveTo(32, 51)
      ..quadraticBezierTo(
        40,
        mood == CompanionMood.happy
            ? 59
            : mood == CompanionMood.sad
            ? 47
            : 57,
        48,
        51,
      );
    canvas.drawPath(
      mouth,
      Paint()
        ..color = const Color(0xFF17324D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    if (name == 'تندر') {
      final bolt = Path()
        ..moveTo(42, 63)
        ..lineTo(34, 73)
        ..lineTo(41, 72)
        ..lineTo(38, 79)
        ..lineTo(48, 68)
        ..lineTo(42, 69)
        ..close();
      canvas.drawPath(bolt, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DesignedAvatarPainter oldDelegate) =>
      oldDelegate.name != name || oldDelegate.mood != mood;
}

class DesignedCourseMapScreen extends StatefulWidget {
  const DesignedCourseMapScreen({
    required this.prefs,
    required this.profile,
    required this.chapters,
    required this.completed,
    required this.installing,
    required this.onChapterTap,
    required this.onInstallAll,
    required this.onCourseChanged,
    required this.onSettings,
    required this.onMe,
    this.diamondCount = 0,
    super.key,
  });
  final SharedPreferences prefs;
  final VoidCallback onSettings;
  final VoidCallback onMe;
  final int diamondCount;
  final LearnerProfile profile;
  final List<ChapterSummary> chapters;
  final Set<String> completed;
  final Set<String> installing;
  final ValueChanged<ChapterSummary> onChapterTap;
  final VoidCallback onInstallAll;
  final ValueChanged<String> onCourseChanged;

  @override
  State<DesignedCourseMapScreen> createState() =>
      _DesignedCourseMapScreenState();
}

class _DesignedCourseMapScreenState extends State<DesignedCourseMapScreen> {
  final _scroll = ScrollController();
  final _currentKey = GlobalKey();
  final _viewportKey = GlobalKey();
  bool _showJump = false;

  int get _currentIndex =>
      widget.chapters.indexWhere((c) => !widget.completed.contains(c.id));

  Future<void> _openCoursePicker() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: _coursePickerSheet,
    );
    if (selected != null && selected != widget.profile.course) {
      widget.onCourseChanged(selected);
    }
  }

  Widget _coursePickerSheet(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'کدام درس؟',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: math.min(
                    545.0,
                    MediaQuery.sizeOf(context).height - 180,
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.only(bottom: 2),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 172,
                        ),
                    itemCount: _courseChoices.length,
                    itemBuilder: (context, index) {
                      final choice = _courseChoices[index];
                      return _courseChoice(
                        context,
                        choice.$1,
                        choice.$2,
                        enabled: choice.$3,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: null,
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: _ink.withValues(alpha: .45),
                    disabledForegroundColor: _ink.withValues(alpha: .45),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: const Text('تغییر پایه'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  static const _courseChoices = <(String, String, bool)>[
    ('ریاضی', 'math.jpg', true),
    ('فارسی', 'farsi.jpg', true),
    ('علوم', 'science.jpg', false),
    ('مطالعات اجتماعی', 'social.jpg', false),
    ('قرآن', 'quran.jpg', false),
    ('هدیه‌ها', 'gifts.jpg', false),
    ('نگارش', 'writing.jpg', false),
  ];

  Widget _courseChoice(
    BuildContext context,
    String course,
    String cover, {
    required bool enabled,
  }) {
    final selected = course == widget.profile.course;
    return Semantics(
      button: true,
      enabled: enabled,
      label: enabled ? course : '$course، به‌زودی',
      child: InkWell(
        onTap: enabled ? () => Navigator.of(context).pop(course) : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF4D9) : Colors.white,
            border: Border.all(
              color: selected
                  ? const Color(0xFFF28C28)
                  : const Color(0xFFC9DDE8),
              width: selected ? 2.5 : 1.5,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColorFiltered(
                        colorFilter: enabled
                            ? const ColorFilter.mode(
                                Colors.transparent,
                                BlendMode.srcATop,
                              )
                            : const ColorFilter.matrix(<double>[
                                .4, .4, .4, 0, 0,
                                .4, .4, .4, 0, 0,
                                .4, .4, .4, 0, 0,
                                0, 0, 0, 1, 0,
                              ]),
                        child: Image.asset(
                          'assets/course_covers/grade3/$cover',
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (!enabled)
                        ColoredBox(color: Colors.white.withValues(alpha: .42)),
                      if (!enabled)
                        Align(
                          alignment: AlignmentDirectional.topStart,
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .95),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'به‌زودی',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                course,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: enabled ? _ink : _ink.withValues(alpha: .55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_checkCurrent);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCurrent());
  }

  void _checkCurrent() {
    if (!mounted) return;
    final current = _currentKey.currentContext?.findRenderObject();
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (current is! RenderBox ||
        viewport is! RenderBox ||
        !current.attached ||
        !viewport.attached)
      return;
    final top = current.localToGlobal(Offset.zero).dy;
    final viewTop = viewport.localToGlobal(Offset.zero).dy;
    final offscreen =
        top < viewTop ||
        top + current.size.height > viewTop + viewport.size.height;
    if (offscreen != _showJump) setState(() => _showJump = offscreen);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  (int, int)? _progress(ChapterSummary chapter) {
    try {
      final raw = widget.prefs.getString('practice_${chapter.id}');
      final packRaw = widget.prefs.getString('chapter_pack_${chapter.id}');
      if (raw == null || packRaw == null) return null;
      final progress = jsonDecode(raw) as Map<String, dynamic>;
      final pack = jsonDecode(packRaw) as Map<String, dynamic>;
      final total =
          (pack['questions'] as List).length +
          (pack['practiceItems'] as List? ?? const []).length;
      if (total == 0) return null;
      return ((progress['index'] as int? ?? 0).clamp(0, total), total);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Widget _chapterCard(int index, double width) {
    final chapter = widget.chapters[index];
    final done = widget.completed.contains(chapter.id);
    final locked = !done && index > widget.diamondCount;
    final progress = done || locked ? null : _progress(chapter);
    final current = index == _currentIndex;
    final busy = widget.installing.contains(chapter.id);
    final border = locked
        ? const Color(0xFFC9DDE8)
        : done
        ? _teal
        : const Color(0xFFF28C28);
    final card = Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: locked
            ? const Color(0xFFF3F7F9)
            : done
            ? const Color(0xFFF1FAF8)
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: locked
            ? null
            : Border.all(
                color: border,
                width: done ? 1.5 : current ? 3 : 2,
              ),
        boxShadow: current
            ? const [BoxShadow(color: Color(0x33F28C28), offset: Offset(0, 4))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 46,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: locked
                              ? const Color(0xFFDDE5EB)
                              : done
                              ? const Color(0xFFDAF0ED)
                              : const Color(0xFFFAEED2),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    Text(
                      _fa(index + 1),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    if (locked)
                      Text(
                        'با ${_fa(index)} الماس باز می‌شود',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: Color(0xFF465F73),
                        ),
                      )
                    else if (done)
                      const Row(
                        children: [
                          Text(
                            'تمام شد؛ الماس گرفتی',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.6,
                              color: Color(0xFF465F73),
                            ),
                          ),
                          SizedBox(width: 4),
                          _DiamondIcon(size: 16),
                        ],
                      )
                    else
                      Text(
                        progress != null ? 'در حال پیشرفت' : 'آمادهٔ شروع',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: Color(0xFF465F73),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                locked ? Icons.lock_outline_rounded : chapter.icon,
                color: locked
                    ? const Color(0xFF647789)
                    : const Color(0xFF1976C9),
                size: 28,
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.$1 / progress.$2,
                minHeight: 10,
                color: _teal,
                backgroundColor: const Color(0xFFEEF3F5),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_fa(progress.$1)} از ${_fa(progress.$2)} سؤال',
              style: const TextStyle(fontSize: 13, color: Color(0xFF465F73)),
            ),
          ],
          if (!locked) ...[
            const SizedBox(height: 10),
            FilledButton(
              onPressed: busy ? null : () => widget.onChapterTap(chapter),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: done ? const Color(0xFFE8F4FD) : _gold,
                foregroundColor: _ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                busy
                    ? 'در حال ذخیره...'
                    : done
                    ? 'مرور فصل'
                    : progress != null
                    ? 'ادامه فصل'
                    : 'شروع فصل',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final framed = CustomPaint(
      foregroundPainter: locked ? const _LockedCardBorder() : null,
      child: card,
    );
    return Align(
      alignment: index.isEven
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: current ? KeyedSubtree(key: _currentKey, child: framed) : framed,
    );
  }

  Widget _courseHeader() {
    final course = widget.profile.course;
    final cover = course == 'فارسی' ? 'farsi.jpg' : 'math.jpg';
    return Semantics(
      button: true,
      label: 'تغییر درس، $course سوم',
      child: InkWell(
        onTap: _openCoursePicker,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 42,
                height: 56,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.asset(
                        'assets/course_covers/grade3/$cover',
                        width: 42,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      left: -5,
                      bottom: -3,
                      child: Container(
                        width: 23,
                        height: 23,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF28C28),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFEAF4FB),
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: CustomPaint(
                            size: Size(14, 14),
                            painter: _CourseSwitchArrowsPainter(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$course سوم',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < widget.chapters.length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Transform.rotate(
                            angle: math.pi / 4,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC3D6E4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFEAF4FB),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _courseHeader()),
                    Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        4,
                        4,
                        12,
                        4,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            button: true,
                            label:
                                'الماس‌های من: ${_fa(widget.diamondCount)}',
                            child: InkWell(
                              onTap: widget.onMe,
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _compactCount(widget.diamondCount),
                                      style: const TextStyle(
                                        color: _ink,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const _DiamondIcon(size: 26),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'تنظیمات',
                            onPressed: widget.onSettings,
                            style: IconButton.styleFrom(
                              minimumSize: const Size(40, 40),
                              padding: EdgeInsets.zero,
                              backgroundColor: const Color(0xFFEEF4F8),
                            ),
                            icon: const Icon(
                              Icons.settings_rounded,
                              color: _ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = math.min(
                        302.0,
                        math.max(180.0, constraints.maxWidth - 24),
                      );
                      return Stack(
                        key: _viewportKey,
                        children: [
                          SingleChildScrollView(
                            controller: _scroll,
                            padding: const EdgeInsets.only(top: 4, bottom: 64),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (
                                  int i = 0;
                                  i < widget.chapters.length;
                                  i++
                                ) ...[
                                  if (i > 0)
                                    SizedBox(
                                      height: 36,
                                      child: CustomPaint(
                                        painter: _MapPathPainter(
                                          reverse: i.isEven,
                                          cardWidth: width,
                                          rtl:
                                              Directionality.of(context) ==
                                              TextDirection.rtl,
                                          unlocked: i <= widget.diamondCount,
                                        ),
                                      ),
                                    ),
                                  _chapterCard(i, width),
                                ],
                              ],
                            ),
                          ),
                          if (_showJump)
                            PositionedDirectional(
                              bottom: 8,
                              end: 0,
                              child: FilledButton.icon(
                                onPressed: () {
                                  final target = _currentKey.currentContext;
                                  if (target != null)
                                    Scrollable.ensureVisible(
                                      target,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      alignment: .1,
                                    );
                                },
                                icon: const Icon(
                                  Icons.my_location_rounded,
                                  size: 18,
                                ),
                                label: const Text('برو به فصل من'),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onInstallAll,
                  icon: const Icon(Icons.download_for_offline_rounded),
                  label: const Text('ذخیرهٔ همه برای آفلاین'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _LockedCardBorder extends CustomPainter {
  const _LockedCardBorder();
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(24),
        ),
      );
    final paint = Paint()
      ..color = const Color(0xFFC9DDE8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in outline.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 10) {
        canvas.drawPath(
          metric.extractPath(offset, math.min(offset + 6, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LockedCardBorder oldDelegate) => false;
}

class _MapPathPainter extends CustomPainter {
  const _MapPathPainter({
    required this.reverse,
    required this.cardWidth,
    required this.rtl,
    required this.unlocked,
  });
  final bool reverse;
  final double cardWidth;
  final bool rtl;
  final bool unlocked;
  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width - cardWidth / 2;
    final left = cardWidth / 2;
    final fromRight = reverse != rtl;
    final x1 = fromRight ? right : left;
    final x2 = fromRight ? left : right;
    final path = Path()
      ..moveTo(x1, 0)
      ..cubicTo(x1, size.height, x2, 0, x2, size.height);
    final paint = Paint()..color = unlocked ? _teal : const Color(0xFFA9BFD0);
    for (final metric in path.computeMetrics()) {
      for (double d = 3; d < metric.length; d += 10) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) canvas.drawCircle(tangent.position, 2.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPathPainter oldDelegate) =>
      reverse != oldDelegate.reverse ||
      cardWidth != oldDelegate.cardWidth ||
      rtl != oldDelegate.rtl ||
      unlocked != oldDelegate.unlocked;
}

class _CourseSwitchArrowsPainter extends CustomPainter {
  const _CourseSwitchArrowsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final path = Path()
      ..moveTo(4, 8)
      ..lineTo(19, 8)
      ..lineTo(15, 4)
      ..moveTo(20, 16)
      ..lineTo(5, 16)
      ..lineTo(9, 20);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CourseSwitchArrowsPainter oldDelegate) =>
      false;
}

class _DiamondIcon extends StatelessWidget {
  const _DiamondIcon({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _DiamondPainter()),
  );
}

class _DiamondPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final shape = Path()
      ..moveTo(6, 3)
      ..lineTo(18, 3)
      ..lineTo(22, 9)
      ..lineTo(12, 21)
      ..lineTo(2, 9)
      ..close();
    canvas.drawPath(shape, Paint()..color = const Color(0xFF1976C9));
    final facets = Path()
      ..moveTo(2, 9)
      ..lineTo(22, 9)
      ..moveTo(8, 9)
      ..lineTo(12, 21)
      ..lineTo(16, 9)
      ..lineTo(12, 3)
      ..lineTo(8, 9);
    canvas.drawPath(
      facets,
      Paint()
        ..color = const Color(0xFFBFE0FA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiamondPainter oldDelegate) => false;
}

String _compactCount(int count) => count > 100 ? '۱۰۰+' : _fa(count);

class _CoinIcon extends StatelessWidget {
  const _CoinIcon({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _CoinPainter()),
  );
}

class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFB77812));
    canvas.drawCircle(
      center,
      radius * .86,
      Paint()..color = const Color(0xFFF4B536),
    );
    canvas.drawCircle(
      center,
      radius * .55,
      Paint()
        ..color = const Color(0xFFFFF1CB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .16,
    );
  }

  @override
  bool shouldRepaint(covariant _CoinPainter oldDelegate) => false;
}

class _CoinCounter extends StatelessWidget {
  const _CoinCounter({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _RewardCounter(
    count: count,
    label: 'سکه‌های من',
    color: const Color(0xFFFAEED2),
    icon: const _CoinIcon(size: 24),
    onTap: onTap,
  );
}

class _GemCounter extends StatelessWidget {
  const _GemCounter({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _RewardCounter(
    count: count,
    label: 'الماس‌های من',
    color: Colors.white,
    icon: const _DiamondIcon(size: 24),
    onTap: onTap,
  );
}

class _RewardCounter extends StatelessWidget {
  const _RewardCounter({
    required this.count,
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final int count;
  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: ${_fa(count)}',
    button: true,
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SizedBox(
            height: 44,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(width: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    _compactCount(count),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class DesignedRewardScreen extends StatelessWidget {
  const DesignedRewardScreen({
    required this.nickname,
    required this.score,
    required this.total,
    required this.chapter,
    required this.onContinue,
    super.key,
  });
  final String nickname;
  final int score;
  final int total;
  final ChapterSummary chapter;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1E3A5F),
    body: SafeArea(
      child: Center(
        child: SizedBox(
          width: 390,
          height: 844,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text(
                      'آفرین، $nickname!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'فصل «${chapter.title}» را کامل کردی',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 240,
                  height: 220,
                  child: CustomPaint(painter: GemPainter()),
                ),
                Text(
                  'الماس ${chapter.title} مال تو شد',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'نشان «جبران»',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_fa(score)} از ${_fa(total)} پاسخ درست بود.',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: FilledButton(
                        onPressed: onContinue,
                        style: FilledButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: _ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'فصل بعدی',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: onContinue,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'دیدن مجموعهٔ من',
                          style: TextStyle(fontSize: 17),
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
    ),
  );
}

class ClockQuestionPreview extends StatefulWidget {
  const ClockQuestionPreview({super.key});

  @override
  State<ClockQuestionPreview> createState() => _ClockQuestionPreviewState();
}

class _ClockQuestionPreviewState extends State<ClockQuestionPreview> {
  late final Future<(Map<String, dynamic>, SharedPreferences)> _load =
      _loadQuestion();
  int _run = 0;

  Future<(Map<String, dynamic>, SharedPreferences)> _loadQuestion() async {
    final source = await rootBundle.loadString(
      'assets/grade3_math/chapter_01.json',
    );
    final pack = jsonDecode(source) as Map<String, dynamic>;
    final question = (pack['questions'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .firstWhere((item) => item['id'] == 'clock_reading_01');
    return (question, await SharedPreferences.getInstance());
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<(Map<String, dynamic>, SharedPreferences)>(
    future: _load,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return const Scaffold(
          body: Center(child: Text('بارگذاری سؤال انجام نشد.')),
        );
      if (!snapshot.hasData)
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      final (question, prefs) = snapshot.data!;
      return DesignedPracticeScreen(
        key: ValueKey(_run),
        profile: const LearnerProfile(nickname: 'دوست من', companion: 'نیکا'),
        prefs: prefs,
        items: [
          {
            'type': question['type'],
            'variants': [
              question,
              ...((question['alternates'] as List?) ?? []).take(5),
            ],
          },
        ],
        bankVersion: 0,
        chapter: _chapters.first,
        preview: true,
        onExit: () => setState(() => _run++),
        onFinish: (_, _) => setState(() => _run++),
      );
    },
  );
}

class DesignedPracticeScreen extends StatefulWidget {
  const DesignedPracticeScreen({
    required this.profile,
    required this.prefs,
    required this.items,
    required this.bankVersion,
    this.contentVersion = 0,
    required this.chapter,
    required this.onExit,
    required this.onFinish,
    this.preview = false,
    this.diamondCount = 0,
    this.coinCount = 0,
    this.onProfileChanged,
    super.key,
  });
  final int diamondCount;
  final int coinCount;
  final ValueChanged<LearnerProfile>? onProfileChanged;
  final LearnerProfile profile;
  final SharedPreferences prefs;
  final List<Map<String, dynamic>> items;
  final int bankVersion;
  final int contentVersion;
  final bool preview;
  final ChapterSummary chapter;
  final VoidCallback onExit;
  final void Function(int score, int total) onFinish;

  @override
  State<DesignedPracticeScreen> createState() => _DesignedPracticeScreenState();
}

class _DesignedPracticeScreenState extends State<DesignedPracticeScreen> {
  late final QuestionReportService _reports;
  Timer? _reportRetry;
  int _index = 0;
  int _variant = 0;
  int _stars = 0;
  late int _diamondCount;
  late int _coinCount;
  bool _usedHelp = false;
  int _tries = 0;
  int _score = 0;
  bool _earnedCurrent = false;
  int? _pickedWord;
  String _typed = '';
  String _message = '';
  bool _done = false;
  bool _failed = false;
  bool _settings = false;
  bool _openMeTab = false;
  bool _helperOn = true;
  bool _soundEnabled = true;
  final FeedbackVoice _feedbackVoice = FeedbackVoice();
  String _buddy = '';
  String? _face;
  Timer? _faceTimer;
  final Map<int, int> _pairs = {};
  final Set<int> _selected = {};
  late List<int> _order;
  final List<int> _wordOrder = [];
  bool _orderTouched = false;

  Map<String, dynamic> get _item => widget.items[_index];
  String get _type => _item['type'] as String;
  bool get _isDiagramChoice =>
      const {'choice', 'clock', 'pie', 'array', 'assortment'}.contains(_type);
  double get _choiceTileHeight {
    if (widget.chapter.course != 'فارسی') return 64;
    final longest = _choices.fold<int>(
      0,
      (size, text) => math.max(size, text.length),
    );
    final estimatedLines = (longest / 13).ceil();
    return math.max(64, 24 + estimatedLines * 24).toDouble();
  }

  List<dynamic> get _variants => _item['variants'] as List<dynamic>;
  Map<String, dynamic> get _data => _variants[_variant] as Map<String, dynamic>;
  bool get _canAnother => _variant < 5 && _variant + 1 < _variants.length;
  bool get _isWordOrder =>
      (_type == 'order' || _type == 'letters') && _data['words'] is List;
  List<int> get _numbers => (_data['numbers'] as List).cast<int>();
  List<String> get _sentenceWords =>
      (_data['words'] as List).cast<String>().map(persianDigits).toList();
  List<int> get _sentenceAnswer => (_data['answer'] as List).cast<int>();
  List<String> get _wordChoices =>
      (_data['words'] as List).cast<String>().map(persianDigits).toList();
  List<int> get _targetDegrees => (_data['degrees'] as List).cast<int>();
  List<String> get _matchLeftWords =>
      (_data['leftWords'] as List).cast<String>().map(persianDigits).toList();
  List<String> get _matchRightWords =>
      (_data['rightWords'] as List).cast<String>().map(persianDigits).toList();
  List<int> get _matchAnswer => (_data['answer'] as List).cast<int>();
  List<int> get _shapeOrder => (_data['shapeOrder'] as List).cast<int>();
  List<String> get _choices =>
      (_data['choices'] as List).cast<String>().map(persianDigits).toList();
  (int, int) get _appleRows => (_data['rows'] as int, _data['per'] as int);
  (int, int, int) get _colorTask =>
      (_data['cells'] as int, _data['groups'] as int, _data['need'] as int);

  bool get _hasResponse {
    if (_done) return true;
    switch (_type) {
      case 'choice':
      case 'clock':
      case 'pie':
      case 'array':
      case 'assortment':
      case 'pizza':
        return _pairs.containsKey(-1);
      case 'apples':
        return _typed.isNotEmpty;
      case 'match':
      case 'connectors':
        return _pairs.length == _targetDegrees.length;
      case 'wordMatch':
        return _pairs.length == _matchLeftWords.length;
      case 'order':
        return _isWordOrder ? _wordOrder.isNotEmpty : _orderTouched;
      case 'letters':
        return _wordOrder.isNotEmpty;
      case 'color':
        return _selected.isNotEmpty;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _reports = QuestionReportService(widget.prefs);
    unawaited(_reports.flush());
    _scheduleReportRetry();
    _buddy = widget.profile.companion;
    _diamondCount = widget.diamondCount;
    _coinCount = widget.coinCount;
    _helperOn = widget.prefs.getBool('feedback_helper_enabled') ?? true;
    _soundEnabled = widget.prefs.getBool('feedback_sound_enabled') ?? true;
    _order = List.generate(4, (i) => i);
    _restoreProgress();
  }

  String get _progressKey => 'practice_${widget.chapter.id}';

  void _restoreProgress() {
    if (widget.preview) return;
    final saved = widget.prefs.getString(_progressKey);
    if (saved == null) return;
    try {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      if ((data['bankVersion'] as int? ?? 2) != widget.bankVersion) {
        widget.prefs.remove(_progressKey);
        return;
      }
      _index = (data['index'] as int? ?? 0).clamp(0, widget.items.length - 1);
      _variant = (data['variant'] as int? ?? 0).clamp(
        0,
        math.min(5, _variants.length - 1),
      );
      _stars = data['stars'] as int? ?? 0;
      _tries = data['tries'] as int? ?? 0;
      _usedHelp = data['usedHelp'] as bool? ?? false;
      _score = data['score'] as int? ?? 0;
      _earnedCurrent = data['earnedCurrent'] as bool? ?? false;
      _pickedWord = data['pickedWord'] as int?;
      _typed = data['typed'] as String? ?? '';
      _message = data['message'] as String? ?? '';
      _done = data['done'] as bool? ?? false;
      _failed = data['failed'] as bool? ?? false;
      _helperOn = data['helperOn'] as bool? ?? true;
      _buddy = data['buddy'] as String? ?? _buddy;
      _pairs.addEntries(
        (data['pairs'] as Map<String, dynamic>? ?? {}).entries.map(
          (entry) => MapEntry(int.parse(entry.key), entry.value as int),
        ),
      );
      _selected.addAll((data['selected'] as List<dynamic>? ?? []).cast<int>());
      _wordOrder.addAll(
        (data['wordOrder'] as List<dynamic>? ?? []).cast<int>(),
      );
      final order = (data['order'] as List<dynamic>?)?.cast<int>();
      if (order != null &&
          order.length == 4 &&
          order.toSet().containsAll([0, 1, 2, 3])) {
        _order = order;
      }
      _orderTouched = data['orderTouched'] as bool? ?? false;
    } on FormatException {
      widget.prefs.remove(_progressKey);
    } on TypeError {
      widget.prefs.remove(_progressKey);
    }
  }

  Future<void> _saveProgress() async {
    if (widget.preview) return;
    await widget.prefs.setString(
      _progressKey,
      jsonEncode({
        'bankVersion': widget.bankVersion,
        'index': _index,
        'variant': _variant,
        'stars': _stars,
        'tries': _tries,
        'usedHelp': _usedHelp,
        'score': _score,
        'earnedCurrent': _earnedCurrent,
        'pickedWord': _pickedWord,
        'typed': _typed,
        'message': _message,
        'done': _done,
        'failed': _failed,
        'helperOn': _helperOn,
        'buddy': _buddy,
        'pairs': _pairs.map((key, value) => MapEntry(key.toString(), value)),
        'selected': _selected.toList(),
        'order': _order,
        'wordOrder': _wordOrder,
        'orderTouched': _orderTouched,
      }),
    );
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    unawaited(_saveProgress());
  }

  @override
  void dispose() {
    _reportRetry?.cancel();
    _faceTimer?.cancel();
    unawaited(_feedbackVoice.dispose());
    super.dispose();
  }

  String get _title => persianDigits(_data['prompt'] as String);
  String get _passageText => persianDigits(_data['passage'] as String? ?? '');
  String get _hint => persianDigits(_data['hint'] as String);
  String get _explanation => persianDigits(_data['explanation'] as String);

  void _scheduleReportRetry() {
    if (!_reports.configured || !_reports.hasPending || _reportRetry != null) {
      return;
    }
    _reportRetry = Timer.periodic(const Duration(seconds: 30), (_) async {
      await _reports.flush();
      if (!_reports.hasPending) {
        _reportRetry?.cancel();
        _reportRetry = null;
      }
    });
  }

  Future<void> _reportQuestion() async {
    final chapterId = widget.chapter.id;
    final questionId =
        _item['id'] as String? ?? '${widget.chapter.id}_item_$_index';
    if (_reports.hasReportedQuestion(chapterId, questionId)) return;
    final variant = _variant;
    final version = widget.contentVersion;
    await showQuestionReportSheet(
      context,
      questionNumber: _index + 1,
      questionCount: widget.items.length,
      onSubmit: (draft) async {
        final id = await _reports.enqueue(
          chapterId: chapterId,
          questionId: questionId,
          variantIndex: variant,
          questionVersion: version,
          issueType: draft.issueType,
          message: draft.message,
          schoolLevel: 'سوم',
          course: widget.chapter.course,
        );
        await _reports.markQuestionReported(chapterId, questionId);
        if (mounted) setState(() {});
        _scheduleReportRetry();
        await _reports.flush();
        final uploaded = !_reports.isPending(id);
        if (!uploaded && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('گزارش روی دستگاه ذخیره شد و در انتظار ارسال است.'),
            ),
          );
        }
        return uploaded;
      },
    );
  }

  void _showFace(bool happy) {
    if (!_helperOn) return;
    if (_soundEnabled) unawaited(_feedbackVoice.play(happy));
    _faceTimer?.cancel();
    setState(() => _face = happy ? 'happy' : 'sad');
    _faceTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _face = null);
    });
  }

  bool get _isCorrect {
    switch (_type) {
      case 'pizza':
      case 'choice':
      case 'clock':
      case 'pie':
      case 'array':
      case 'assortment':
        return _pairs[-1] == _data['answer'] as int;
      case 'apples':
        final (rows, per) = _appleRows;
        return _typed == _fa(rows * per);
      case 'match':
      case 'connectors':
        return List.generate(
          _targetDegrees.length,
          (i) => _pairs[i] == _targetDegrees[i],
        ).every((value) => value);
      case 'wordMatch':
        final answer = _matchAnswer;
        return List.generate(
          answer.length,
          (i) => _pairs[i] == answer[i],
        ).every((value) => value);
      case 'order':
      case 'letters':
        if (_isWordOrder) {
          final answer = _sentenceAnswer;
          return _wordOrder.length == answer.length &&
              List.generate(
                answer.length,
                (i) => _wordOrder[i] == answer[i],
              ).every((correct) => correct);
        }
        final numbers = _numbers;
        return _order.asMap().entries.every(
          (item) =>
              item.key == 0 ||
              numbers[_order[item.key - 1]] < numbers[item.value],
        );
      case 'color':
        return _selected.length == _colorTask.$3;
    }
    return false;
  }

  void _check() {
    if (_done) {
      _next();
      return;
    }
    if (_isCorrect) {
      _showFace(true);
      if (_tries == 0 && !_usedHelp && !widget.preview) {
        final earned = (widget.prefs.getStringList('earned_coins') ?? [])
            .toSet();
        if (earned.add('${widget.chapter.id}:$_index:$_variant')) {
          widget.prefs.setStringList('earned_coins', earned.toList());
          _coinCount = coinBalance(widget.prefs);
        }
      }
      setState(() {
        _done = true;
        _stars += _variant > 0 ? 1 : 0;
        if (!_earnedCurrent) {
          _score++;
          _earnedCurrent = true;
        }
        _message = 'آفرین! درست بود.';
      });
      return;
    }
    _showFace(false);
    final tries = _tries + 1;
    setState(() {
      _tries = tries;
      _failed = tries >= 3;
      _done = tries >= 3;
      _message = !_helperOn
          ? tries >= 3
                ? 'برویم سؤال بعدی.'
                : 'دوباره امتحان کن.'
          : tries == 1
          ? 'دوباره امتحان کن. $_hint'
          : tries == 2
          ? 'یک بار دیگر: $_hint'
          : _explanation;
    });
  }

  void _next() {
    if (_index >= widget.items.length - 1) {
      widget.onFinish(_score, widget.items.length);
      return;
    }
    setState(() {
      _index++;
      _earnedCurrent = false;
      _variant = 0;
      _tries = 0;
      _usedHelp = false;
      _message = '';
      _done = false;
      _failed = false;
      _pickedWord = null;
      _typed = '';
      _pairs.clear();
      _selected.clear();
      _order = List.generate(4, (i) => i);
      _wordOrder.clear();
      _orderTouched = false;
    });
  }

  void _another() {
    if (!_canAnother) return;
    setState(() {
      _variant++;
      _tries = 0;
      _usedHelp = false;
      _message = '';
      _done = false;
      _failed = false;
      _pickedWord = null;
      _typed = '';
      _pairs.clear();
      _selected.clear();
      _order = List.generate(4, (i) => i);
      _wordOrder.clear();
      _orderTouched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const end = false;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SizedBox(
                width: 390,
                height: 844,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: _settings ? _settingsPage() : _questionPage(end),
                ),
              ),
            ),
          ),
          if (_face != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.white.withValues(alpha: .78),
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey('$_buddy-$_face'),
                      tween: Tween(begin: 0, end: 1),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 1800),
                      builder: (context, value, child) {
                        final entering = value < .2;
                        final leaving = value > (_face == 'happy' ? .75 : .76);
                        final peak = _face == 'happy' ? 1.1 : 1.15;
                        final exit = _face == 'happy' ? .75 : .76;
                        final phase = entering
                            ? value / .2
                            : leaving
                            ? (value - exit) / (1 - exit)
                            : 0.0;
                        final scale = entering
                            ? .2 + (peak - .2) * phase
                            : leaving
                            ? peak +
                                  ((_face == 'happy' ? 1.8 : .2) - peak) * phase
                            : _face == 'happy'
                            ? peak - .1 * ((value - .2) / .55)
                            : peak;
                        final opacity = entering
                            ? phase
                            : leaving
                            ? 1 - phase
                            : 1.0;
                        return Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DesignedAvatar(
                            name: _buddy,
                            mood: _face == 'happy'
                                ? CompanionMood.happy
                                : CompanionMood.sad,
                            size: 250,
                          ),
                          Text(
                            _face == 'happy' ? 'آفرین!' : 'اشکال ندارد',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _questionPage(bool end) {
    final total = widget.items.length;
    final reportQuestionId =
        _item['id'] as String? ?? '${widget.chapter.id}_item_$_index';
    final alreadyReported = _reports.hasReportedQuestion(
      widget.chapter.id,
      reportQuestionId,
    );
    final progress =
        (_index + (_done || _variant > 0 ? 1 : 0)).clamp(0, total) / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _CoinCounter(
              count: _coinCount,
              onTap: () => _openProfileSettings(me: true),
            ),
            const SizedBox(width: 6),
            _GemCounter(
              count: _diamondCount,
              onTap: () => _openProfileSettings(me: true),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'سؤال ${_fa(_index + 1)} از ${_fa(total)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
            ),
            Material(
              color: const Color(0xFFEEF3F5),
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'تنظیمات',
                onPressed: () => _openProfileSettings(),
                icon: const Icon(
                  Icons.settings_outlined,
                  color: _ink,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: const Color(0xFFEEF3F5),
            color: const Color(0xFF2AA6A0),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: CustomMultiChildLayout(
            delegate: _PracticeLayoutDelegate(
              hasHelp: _helperOn && !_done && !end,
              hasAlternate: _done && !end,
            ),
            children: [
              LayoutId(
                id: _PracticeSlot.content,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_passageText.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF3F5),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            _passageText,
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 17, height: 1.8),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        _title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _questionVisual(),
                      const SizedBox(height: 14),
                      _interaction(),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: Center(
                          child: Text(
                            _message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(height: 1.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_helperOn && !_done && !end)
                LayoutId(
                  id: _PracticeSlot.help,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => setState(() {
                            _usedHelp = true;
                            _message = _hint;
                          }),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFFFF4D9),
                            foregroundColor: _ink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('همراه، کمکم کن'),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: alreadyReported
                            ? 'گزارش این سؤال ثبت شده'
                            : 'گزارش مشکل سؤال',
                        onPressed: alreadyReported ? null : _reportQuestion,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.flag_outlined,
                          size: 20,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),
                ),
              LayoutId(
                id: _PracticeSlot.check,
                child: FilledButton(
                  onPressed: end || !_hasResponse ? null : _check,
                  style: FilledButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    end
                        ? 'فصل بعدی'
                        : _done
                        ? 'سؤال بعدی'
                        : 'بررسی',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (_done && !end)
                LayoutId(
                  id: _PracticeSlot.alternate,
                  child: OutlinedButton(
                    onPressed: _canAnother ? _another : null,
                    style:
                        OutlinedButton.styleFrom(
                          disabledForegroundColor: Colors.grey,
                          side: const BorderSide(
                            color: Color(0xFFF28C28),
                            width: 3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ).copyWith(
                          side: WidgetStateProperty.resolveWith(
                            (states) => BorderSide(
                              color: states.contains(WidgetState.disabled)
                                  ? Colors.grey
                                  : const Color(0xFFF28C28),
                              width: 3,
                            ),
                          ),
                        ),
                    child: const Text(
                      'یکی دیگه مثل این',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _questionVisual() {
    if ((_data['visualSpec'] as Map<String, dynamic>?)?['type'] ==
        'reflectionChoice') {
      return const SizedBox.shrink();
    }
    if (_type == 'pizza') {
      final part = _data['parts'] as int;
      return Center(
        child: CustomPaint(
          size: const Size.square(170),
          painter: _PizzaPainter(part),
        ),
      );
    }
    if (_type == 'apples') {
      final (rows, per) = _appleRows;
      return Column(
        children: [
          Column(
            children: List.generate(
              rows,
              (row) => Padding(
                padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    per,
                    (column) => Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: column == per - 1 ? 0 : 8,
                      ),
                      child: const SizedBox.square(
                        dimension: 20,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xFFD9493F),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 120,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFF28C28), width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _typed,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      );
    }
    if (_type == 'color') {
      final (cells, groups, need) = _colorTask;
      return Center(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cells,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: groups,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: cells > 6 ? 62 : 90,
          ),
          itemBuilder: (context, i) => InkWell(
            onTap: _done
                ? null
                : () => setState(
                    () => _selected.contains(i)
                        ? _selected.remove(i)
                        : _selected.add(i),
                  ),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                color: _selected.contains(i) ? _gold : const Color(0xFFFFF4D9),
                border: Border.all(
                  color: _selected.contains(i)
                      ? const Color(0xFFF28C28)
                      : const Color(0xFFC5DDE8),
                  width: 4,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      );
    }
    if (_isDiagramChoice) {
      final spec = _data['visualSpec'] as Map<String, dynamic>?;
      if (spec != null) {
        return QuestionDiagram(spec: spec);
      }
      final text = _data['visualText'] as String? ?? '';
      if (text.isNotEmpty) {
        return Text(
          persianDigits(text),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        );
      }
    }
    return const SizedBox(height: 20);
  }

  Widget _interaction() {
    final spec = _data['visualSpec'] as Map<String, dynamic>?;
    if (_isDiagramChoice && spec?['type'] == 'reflectionChoice') {
      final candidates = spec!['candidates'] as List;
      return GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: 104,
        ),
        children: [
          for (var i = 0; i < candidates.length; i++)
            _answerTile(
              _choices[i],
              _pairs[-1] == i,
              () => setState(() => _pairs[-1] = i),
              height: 104,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: QuestionDiagram(
                        spec: {
                          'type': 'reflection',
                          'source': spec['source'],
                          'candidate': candidates[i],
                        },
                      ),
                    ),
                  ),
                  Text(
                    _choices[i],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    if (_type == 'pizza' || _isDiagramChoice) {
      return GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: _choiceTileHeight,
        ),
        children: List.generate(
          _choices.length,
          (i) => _answerTile(
            _choices[i],
            _pairs[-1] == i,
            () => setState(() => _pairs[-1] = i),
            height: _choiceTileHeight,
          ),
        ),
      );
    }
    if (_type == 'apples') {
      final keys = ['۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹', 'پاک', '۰'];
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.5,
        children: keys
            .map(
              (key) => _answerTile(
                key,
                false,
                () => setState(
                  () => _typed = key == 'پاک'
                      ? ''
                      : (_typed + key).substring(
                          0,
                          (_typed + key).length.clamp(0, 3),
                        ),
                ),
                height: 50,
              ),
            )
            .toList(),
      );
    }
    if (_type == 'wordMatch') {
      final leftWords = _matchLeftWords;
      final rightWords = _matchRightWords;
      const colors = [Color(0xFF1FA6A0), Color(0xFF8A6FD1), Color(0xFFE4578A)];
      const order = [0, 1, 2];
      return SizedBox(
        height: 284,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = (constraints.maxWidth * .18).clamp(36.0, 60.0);
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MatchLinesPainter(
                      pairs: Map.of(_pairs),
                      order: order,
                      gap: gap,
                      colors: colors,
                      direction: Directionality.of(context),
                      reverseRows: true,
                    ),
                  ),
                ),
                for (var i = 0; i < 3; i++) ...[
                  PositionedDirectional(
                    top: i * 98,
                    end: 0,
                    start: (constraints.maxWidth + gap) / 2,
                    child: _answerTile(
                      leftWords[i],
                      _pickedWord == i,
                      () => setState(() {
                        _pickedWord = _pickedWord == i ? null : i;
                      }),
                      height: 88,
                      borderColor: _pickedWord == i || _pairs.containsKey(i)
                          ? colors[i]
                          : null,
                    ),
                  ),
                  PositionedDirectional(
                    top: i * 98,
                    start: 0,
                    end: (constraints.maxWidth + gap) / 2,
                    child: _answerTile(
                      rightWords[i],
                      _pairs.containsValue(i),
                      () => setState(() {
                        if (_pickedWord == null) {
                          final existing = _pairs.entries.where(
                            (entry) => entry.value == i,
                          );
                          if (existing.isNotEmpty) {
                            _pickedWord = existing.first.key;
                          }
                          return;
                        }
                        if (_pairs[_pickedWord!] == i) {
                          _pairs.remove(_pickedWord);
                          _pickedWord = null;
                          return;
                        }
                        _pairs.removeWhere(
                          (key, value) => key == _pickedWord || value == i,
                        );
                        _pairs[_pickedWord!] = i;
                        _pickedWord = null;
                      }),
                      height: 88,
                      borderColor: _pairs.containsValue(i)
                          ? colors[_pairs.entries
                                .firstWhere((entry) => entry.value == i)
                                .key]
                          : null,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      );
    }
    if (_type == 'match' || _type == 'connectors') {
      final order = _shapeOrder;
      const colors = [Color(0xFF1FA6A0), Color(0xFF8A6FD1), Color(0xFFE4578A)];
      return SizedBox(
        height: 284,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = (constraints.maxWidth * .18).clamp(36.0, 60.0);
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MatchLinesPainter(
                      pairs: Map.of(_pairs),
                      order: order,
                      gap: gap,
                      colors: colors,
                      direction: Directionality.of(context),
                    ),
                  ),
                ),
                for (var i = 0; i < 3; i++) ...[
                  PositionedDirectional(
                    top: i * 98,
                    start: 0,
                    end: (constraints.maxWidth + gap) / 2,
                    child: _answerTile(
                      _wordChoices[i],
                      _pickedWord == i,
                      () => setState(() => _pickedWord = i),
                      height: 88,
                      borderColor: _pickedWord == i || _pairs.containsKey(i)
                          ? colors[i]
                          : null,
                    ),
                  ),
                  PositionedDirectional(
                    top: i * 98,
                    end: 0,
                    start: (constraints.maxWidth + gap) / 2,
                    child: _answerTile(
                      '',
                      false,
                      () {
                        setState(() {
                          if (_pickedWord == null) {
                            final existing = _pairs.entries.where(
                              (entry) => entry.value == order[i],
                            );
                            if (existing.isNotEmpty) {
                              _pickedWord = existing.first.key;
                            }
                            return;
                          }
                          if (_pickedWord ==
                              _pairs.entries
                                  .where((entry) => entry.value == order[i])
                                  .firstOrNull
                                  ?.key) {
                            _pairs.remove(_pickedWord);
                            _pickedWord = null;
                            return;
                          }
                          _pairs.removeWhere((key, value) => value == order[i]);
                          _pairs[_pickedWord!] = order[i];
                          _pickedWord = null;
                        });
                      },
                      height: 88,
                      child: _MiniPie(degrees: order[i]),
                      borderColor: _pairs.containsValue(order[i])
                          ? colors[_pairs.entries
                                .firstWhere((entry) => entry.value == order[i])
                                .key]
                          : null,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      );
    }
    if (_type == 'letters') {
      final letters = _sentenceWords;
      final available = List.generate(
        letters.length,
        (i) => i,
      ).where((i) => !_wordOrder.contains(i)).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 92,
            child: Center(
              child: _wordWrap(
                _wordOrder,
                letters,
                onTap: (index) => setState(() => _wordOrder.remove(index)),
                placed: true,
                letterTiles: true,
              ),
            ),
          ),
          const _DashedDivider(),
          const SizedBox(height: 12),
          _wordWrap(
            available,
            letters,
            onTap: (index) => setState(() => _wordOrder.add(index)),
            letterTiles: true,
          ),
        ],
      );
    }
    if (_isWordOrder) {
      final words = _sentenceWords;
      final available = List.generate(
        words.length,
        (i) => i,
      ).where((i) => !_wordOrder.contains(i)).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FCFC),
              border: Border.all(color: const Color(0xFFE2ECEE)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: _wordWrap(
              _wordOrder,
              words,
              onTap: (index) => setState(() => _wordOrder.remove(index)),
              placed: true,
              letterTiles: _type == 'letters',
            ),
          ),
          const SizedBox(height: 12),
          const _DashedDivider(),
          const SizedBox(height: 12),
          _wordWrap(
            available,
            words,
            onTap: (index) => setState(() => _wordOrder.add(index)),
            letterTiles: _type == 'letters',
          ),
        ],
      );
    }
    if (_type == 'order') {
      final nums = _numbers;
      return ReorderableListView.builder(
        shrinkWrap: true,
        buildDefaultDragHandles: false,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _order.length,
        onReorder: (from, to) => setState(() {
          if (to > from) to--;
          final item = _order.removeAt(from);
          _order.insert(to, item);
          _orderTouched = true;
        }),
        itemBuilder: (context, i) => ReorderableDragStartListener(
          key: ValueKey('num-${_order[i]}'),
          index: i,
          enabled: !_done,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFC5DDE8), width: 3),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                _fa(nums[_order[i]]),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _wordWrap(
    List<int> indices,
    List<String> words, {
    required ValueChanged<int> onTap,
    bool placed = false,
    bool letterTiles = false,
  }) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final index in indices)
        InkWell(
          onTap: _done ? null : () => onTap(index),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 13,
              vertical: letterTiles ? 16 : 10,
            ),
            decoration: BoxDecoration(
              color: placed ? const Color(0xFFE8F7F5) : Colors.white,
              border: Border.all(
                color: placed ? _teal : const Color(0xFF51AAA6),
                width: 2.5,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              words[index],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: letterTiles ? 23 : 20,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _answerTile(
    String label,
    bool active,
    VoidCallback onTap, {
    required double height,
    Widget? child,
    Color? borderColor,
  }) => InkWell(
    onTap: _done ? null : onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFFFF4D9) : Colors.white,
        border: Border.all(
          color:
              borderColor ??
              (active ? const Color(0xFFF28C28) : const Color(0xFFC5DDE8)),
          width: 3,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child:
          child ??
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: widget.chapter.course == 'فارسی' ? 17 : 18,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
    ),
  );

  void _openProfileSettings({bool me = false}) => setState(() {
    _openMeTab = me;
    _settings = true;
  });

  Widget _settingsPage() => ProfileSettingsPage(
    profile: LearnerProfile(
      nickname: widget.profile.nickname,
      companion: _buddy,
      grade: widget.profile.grade,
      course: widget.profile.course,
    ),
    prefs: widget.prefs,
    diamondCount: _diamondCount,
    coinCount: _coinCount,
    initialMeTab: _openMeTab,
    onExitChapter: () async {
      await _saveProgress();
      if (mounted) widget.onExit();
    },
    onProfileChanged: (profile) {
      widget.onProfileChanged?.call(profile);
      setState(() => _buddy = profile.companion);
      if (profile.course != widget.profile.course) {
        unawaited(
          _saveProgress().whenComplete(() {
            if (mounted) widget.onExit();
          }),
        );
      }
    },
    onPreferencesChanged: () {
      setState(() {
        _helperOn = widget.prefs.getBool('feedback_helper_enabled') ?? true;
        _soundEnabled = widget.prefs.getBool('feedback_sound_enabled') ?? true;
      });
      if (!_soundEnabled) unawaited(_feedbackVoice.stop());
    },
    onBack: () => setState(() {
      _coinCount = coinBalance(widget.prefs);
      _settings = false;
    }),
  );
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      28,
      (index) => Expanded(
        child: Container(
          height: 2.5,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          color: const Color(0xFFC5DDE8),
        ),
      ),
    ),
  );
}

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({
    required this.profile,
    required this.prefs,
    required this.diamondCount,
    this.coinCount = 0,
    required this.onBack,
    required this.onProfileChanged,
    this.onPreferencesChanged,
    this.onExitChapter,
    this.initialMeTab = true,
    super.key,
  });
  final LearnerProfile profile;
  final SharedPreferences prefs;
  final int diamondCount;
  final int coinCount;
  final VoidCallback onBack;
  final ValueChanged<LearnerProfile> onProfileChanged;
  final VoidCallback? onPreferencesChanged;
  final VoidCallback? onExitChapter;
  final bool initialMeTab;

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  late bool onMe = widget.initialMeTab;
  late int balance = widget.coinCount;
  late bool helper = widget.prefs.getBool('feedback_helper_enabled') ?? true;
  late bool sound = widget.prefs.getBool('feedback_sound_enabled') ?? true;
  late String buddy = widget.profile.companion;
  late final Future<String?> release = _loadRelease();

  Future<String?> _loadRelease() async {
    final latest = await latestDarsatoRelease();
    if (latest != null) {
      await widget.prefs.setString('github_release_version', latest);
      return latest;
    }
    return widget.prefs.getString('github_release_version');
  }

  void _toggle(bool isSound) {
    setState(() {
      if (isSound) {
        sound = !sound;
      } else {
        helper = !helper;
      }
    });
    widget.prefs.setBool(
      isSound ? 'feedback_sound_enabled' : 'feedback_helper_enabled',
      isSound ? sound : helper,
    );
    widget.onPreferencesChanged?.call();
  }

  Widget _tab(bool me, String label) => Expanded(
    child: Semantics(
      selected: onMe == me,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => onMe = me),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: onMe == me ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _rewardCard({
    required Widget icon,
    required int count,
    required String title,
    required String description,
    required Color color,
  }) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox.square(dimension: 28, child: FittedBox(child: icon)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_fa(count)} $title',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(fontSize: 12, height: 1.5, color: _ink),
          ),
        ],
      ),
    ),
  );

  Future<void> _editName() async {
    final controller = TextEditingController(text: widget.profile.nickname);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تغییر نام', textAlign: TextAlign.start),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 20,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.start,
            decoration: const InputDecoration(
              labelText: 'اسم یا لقب تو',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) Navigator.of(dialogContext).pop(value);
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    widget.onProfileChanged(
      LearnerProfile(
        nickname: name,
        companion: buddy,
        grade: widget.profile.grade,
        course: widget.profile.course,
      ),
    );
  }

  Widget _meContent(double minHeight) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox.square(
                  dimension: 64,
                  child: CustomPaint(painter: _ProfileSilhouettePainter()),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.profile.nickname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'ویرایش نام',
                            onPressed: _editName,
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: _ink,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'سلام! خوش برگشتی',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF3D566B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _rewardCard(
                    icon: const _DiamondIcon(size: 44),
                    count: widget.diamondCount,
                    title: 'الماس',
                    description: 'با پایان هر فصل',
                    color: const Color(0xFFE0EDF7),
                  ),
                  const SizedBox(width: 12),
                  _rewardCard(
                    icon: const _CoinIcon(size: 44),
                    count: balance,
                    title: 'سکه',
                    description: 'هر پاسخ درست در بار اول، بدون کمک',
                    color: const Color(0xFFF5E8CD),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CollectibleCollection(
              prefs: widget.prefs,
              onChanged: () =>
                  setState(() => balance = coinBalance(widget.prefs)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _googleSignInSection() => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Column(
      children: [
        const Text(
          'پیشرفتت در دستگاه‌های دیگر هم می‌ماند',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Color(0xFF3D566B)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                content: const Text('ورود با گوگل هنوز در دسترس نیست.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('باشه'),
                  ),
                ],
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _ink,
              side: const BorderSide(color: Color(0xFFC9DDE8), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'ورود با گوگل',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _settingsContent() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Text(
            'همراه من',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          Semantics(
            button: true,
            toggled: sound,
            label: 'صدای همراه',
            child: IconButton(
              tooltip: sound ? 'خاموش‌کردن صدای همراه' : 'روشن‌کردن صدای همراه',
              onPressed: () => _toggle(true),
              icon: Icon(
                sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: _ink,
              ),
            ),
          ),
          const Spacer(),
          Semantics(
            label: 'همراه من',
            child: Switch(value: helper, onChanged: (_) => _toggle(false)),
          ),
        ],
      ),
      if (helper) ...[
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.7,
          children: [
            for (final name in ['نیکا', 'آوا', 'آرش', 'تندر'])
              OutlinedButton(
                onPressed: () {
                  setState(() => buddy = name);
                  widget.onProfileChanged(
                    LearnerProfile(
                      nickname: widget.profile.nickname,
                      companion: name,
                      grade: widget.profile.grade,
                      course: widget.profile.course,
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  side: BorderSide(
                    color: buddy == name
                        ? const Color(0xFFD96F14)
                        : const Color(0xFFC9DDE8),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DesignedAvatar(
                      name: name,
                      mood: CompanionMood.neutral,
                      size: 38,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
      if (widget.onExitChapter != null) ...[
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: widget.onExitChapter,
          icon: const Icon(Icons.menu_book_rounded, size: 22),
          label: const Text('بازگشت به فصل‌ها'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            foregroundColor: _ink,
            side: const BorderSide(color: Color(0xFFC9DDE8), width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ],
      _googleSignInSection(),
      const SizedBox(height: 12),
      FutureBuilder<String?>(
        future: release,
        builder: (context, snapshot) => Text(
          snapshot.data == null
              ? 'نسخه در دسترس نیست'
              : 'نسخهٔ ${persianDigits(snapshot.data!)}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: Color(0xFF647789)),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFE3EEF4),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            _tab(true, 'من'),
            const SizedBox(width: 4),
            _tab(false, 'تنظیمات'),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: onMe
                ? _meContent(constraints.maxHeight)
                : _settingsContent(),
          ),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 56,
        child: FilledButton(
          onPressed: widget.onBack,
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: _ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: const Text(
            'برگشت',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    ],
  );
}

class _ProfileSilhouettePainter extends CustomPainter {
  const _ProfileSilhouettePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    canvas.drawCircle(
      const Offset(24, 24),
      24,
      Paint()..color = const Color(0xFFD5E3EC),
    );
    final ink = Paint()..color = const Color(0xFF526879);
    canvas.drawCircle(const Offset(24, 18), 8, ink);
    final body = Path()
      ..moveTo(9, 41)
      ..cubicTo(11, 23, 39, 23, 39, 41)
      ..quadraticBezierTo(24, 53, 9, 41)
      ..close();
    canvas.drawPath(body, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ProfileSilhouettePainter oldDelegate) => false;
}

enum _PracticeSlot { content, help, check, alternate }

// Keep the help control anchored in the practice area while content changes.
class _PracticeLayoutDelegate extends MultiChildLayoutDelegate {
  _PracticeLayoutDelegate({required this.hasHelp, required this.hasAlternate});
  final bool hasHelp;
  final bool hasAlternate;
  static const gap = 14.0;

  @override
  void performLayout(Size size) {
    final helpHeight = hasHelp ? 44.0 : 0.0;
    final alternateHeight = hasAlternate ? 52.0 : 0.0;
    const checkHeight = 56.0;
    final gaps = gap * (1 + (hasHelp ? 1 : 0) + (hasAlternate ? 1 : 0));
    final available = math.max(
      0.0,
      size.height - helpHeight - checkHeight - alternateHeight - gaps,
    );
    final content = layoutChild(
      _PracticeSlot.content,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: available,
      ),
    );
    final spare = math.max(0.0, available - content.height);
    var y = content.height;
    if (hasHelp) {
      y += gap + spare / 2;
      layoutChild(
        _PracticeSlot.help,
        BoxConstraints.tight(Size(size.width, helpHeight)),
      );
      final minHelpTop = content.height + gap;
      final maxHelpTop = math.max(
        minHelpTop,
        size.height - helpHeight - checkHeight - gap,
      );
      final helpTop = (size.height * 0.53)
          .clamp(minHelpTop, maxHelpTop)
          .toDouble();
      positionChild(_PracticeSlot.help, Offset(0, helpTop));
      y += helpHeight + gap + spare / 2;
    } else {
      y += gap + spare;
    }
    layoutChild(
      _PracticeSlot.check,
      BoxConstraints.tight(Size(size.width, checkHeight)),
    );
    positionChild(_PracticeSlot.check, Offset(0, y));
    if (hasAlternate) {
      layoutChild(
        _PracticeSlot.alternate,
        BoxConstraints.tight(Size(size.width, alternateHeight)),
      );
      positionChild(_PracticeSlot.alternate, Offset(0, y + checkHeight + gap));
    }
  }

  @override
  bool shouldRelayout(covariant _PracticeLayoutDelegate oldDelegate) =>
      hasHelp != oldDelegate.hasHelp ||
      hasAlternate != oldDelegate.hasAlternate;
}

class _PizzaPainter extends CustomPainter {
  const _PizzaPainter(this.part);
  final int part;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 3;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    const slice = 2 * math.pi / 8;
    for (var i = 0; i < 8; i++) {
      canvas.drawArc(
        bounds,
        -math.pi / 2 + i * slice,
        slice,
        true,
        Paint()..color = i < part ? _gold : const Color(0xFFFFF4D9),
      );
    }
    final divider = Paint()
      ..color = const Color(0xFF8A5A2B)
      ..strokeWidth = 1;
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * slice;
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        divider,
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFC9853B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(covariant _PizzaPainter oldDelegate) =>
      oldDelegate.part != part;
}

class _MatchLinesPainter extends CustomPainter {
  const _MatchLinesPainter({
    required this.pairs,
    required this.order,
    required this.gap,
    required this.colors,
    required this.direction,
    this.reverseRows = false,
  });
  final Map<int, int> pairs;
  final List<int> order;
  final double gap;
  final List<Color> colors;
  final TextDirection direction;
  final bool reverseRows;

  @override
  void paint(Canvas canvas, Size size) {
    for (final entry in pairs.entries) {
      final row = order.indexOf(entry.value);
      if (row < 0 || entry.key < 0 || entry.key >= colors.length) continue;
      final fromRow = reverseRows ? row : entry.key;
      final toRow = reverseRows ? entry.key : row;
      canvas.drawLine(
        Offset(
          direction == TextDirection.rtl
              ? (size.width + gap) / 2
              : (size.width - gap) / 2,
          fromRow * 98 + 44,
        ),
        Offset(
          direction == TextDirection.rtl
              ? (size.width - gap) / 2
              : (size.width + gap) / 2,
          toRow * 98 + 44,
        ),
        Paint()
          ..color = colors[entry.key]
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MatchLinesPainter oldDelegate) => true;
}

class _MiniPie extends StatelessWidget {
  const _MiniPie({required this.degrees});
  final int degrees;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(56),
    painter: _MiniPiePainter(degrees),
  );
}

class _MiniPiePainter extends CustomPainter {
  const _MiniPiePainter(this.degrees);
  final int degrees;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFF4D9));
    canvas.drawArc(
      rect,
      -math.pi / 2,
      degrees * math.pi / 180,
      true,
      Paint()..color = _gold,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFC9853B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniPiePainter oldDelegate) =>
      oldDelegate.degrees != degrees;
}
