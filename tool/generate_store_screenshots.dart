import 'dart:io';

import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/data/progress_repository.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/domain/exam_generator.dart';
import 'package:code_route_be/domain/flashcard_engine.dart';
import 'package:code_route_be/state/app_state.dart';
import 'package:code_route_be/ui/screens/app_shell.dart';
import 'package:code_route_be/ui/screens/exam/exam_play_screen.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_play_screen.dart';
import 'package:code_route_be/ui/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFontFamily(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(
      Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(bytes))),
    );
  }
  await loader.load();
}

Directory _findMaterialFontsDir() {
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate1 = Directory(
      '${dir.path}${Platform.pathSeparator}bin${Platform.pathSeparator}cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
    );
    if (candidate1.existsSync() &&
        File('${candidate1.path}${Platform.pathSeparator}materialicons-regular.otf')
            .existsSync()) {
      return candidate1;
    }
    final candidate2 = Directory(
      '${dir.path}${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
    );
    if (candidate2.existsSync() &&
        File('${candidate2.path}${Platform.pathSeparator}materialicons-regular.otf')
            .existsSync()) {
      return candidate2;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      break;
    }
    dir = parent;
  }
  throw StateError(
    'Could not locate Flutter SDK material_fonts directory from ${Platform.resolvedExecutable}',
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.light,
    home: child,
  );
}

Future<AppState> _buildDemoAppState({
  required List<Question> questions,
  required AppLocale locale,
  required DateTime fixedNow,
}) async {
  final masteredIds = questions.take(234).map((q) => q.id).toSet();
  final missedIds = questions
      .skip(234)
      .take(3)
      .map((q) => q.id)
      .toList(growable: false);
  final bookmarkedIds = questions
      .where((q) => q.visual?.type == VisualType.diagram)
      .take(4)
      .map((q) => q.id)
      .toSet();

  final progress = UserProgress(
    xp: 1450,
    dailyStreak: 7,
    bestStreak: 12,
    lastStudiedDate: FlashcardEngine.formatDate(fixedNow),
    masteredQuestionIds: masteredIds,
    missedQueue: <String, int>{for (final id in missedIds) id: 1},
    bookmarkedQuestionIds: bookmarkedIds,
    dailyCardsCompleted: 12,
    dailyGoalDate: FlashcardEngine.formatDate(fixedNow),
    dailyGoalTarget: 15,
    examHistory: <ExamSummary>[
      ExamSummary(
        completedAt: fixedNow.subtract(const Duration(days: 1)),
        score: 46,
        passed: true,
        majorInfractionCount: 0,
        standardMistakeCount: 4,
      ),
      ExamSummary(
        completedAt: fixedNow.subtract(const Duration(days: 3)),
        score: 44,
        passed: true,
        majorInfractionCount: 0,
        standardMistakeCount: 6,
      ),
    ],
  );

  final repo = _InMemoryProgressRepository(
    locale: locale,
    progress: progress,
  );

  final appState = AppState(
    questionRepository: _StaticQuestionRepository(questions),
    progressRepository: repo,
    clock: () => fixedNow,
  );
  await appState.init();
  return appState;
}

class _InMemoryProgressRepository extends ProgressRepository {
  _InMemoryProgressRepository({
    required this._locale,
    required this._progress,
  });

  AppLocale _locale;
  bool _soundEnabled = true;
  bool _examVoiceEnabled = false;
  ThemeMode _themeMode = ThemeMode.light;
  UserProgress _progress;

  @override
  Future<AppLocale> loadLocale() async => _locale;

  @override
  Future<void> saveLocale(AppLocale locale) async => _locale = locale;

  @override
  Future<bool> loadSoundEnabled() async => _soundEnabled;

  @override
  Future<void> saveSoundEnabled(bool enabled) async => _soundEnabled = enabled;

  @override
  Future<bool> loadExamVoiceEnabled() async => _examVoiceEnabled;

  @override
  Future<void> saveExamVoiceEnabled(bool enabled) async =>
      _examVoiceEnabled = enabled;

  @override
  Future<ThemeMode> loadThemeMode() async => _themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async => _themeMode = mode;

  @override
  Future<UserProgress> loadProgress() async => _progress;

  @override
  Future<void> saveProgress(UserProgress progress) async =>
      _progress = progress;

  @override
  Future<void> clearProgress() async => _progress = UserProgress.initial();
}

class _StaticQuestionRepository extends QuestionRepository {
  _StaticQuestionRepository(this._questions);

  final List<Question> _questions;

  @override
  Future<List<Question>> loadAll() async => _questions;
}

