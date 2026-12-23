import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/data/progress_repository.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/state/app_state.dart';
import 'package:code_route_be/state/feedback_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Question _makeQuestion(
  String id, {
  TopicId topic = TopicId.priority,
  RegionCode region = RegionCode.all,
  bool isMajor = false,
}) {
  return Question(
    id: id,
    topic: topic,
    region: region,
    isMajorInfraction: isMajor,
    prompt: LocalizedText(fr: 'Question $id ?', nl: 'Vraag $id?'),
    choices: const <Choice>[
      Choice(
        id: 'a',
        text: LocalizedText(fr: 'Choix A', nl: 'Keuze A'),
      ),
      Choice(
        id: 'b',
        text: LocalizedText(fr: 'Choix B', nl: 'Keuze B'),
      ),
      Choice(
        id: 'c',
        text: LocalizedText(fr: 'Choix C', nl: 'Keuze C'),
      ),
      Choice(
        id: 'd',
        text: LocalizedText(fr: 'Choix D', nl: 'Keuze D'),
      ),
    ],
    correctChoiceId: 'b',
    explanation: LocalizedText(fr: 'Explication $id', nl: 'Uitleg $id'),
  );
}

ExamAnswer _makeAnswer(
  Question question, {
  required bool isCorrect,
  bool timedOut = false,
}) {
  return ExamAnswer(
    question: question,
    presentedChoices: question.choices,
    selectedChoiceId: timedOut ? null : (isCorrect ? 'b' : 'a'),
    timedOut: timedOut,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('ProgressRepository', () {
    test('defaults to French locale, sound enabled, and empty UserProgress', () async {
      expect(ProgressRepository.localeKey, 'locale');
      expect(ProgressRepository.soundEnabledKey, 'sound_enabled');
      expect(ProgressRepository.userProgressKey, 'user_progress_v1');

      final repo = ProgressRepository();

      expect(await repo.loadLocale(), AppLocale.fr);
      expect(await repo.loadSoundEnabled(), isTrue);
      expect(await repo.loadProgress(), equals(UserProgress.initial()));

      // Belgian German ('de') is a supported national locale.
      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressRepository.localeKey: 'de',
      });
      final deRepo = ProgressRepository();
      expect(await deRepo.loadLocale(), AppLocale.de);

      // Unknown locale code falls back safely to AppLocale.fr.
      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressRepository.localeKey: 'es',
      });
      final fallbackRepo = ProgressRepository();
      expect(await fallbackRepo.loadLocale(), AppLocale.fr);
    });

    test('persists and reloads locale, sound toggle, and UserProgress', () async {
      final repo = ProgressRepository();
      final examTime = DateTime.utc(2026, 12, 20, 15, 45);
      final savedProgress = UserProgress(
        xp: 620,
        dailyStreak: 4,
        bestStreak: 8,
        lastStudiedDate: '2026-12-20',
        masteredQuestionIds: const <String>{'spd_001', 'pri_003'},
        missedQueue: const <String, int>{'sgn_004': 1, 'saf_002': 0},
        examHistory: <ExamSummary>[
          ExamSummary(
            completedAt: examTime,
            score: 46,
            passed: true,
            majorInfractionCount: 0,
            standardMistakeCount: 4,
          ),
        ],
      );

      await repo.saveLocale(AppLocale.nl);
      await repo.saveSoundEnabled(false);
      await repo.saveProgress(savedProgress);

      final rawPrefs = await SharedPreferences.getInstance();
      expect(rawPrefs.getString(ProgressRepository.localeKey), 'nl');
      expect(rawPrefs.getBool(ProgressRepository.soundEnabledKey), isFalse);
      expect(rawPrefs.getString(ProgressRepository.userProgressKey), isNotEmpty);

      final reloadedRepo = ProgressRepository(preferences: rawPrefs);
      expect(await reloadedRepo.loadLocale(), AppLocale.nl);
      expect(await reloadedRepo.loadSoundEnabled(), isFalse);
      expect(await reloadedRepo.loadProgress(), equals(savedProgress));
    });

    test(
      'recovers safely to UserProgress.initial() when stored JSON is corrupted or wrong schema',
      () async {
        const corruptPayloads = <String>[
          '',
          '{corrupt_json_missing_closing_brace',
          'not json at all',
          'null',
          '42',
          '"just a string"',
          '[1, 2, 3]',
          '{"xp": "not_an_int"}',
          '{"dailyStreak": false}',
          '{"masteredQuestionIds": "not_a_list"}',
          '{"masteredQuestionIds": [123]}',
          '{"missedQueue": [1, 2]}',
          '{"missedQueue": {"spd_001": "wrong_count_type"}}',
          '{"examHistory": "not_a_list"}',
          '{"examHistory": ["not_a_map"]}',
          '{"examHistory": [{"completedAt": "invalid-date", "score": 41, "passed": true, "majorInfractionCount": 0, "standardMistakeCount": 9}]}',
          '{"examHistory": [{"completedAt": "2026-12-23T10:00:00Z", "score": "bad"}]}',
        ];

        for (final payload in corruptPayloads) {
          SharedPreferences.setMockInitialValues(<String, Object>{
            ProgressRepository.userProgressKey: payload,
          });
          final repo = ProgressRepository();
          final loaded = await repo.loadProgress();
          expect(
            loaded,
            equals(UserProgress.initial()),
            reason: 'Expected safe fallback for payload: $payload',
          );
        }

        // Also guard against wrong primitive value types stored directly in SharedPreferences.
        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressRepository.localeKey: 999,
          ProgressRepository.soundEnabledKey: 'not_a_bool',
          ProgressRepository.userProgressKey: 12345,
        });
        final wrongTypeRepo = ProgressRepository();
        expect(await wrongTypeRepo.loadLocale(), AppLocale.fr);
        expect(await wrongTypeRepo.loadSoundEnabled(), isTrue);
        expect(await wrongTypeRepo.loadProgress(), equals(UserProgress.initial()));
      },
    );

    test(
      'clearProgress resets user_progress_v1 while preserving locale and soundEnabled',
      () async {
        final repo = ProgressRepository();
        await repo.saveLocale(AppLocale.nl);
        await repo.saveSoundEnabled(false);
        await repo.saveProgress(
          UserProgress.initial().copyWith(
            xp: 350,
            dailyStreak: 3,
            bestStreak: 5,
            lastStudiedDate: '2026-12-23',
            masteredQuestionIds: const <String>{'spd_001'},
          ),
        );

        await repo.clearProgress();

        final rawPrefs = await SharedPreferences.getInstance();
        expect(rawPrefs.get(ProgressRepository.userProgressKey), isNull);
        expect(await repo.loadProgress(), equals(UserProgress.initial()));
        expect(await repo.loadLocale(), AppLocale.nl);
        expect(await repo.loadSoundEnabled(), isFalse);
      },
    );
  });

  group('AppState', () {
    test(
      'AppState.init loads questions and persisted preferences, and setLocale switches FR<->NL live without wiping progress',
      () async {
        final seededProgress = UserProgress.initial().copyWith(
          xp: 280,
          dailyStreak: 2,
          bestStreak: 4,
          lastStudiedDate: '2026-12-22',
          masteredQuestionIds: const <String>{'spd_001', 'sgn_002'},
          missedQueue: const <String, int>{'pri_001': 1},
        );

        // Put corrupt JSON first to confirm AppState.init survives startup corruption,
        // then test full seeded load + live FR<->NL switching.
        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressRepository.userProgressKey: '{broken_startup_json',
        });
        final corruptBootState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
        );
        await corruptBootState.init();
        expect(corruptBootState.isLoaded, isTrue);
        expect(corruptBootState.progress, equals(UserProgress.initial()));
        expect(corruptBootState.questions, isNotEmpty);

        // Now test normal seeded startup and live locale switching.
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final setupRepo = ProgressRepository();
        await setupRepo.saveLocale(AppLocale.fr);
        await setupRepo.saveSoundEnabled(true);
        await setupRepo.saveProgress(seededProgress);

        final appState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
        );

        expect(appState.isLoaded, isFalse);
        expect(appState.questions, isEmpty);

        var notifications = 0;
        appState.addListener(() {
          notifications++;
        });

        await appState.init();

        expect(appState.isLoaded, isTrue);
        expect(appState.questions.length, greaterThanOrEqualTo(160));
        expect(appState.locale, AppLocale.fr);
        expect(appState.strings.locale, AppLocale.fr);
        expect(appState.strings.navProgress, 'Progrès');
        expect(appState.soundEnabled, isTrue);
        expect(appState.progress, equals(seededProgress));
        expect(notifications, 1);

        // Switch FR -> NL live: strings update, progress unaffected, persisted.
        await appState.setLocale(AppLocale.nl);
        expect(appState.locale, AppLocale.nl);
        expect(appState.strings.locale, AppLocale.nl);
        expect(appState.strings.navProgress, 'Voortgang');
        expect(appState.progress, equals(seededProgress));
        expect(notifications, 2);
        expect(await ProgressRepository().loadLocale(), AppLocale.nl);

        // Toggle sound -> persisted and notifies.
        await appState.toggleSound();
        expect(appState.soundEnabled, isFalse);
        expect(notifications, 3);
        expect(await ProgressRepository().loadSoundEnabled(), isFalse);

        // Switch NL -> DE live: strings update, progress intact, persisted.
        await appState.setLocale(AppLocale.de);
        expect(appState.locale, AppLocale.de);
        expect(appState.strings.locale, AppLocale.de);
        expect(appState.strings.navProgress, 'Fortschritt');
        expect(appState.progress, equals(seededProgress));
        expect(notifications, 4);
        expect(await ProgressRepository().loadLocale(), AppLocale.de);

        // Switch DE -> FR live: progress still intact.
        await appState.setLocale(AppLocale.fr);
        expect(appState.locale, AppLocale.fr);
        expect(appState.strings.navProgress, 'Progrès');
        expect(appState.progress, equals(seededProgress));
        expect(notifications, 5);
      },
    );

    test(
      'AppState.recordFlashcardAnswer and awardRoundBonus update XP, streak, missedQueue, and persist',
      () async {
        var now = DateTime(2026, 12, 23, 9, 30);
        final appState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
          clock: () => now,
        );
        await appState.init();

        var notifications = 0;
        appState.addListener(() {
          notifications++;
        });

        // 1. Correct answer on unseen question -> mastered + XP + day 1 streak.
        await appState.recordFlashcardAnswer(
          questionId: 'spd_001',
          isCorrect: true,
          xpEarned: 10,
        );
        expect(appState.progress.xp, 10);
        expect(appState.progress.dailyStreak, 1);
        expect(appState.progress.bestStreak, 1);
        expect(appState.progress.lastStudiedDate, '2026-12-23');
        expect(appState.progress.masteredQuestionIds, const <String>{'spd_001'});
        expect(appState.progress.missedQueue, isEmpty);
        expect(notifications, 1);

        // 2. Wrong answer on mastered question -> moves to missedQueue at 0.
        await appState.recordFlashcardAnswer(
          questionId: 'spd_001',
          isCorrect: false,
          xpEarned: 0,
        );
        expect(appState.progress.xp, 10);
        expect(appState.progress.masteredQuestionIds, isEmpty);
        expect(appState.progress.missedQueue, const <String, int>{'spd_001': 0});
        expect(notifications, 2);

        // 3. Next day correct answer -> streak advances to 2, missed count 1.
        now = DateTime(2026, 12, 24, 18, 0);
        await appState.recordFlashcardAnswer(
          questionId: 'spd_001',
          isCorrect: true,
          xpEarned: 15,
        );
        expect(appState.progress.xp, 25);
        expect(appState.progress.dailyStreak, 2);
        expect(appState.progress.bestStreak, 2);
        expect(appState.progress.lastStudiedDate, '2026-12-24');
        expect(appState.progress.missedQueue, const <String, int>{'spd_001': 1});
        expect(notifications, 3);

        // 4. Award round completion bonus (+50 XP).
        await appState.awardRoundBonus(50);
        expect(appState.progress.xp, 75);
        expect(notifications, 4);

        // Non-positive bonus does not subtract XP.
        await appState.awardRoundBonus(0);
        await appState.awardRoundBonus(-25);
        expect(appState.progress.xp, 75);

        // Verify persisted state matches in-memory state.
        final persisted = await ProgressRepository().loadProgress();
        expect(persisted, equals(appState.progress));
      },
    );

    test(
      'AppState.recordExamCompletion appends ExamSummary (newest first, capped at 50), queues all missed exam questions with count 0, removes them from mastered, and awards 100 XP (or 200 XP when passed)',
      () async {
        expect(AppState.maxExamHistoryEntries, 50);

        final qMasteredWrong = _makeQuestion('q_mastered_wrong', isMajor: true);
        final qMasteredRight = _makeQuestion('q_mastered_right');
        final qMissedTimedOut = _makeQuestion('q_missed_timeout');
        final qUnseenWrong = _makeQuestion('q_unseen_wrong');

        final initialProgress = UserProgress.initial().copyWith(
          xp: 50,
          masteredQuestionIds: const <String>{
            'q_mastered_wrong',
            'q_mastered_right',
          },
          missedQueue: const <String, int>{'q_missed_timeout': 1},
        );
        await ProgressRepository().saveProgress(initialProgress);

        var now = DateTime(2026, 12, 23, 11, 0);
        final appState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
          clock: () => now,
        );
        await appState.init();

        // 1. Failed exam -> +100 XP, missed/timed-out questions queued at 0 & removed from mastered.
        final failedCompletedAt = DateTime.utc(2026, 12, 23, 11, 0);
        final failedResult = ExamResult(
          score: 39,
          passed: false,
          correctCount: 47,
          standardMistakeCount: 2,
          majorInfractionCount: 1,
          timeoutCount: 1,
          answers: <ExamAnswer>[
            _makeAnswer(qMasteredWrong, isCorrect: false),
            _makeAnswer(qMasteredRight, isCorrect: true),
            _makeAnswer(qMissedTimedOut, isCorrect: false, timedOut: true),
            _makeAnswer(qUnseenWrong, isCorrect: false),
          ],
          byTopic: const <TopicId, CategoryStat>{},
          byRegion: const <RegionCode, CategoryStat>{},
          completedAt: failedCompletedAt,
        );

        await appState.recordExamCompletion(failedResult);

        expect(appState.progress.xp, 150); // 50 + 100
        expect(appState.progress.dailyStreak, 1);
        expect(appState.progress.lastStudiedDate, '2026-12-23');
        expect(
          appState.progress.masteredQuestionIds,
          const <String>{'q_mastered_right'},
        );
        expect(appState.progress.missedQueue, const <String, int>{
          'q_mastered_wrong': 0,
          'q_missed_timeout': 0,
          'q_unseen_wrong': 0,
        });
        expect(appState.progress.examHistory, hasLength(1));
        expect(appState.progress.examHistory.first.score, 39);
        expect(appState.progress.examHistory.first.passed, isFalse);

        // 2. Passed exam on next day -> +200 XP (100 completion + 100 pass), prepended to examHistory.
        now = DateTime(2026, 12, 24, 14, 0);
        final passedCompletedAt = DateTime.utc(2026, 12, 24, 14, 0);
        final passedResult = ExamResult(
          score: 48,
          passed: true,
          correctCount: 48,
          standardMistakeCount: 2,
          majorInfractionCount: 0,
          timeoutCount: 0,
          answers: <ExamAnswer>[
            _makeAnswer(qMasteredRight, isCorrect: true),
          ],
          byTopic: const <TopicId, CategoryStat>{},
          byRegion: const <RegionCode, CategoryStat>{},
          completedAt: passedCompletedAt,
        );

        await appState.recordExamCompletion(passedResult);

        expect(appState.progress.xp, 350); // 150 + 200
        expect(appState.progress.dailyStreak, 2);
        expect(appState.progress.examHistory, hasLength(2));
        expect(appState.progress.examHistory[0].score, 48);
        expect(appState.progress.examHistory[0].passed, isTrue);
        expect(appState.progress.examHistory[1].score, 39);
        expect(appState.progress.examHistory[1].passed, isFalse);

        // 3. Record 50 more passed exams (total 52) -> capped at 50 newest entries.
        for (var i = 1; i <= 50; i++) {
          final extraResult = ExamResult(
            score: 41 + (i % 10),
            passed: true,
            correctCount: 45,
            standardMistakeCount: 5,
            majorInfractionCount: 0,
            timeoutCount: 0,
            answers: const <ExamAnswer>[],
            byTopic: const <TopicId, CategoryStat>{},
            byRegion: const <RegionCode, CategoryStat>{},
            completedAt: DateTime.utc(2026, 12, 25).add(Duration(minutes: i)),
          );
          await appState.recordExamCompletion(extraResult);
        }

        expect(appState.progress.examHistory, hasLength(50));
        expect(
          appState.progress.examHistory.first.completedAt,
          DateTime.utc(2026, 12, 25, 0, 50),
        );
        expect(
          appState.progress.examHistory.last.completedAt,
          DateTime.utc(2026, 12, 25, 0, 1),
        );

        final persisted = await ProgressRepository().loadProgress();
        expect(persisted, equals(appState.progress));
      },
    );

    test(
      'AppState.resetProgress clears progress while keeping locale and sound preference',
      () async {
        final appState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
          clock: () => DateTime(2026, 12, 23, 12, 0),
        );
        await appState.init();

        await appState.setLocale(AppLocale.nl);
        await appState.toggleSound(); // true -> false
        await appState.recordFlashcardAnswer(
          questionId: 'spd_001',
          isCorrect: true,
          xpEarned: 20,
        );

        expect(appState.progress.xp, 20);
        expect(appState.locale, AppLocale.nl);
        expect(appState.soundEnabled, isFalse);

        var resetNotified = false;
        appState.addListener(() {
          resetNotified = true;
        });

        await appState.resetProgress();

        expect(resetNotified, isTrue);
        expect(appState.progress, equals(UserProgress.initial()));
        expect(appState.locale, AppLocale.nl);
        expect(appState.soundEnabled, isFalse);

        final verifyRepo = ProgressRepository();
        expect(await verifyRepo.loadProgress(), equals(UserProgress.initial()));
        expect(await verifyRepo.loadLocale(), AppLocale.nl);
        expect(await verifyRepo.loadSoundEnabled(), isFalse);
      },
    );
  });

  group('FeedbackService', () {
    test('FeedbackService never throws when enabled or disabled', () async {
      const feedback = FeedbackService();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final calls = <MethodCall>[];

      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      // Disabled -> returns immediately without invoking platform channel.
      await feedback.playCorrect(enabled: false);
      await feedback.playWrong(enabled: false);
      await feedback.playTick(enabled: false);
      expect(calls, isEmpty);

      // Enabled -> invokes platform haptics safely without throwing.
      await feedback.playCorrect(enabled: true);
      await feedback.playWrong(enabled: true);
      await feedback.playTick(enabled: true);
      expect(calls.length, 3);

      // Platform channel throwing PlatformException -> swallowed safely, never throws.
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        throw PlatformException(
          code: 'UNSUPPORTED',
          message: 'Autoplay / haptics blocked in browser or headless runner',
        );
      });

      await expectLater(feedback.playCorrect(enabled: true), completes);
      await expectLater(feedback.playWrong(enabled: true), completes);
      await expectLater(feedback.playTick(enabled: true), completes);

      // Also verify AppState exposes feedback getter.
      final appState = AppState(
        questionRepository: QuestionRepository(),
        progressRepository: ProgressRepository(),
        feedbackService: feedback,
      );
      expect(appState.feedback, same(feedback));
    });
  });

  group('ThemeMode persistence & AppState', () {
    test(
      'defaults to ThemeMode.system, persists light/dark, recovers from corrupt values, and preserves across clearProgress',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final repo = ProgressRepository();

        expect(await repo.loadThemeMode(), ThemeMode.system);

        await repo.saveThemeMode(ThemeMode.dark);
        expect(await repo.loadThemeMode(), ThemeMode.dark);

        await repo.saveThemeMode(ThemeMode.light);
        expect(await repo.loadThemeMode(), ThemeMode.light);

        await repo.clearProgress();
        expect(await repo.loadThemeMode(), ThemeMode.light);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressRepository.themeModeKey: 'sepia-invalid',
        });
        expect(await ProgressRepository().loadThemeMode(), ThemeMode.system);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressRepository.themeModeKey: 42,
        });
        expect(await ProgressRepository().loadThemeMode(), ThemeMode.system);
      },
    );

    test(
      'AppState loads themeMode, toggles cleanly based on brightness, and preserves themeMode on resetProgress',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final appState = AppState(
          questionRepository: QuestionRepository(),
          progressRepository: ProgressRepository(),
        );
        await appState.init();

        expect(appState.themeMode, ThemeMode.system);

        var notifyCount = 0;
        appState.addListener(() => notifyCount++);

        await appState.setThemeMode(ThemeMode.dark);
        expect(appState.themeMode, ThemeMode.dark);
        expect(notifyCount, 1);

        // Short-circuit duplicate call
        await appState.setThemeMode(ThemeMode.dark);
        expect(notifyCount, 1);

        await appState.toggleDarkTheme(Brightness.dark);
        expect(appState.themeMode, ThemeMode.light);

        await appState.toggleDarkTheme(Brightness.light);
        expect(appState.themeMode, ThemeMode.dark);

        await appState.resetProgress();
        expect(appState.themeMode, ThemeMode.dark);
      },
    );
  });

  group('New UserProgress fields & examVoiceEnabled', () {
    test('round-trips bookmarks, spaced repetition, daily goal, and loads legacy JSON cleanly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final repo = ProgressRepository();

      expect(await repo.loadExamVoiceEnabled(), isFalse);
      await repo.saveExamVoiceEnabled(true);
      expect(await repo.loadExamVoiceEnabled(), isTrue);

      final modern = UserProgress.initial().copyWith(
        xp: 120,
        bookmarkedQuestionIds: const <String>{'spd_001', 'par_015'},
        masteredAt: const <String, String>{'spd_001': '2026-12-20'},
        masteredStreak: const <String, int>{'spd_001': 2},
        dailyCardsCompleted: 9,
        dailyGoalDate: '2026-12-23',
        dailyGoalTarget: 20,
      );
      await repo.saveProgress(modern);
      expect(await repo.loadProgress(), equals(modern));

      // Legacy JSON missing all new keys deserializes safely with defaults.
      final legacy = UserProgress.fromJson(<String, dynamic>{
        'xp': 42,
        'dailyStreak': 1,
        'bestStreak': 2,
        'masteredQuestionIds': <String>['spd_001'],
        'missedQueue': <String, int>{},
        'examHistory': <dynamic>[],
      });
      expect(legacy.xp, 42);
      expect(legacy.bookmarkedQuestionIds, isEmpty);
      expect(legacy.masteredAt, isEmpty);
      expect(legacy.masteredStreak, isEmpty);
      expect(legacy.dailyCardsCompleted, 0);
      expect(legacy.dailyGoalDate, isNull);
      expect(legacy.dailyGoalTarget, 15);
    });
  });
}