Future<void> _precacheAppImagesAndSvgs(WidgetTester tester) async {
  final ctx = tester.element(find.byType(MaterialApp));
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage('assets/icons/app_icon_1024.png'),
      ctx,
    );
  });
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixedNow = DateTime(2026, 12, 23, 14, 0);
  late List<Question> allQuestions;

  setUpAll(() async {
    await _loadFontFamily('PlusJakartaSans', const <String>[
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
      'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    ]);

    final materialFontsDir = _findMaterialFontsDir();
    final sep = Platform.pathSeparator;
    await _loadFontFamily('MaterialIcons', <String>[
      '${materialFontsDir.path}${sep}materialicons-regular.otf',
    ]);
    await _loadFontFamily('Roboto', <String>[
      '${materialFontsDir.path}${sep}roboto-regular.ttf',
      '${materialFontsDir.path}${sep}roboto-medium.ttf',
      '${materialFontsDir.path}${sep}roboto-bold.ttf',
    ]);

    allQuestions = await QuestionRepository().loadAll();
  });

  for (final entry in <(AppLocale, String)>[
    (AppLocale.fr, 'fr'),
    (AppLocale.nl, 'nl'),
    (AppLocale.de, 'de'),
  ]) {
    final locale = entry.$1;
    final lang = entry.$2;

    testWidgets('Generate Play Store screenshots ($lang)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        tester.view.devicePixelRatio = 2.5;
        tester.view.physicalSize = const Size(1080, 1920);
        addTearDown(tester.view.reset);

        final appState = await _buildDemoAppState(
          questions: allQuestions,
          locale: locale,
          fixedNow: fixedNow,
        );

        // 1. Home Bento Dashboard
        await tester.pumpWidget(
          _wrap(AppShell(appState: appState, selectedIndex: 0)),
        );
        await _precacheAppImagesAndSvgs(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../assets/store/screenshots/$lang/01_home.png'),
        );

        // 2. Flashcards Play with rich SVG traffic diagram + bookmark ON
        final diagramQuestion = allQuestions.firstWhere(
          (q) =>
              q.visual?.type == VisualType.diagram &&
              (q.visual?.refs.any((r) => r.contains('roundabout_two_lanes')) ??
                  false),
          orElse: () => allQuestions.firstWhere(
            (q) => q.visual?.type == VisualType.diagram,
          ),
        );
        final restDeck = allQuestions
            .where((q) => q.id != diagramQuestion.id)
            .take(9)
            .toList(growable: false);
        final flashcardDeck = <ExamQuestionItem>[
          ExamQuestionItem(
            question: diagramQuestion,
            shuffledChoices: diagramQuestion.choices,
          ),
          for (final q in restDeck)
            ExamQuestionItem(question: q, shuffledChoices: q.choices),
        ];
        if (!appState.isBookmarked(diagramQuestion.id)) {
          await appState.toggleBookmark(diagramQuestion.id);
        }
        await tester.pumpWidget(
          _wrap(
            FlashcardPlayScreen(
              deck: flashcardDeck,
              deckTitle: appState.strings.topicTitle(diagramQuestion.topic),
              appState: appState,
            ),
          ),
        );
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../assets/store/screenshots/$lang/02_flashcards.png',
          ),
        );

        // 3. 50-Question Exam Play with vivid Belgian road sign + live 12s timer
        final signQuestion = allQuestions.firstWhere(
          (q) =>
              q.visual?.type == VisualType.sign &&
              (q.visual?.refs.any(
                    (r) => r == 'B9' || r == 'A45' || r == 'B1',
                  ) ??
                  false),
          orElse: () => allQuestions.firstWhere(
            (q) => q.visual?.type == VisualType.sign,
          ),
        );
        final examQuestions = <ExamQuestionItem>[
          ExamQuestionItem(
            question: signQuestion,
            shuffledChoices: signQuestion.choices,
          ),
          for (final q in allQuestions
              .where((q) => q.id != signQuestion.id)
              .take(49))
            ExamQuestionItem(question: q, shuffledChoices: q.choices),
        ];
        await tester.pumpWidget(
          _wrap(ExamPlayScreen(questions: examQuestions, appState: appState)),
        );
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../assets/store/screenshots/$lang/03_exam.png'),
        );
        // Unmount cleanly so no countdown timers remain pending.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        // 4. Visual Sign & Rules Guide (58 Belgian SVG signs)
        await tester.pumpWidget(
          _wrap(AppShell(appState: appState, selectedIndex: 3)),
        );
        await _precacheAppImagesAndSvgs(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../assets/store/screenshots/$lang/04_guide.png'),
        );

        // 5. Progress & Exam Readiness (STORE_RELEASE=true: no Buy Me a Coffee)
        await tester.pumpWidget(
          _wrap(AppShell(appState: appState, selectedIndex: 4)),
        );
        await _precacheAppImagesAndSvgs(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../assets/store/screenshots/$lang/05_progress.png',
          ),
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
