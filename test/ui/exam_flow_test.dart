import 'dart:math';

import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/data/progress_repository.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/domain/exam_generator.dart';
import 'package:code_route_be/domain/exam_scorer.dart';
import 'package:code_route_be/domain/flashcard_engine.dart';
import 'package:code_route_be/state/app_state.dart';
import 'package:code_route_be/state/feedback_service.dart';
import 'package:code_route_be/state/tts_service.dart';
import 'package:code_route_be/ui/screens/app_shell.dart';
import 'package:code_route_be/ui/screens/exam/exam_intro_screen.dart';
import 'package:code_route_be/ui/screens/exam/exam_play_screen.dart';
import 'package:code_route_be/ui/screens/exam/exam_result_screen.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_play_screen.dart';
import 'package:code_route_be/ui/theme/app_theme.dart';
import 'package:code_route_be/ui/widgets/choice_tile.dart';
import 'package:code_route_be/ui/widgets/road_sign_view.dart';
import 'package:code_route_be/ui/widgets/timer_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeQuestionRepository extends QuestionRepository {
  _FakeQuestionRepository(this._questions);

  final List<Question> _questions;

  @override
  Future<List<Question>> loadAll() async => _questions;
}

class _SpyFeedbackService extends FeedbackService {
  int playCorrectCalls = 0;
  int playWrongCalls = 0;
  int playTickCalls = 0;

  @override
  Future<void> playCorrect({required bool enabled}) async {
    playCorrectCalls++;
  }

  @override
  Future<void> playWrong({required bool enabled}) async {
    playWrongCalls++;
  }

  @override
  Future<void> playTick({required bool enabled}) async {
    playTickCalls++;
  }
}

class _SpyTtsService extends TtsService {
  final List<String> spoken = <String>[];
  int stopCalls = 0;

  @override
  Future<void> speak(String text, AppLocale locale) async {
    spoken.add('${locale.code}:$text');
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

Question _makeQuestion({
  required String id,
  TopicId topic = TopicId.speedRegions,
  RegionCode region = RegionCode.all,
  bool isMajorInfraction = false,
  VisualRef? visual,
  String? ruleRef,
}) {
  return Question(
    id: id,
    topic: topic,
    region: region,
    isMajorInfraction: isMajorInfraction,
    visual: visual,
    prompt: LocalizedText(
      fr: 'Question $id en français ?',
      nl: 'Vraag $id in het Nederlands?',
    ),
    choices: <Choice>[
      Choice(
        id: 'a',
        text: LocalizedText(fr: 'Option A $id', nl: 'Optie A $id'),
      ),
      Choice(
        id: 'b',
        text: LocalizedText(fr: 'Option B $id', nl: 'Optie B $id'),
      ),
      Choice(
        id: 'c',
        text: LocalizedText(fr: 'Option C $id', nl: 'Optie C $id'),
      ),
      Choice(
        id: 'd',
        text: LocalizedText(fr: 'Option D $id', nl: 'Optie D $id'),
      ),
    ],
    correctChoiceId: 'a',
    explanation: LocalizedText(
      fr: 'Explication officielle pour $id.',
      nl: 'Officiële uitleg voor $id.',
    ),
    ruleRef: ruleRef,
  );
}

ExamQuestionItem _unshuffledItem(Question question) {
  return ExamQuestionItem(
    question: question,
    shuffledChoices: List<Choice>.unmodifiable(question.choices),
  );
}

/// Builds a 64-question pool (8 per topic) satisfying all official Belgian
/// Category B ExamGenerator constraints (50 unique, all 8 topics, >=2 per region,
/// 16 major infractions available for the 8-10 quota).
List<Question> _buildExamPool() {
  final pool = <Question>[];
  for (final topic in TopicId.values) {
    for (var i = 1; i <= 8; i++) {
      final region = RegionCode.values[(i - 1) % RegionCode.values.length];
      pool.add(
        _makeQuestion(
          id: '${topic.jsonKey}_${i.toString().padLeft(3, '0')}',
          topic: topic,
          region: region,
          isMajorInfraction: i <= 2,
          ruleRef: 'Art. ${topic.index + 10}.$i',
        ),
      );
    }
  }
  return pool;
}

Future<AppState> _createAppState({
  UserProgress? progress,
  AppLocale locale = AppLocale.fr,
  List<Question>? questions,
  FeedbackService? feedbackService,
  TtsService? ttsService,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final progressRepo = ProgressRepository();
  await progressRepo.saveLocale(locale);
  if (progress != null) {
    await progressRepo.saveProgress(progress);
  }
  final appState = AppState(
    questionRepository: _FakeQuestionRepository(questions ?? _buildExamPool()),
    progressRepository: progressRepo,
    feedbackService: feedbackService ?? const FeedbackService(),
    ttsService: ttsService ?? const TtsService(),
    clock: () => DateTime(2026, 12, 23, 14, 0),
  );
  await appState.init();
  return appState;
}

Widget _wrapWithApp(Widget home, {Key? key}) {
  return MaterialApp(
    key: key,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('50-Question Belgian Category B Exam Flow', () {
    testWidgets(
      'ExamPlayScreen hides right/wrong feedback and faute grave badges during exam',
      (tester) async {
        final q1Major = _makeQuestion(
          id: 'q1_major',
          topic: TopicId.safetyInfractions,
          region: RegionCode.wallonia,
          isMajorInfraction: true,
          visual: const VisualRef(type: VisualType.sign, refs: <String>['B5']),
          ruleRef: 'Art. 61.1',
        );
        final q2Std = _makeQuestion(
          id: 'q2_std',
          topic: TopicId.speedRegions,
          region: RegionCode.brussels,
          isMajorInfraction: false,
          ruleRef: 'Art. 11.1',
        );
        final spyFeedback = _SpyFeedbackService();
        final appState = await _createAppState(
          questions: <Question>[q1Major, q2Std],
          feedbackService: spyFeedback,
        );

        await tester.pumpWidget(
          _wrapWithApp(
            ExamPlayScreen(
              questions: <ExamQuestionItem>[
                _unshuffledItem(q1Major),
                _unshuffledItem(q2Std),
              ],
              appState: appState,
              questionDuration: const Duration(seconds: 15),
              selectionLockDuration: const Duration(milliseconds: 250),
            ),
          ),
        );

        // Initial Question 1 state: region badge, road sign, timer bar, 4 idle choices
        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(find.byType(TimerBar), findsOneWidget);
        expect(find.text('15s'), findsOneWidget);
        expect(find.text('Wallonie'), findsOneWidget);
        expect(find.byType(RoadSignView), findsOneWidget);
        expect(find.text('Question q1_major en français ?'), findsOneWidget);
        expect(find.byType(ChoiceTile), findsNWidgets(4));

        // ZERO advance warning that q1Major is a faute grave!
        expect(find.textContaining('Faute grave'), findsNothing);
        expect(find.textContaining('Fautes graves'), findsNothing);
        expect(find.textContaining('Zware overtreding'), findsNothing);
        expect(find.textContaining('-5'), findsNothing);
        expect(find.textContaining('Explication officielle'), findsNothing);
        expect(find.textContaining('Art. 61.1'), findsNothing);

        // Tap a WRONG choice on Q1 (Option B)
        await tester.tap(find.text('Option B q1_major'));
        await tester.pump(const Duration(milliseconds: 100));

        // Mid-lock-in (100ms of 250ms): ONLY neutral ChoiceTileState.selected on B,
        // ChoiceTileState.dimmed on A/C/D — ZERO green/red right/wrong spoilers!
        final q1Tiles = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .toList();
        expect(q1Tiles[0].state, ChoiceTileState.dimmed);
        expect(q1Tiles[1].state, ChoiceTileState.selected);
        expect(q1Tiles[2].state, ChoiceTileState.dimmed);
        expect(q1Tiles[3].state, ChoiceTileState.dimmed);
        expect(find.byIcon(Icons.check_circle), findsNothing);
        expect(find.byIcon(Icons.cancel), findsNothing);
        expect(find.textContaining('Bonne réponse'), findsNothing);
        expect(find.textContaining('Mauvaise réponse'), findsNothing);
        expect(find.textContaining('Explication officielle'), findsNothing);
        expect(find.textContaining('Faute grave'), findsNothing);
        expect(spyFeedback.playCorrectCalls, 0);
        expect(spyFeedback.playWrongCalls, 0);

        // Finish 250ms lock-in -> auto-advances to Question 2
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('Question 2 / 2'), findsOneWidget);
        expect(find.text('Bruxelles'), findsOneWidget);

        // Live FR | NL | DE switch mid-exam updates prompt & counter cleanly
        await tester.tap(find.text('NL'));
        await tester.pump();
        expect(find.text('Vraag 2 / 2'), findsOneWidget);
        expect(find.text('Vraag q2_std in het Nederlands?'), findsOneWidget);

        await tester.tap(find.text('DE'));
        await tester.pump();
        expect(find.text('Frage 2 / 2'), findsOneWidget);
        expect(find.text('Brüssel'), findsOneWidget);

        await tester.tap(find.text('NL'));
        await tester.pump();
        expect(find.text('Vraag 2 / 2'), findsOneWidget);

        // Tap the CORRECT choice on Q2 (Optie A): identical neutral selection state!
        await tester.tap(find.text('Optie A q2_std'));
        await tester.pump(const Duration(milliseconds: 100));
        final q2Tiles = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .toList();
        expect(q2Tiles[0].state, ChoiceTileState.selected);
        expect(q2Tiles[1].state, ChoiceTileState.dimmed);
        expect(find.byIcon(Icons.check_circle), findsNothing);
        expect(spyFeedback.playCorrectCalls, 0);

        // Complete Q2 -> transitions to ExamResultScreen with zero pending timers
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(find.byType(ExamResultScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Rapid double-tap during 250ms lock-in records only the first choice and advances by 1 question',
      (tester) async {
        final q1 = _makeQuestion(id: 'dbl_1');
        final q2 = _makeQuestion(id: 'dbl_2');
        final q3 = _makeQuestion(id: 'dbl_3');
        final appState = await _createAppState(
          questions: <Question>[q1, q2, q3],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            ExamPlayScreen(
              questions: <ExamQuestionItem>[
                _unshuffledItem(q1),
                _unshuffledItem(q2),
                _unshuffledItem(q3),
              ],
              appState: appState,
              selectionLockDuration: const Duration(milliseconds: 250),
            ),
          ),
        );

        expect(find.text('Question 1 / 3'), findsOneWidget);

        // Rapid taps on Option A twice + Option B before pump, plus Option C mid-lock-in
        await tester.tap(find.text('Option A dbl_1'));
        await tester.tap(find.text('Option A dbl_1'));
        await tester.tap(find.text('Option B dbl_1'));
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tap(find.text('Option C dbl_1'), warnIfMissed: false);

        // Still locked on Question 1 with Option A selected
        expect(find.text('Question 1 / 3'), findsOneWidget);
        final lockedTiles = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .toList();
        expect(lockedTiles[0].state, ChoiceTileState.selected);
        expect(lockedTiles[1].state, ChoiceTileState.dimmed);

        // Complete the 250ms lock-in -> MUST advance by exactly 1 question to Question 2 / 3
        await tester.pump(const Duration(milliseconds: 170));
        expect(find.text('Question 2 / 3'), findsOneWidget);
        expect(find.text('Question dbl_2 en français ?'), findsOneWidget);

        // Finish Q2 (wrong: B) and Q3 (correct: A) to verify recorded answers
        await tester.tap(find.text('Option B dbl_2'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Question 3 / 3'), findsOneWidget);

        await tester.tap(find.text('Option A dbl_3'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        expect(find.byType(ExamResultScreen), findsOneWidget);
        expect(find.text('49 / 50'), findsOneWidget);
        expect(appState.progress.examHistory.single.score, 49);
        expect(appState.progress.examHistory.single.standardMistakeCount, 1);
        expect(appState.progress.missedQueue.keys, equals(<String>{'dbl_2'}));
      },
    );

    testWidgets(
      'Timer expiry on a major infraction auto-advances and deducts 5 points in final ExamResultScreen',
      (tester) async {
        final q1Major = _makeQuestion(
          id: 'timeout_major',
          topic: TopicId.priority,
          region: RegionCode.flanders,
          isMajorInfraction: true,
          ruleRef: 'Art. 12.3.1',
        );
        final q2Std = _makeQuestion(
          id: 'answered_ok',
          topic: TopicId.parking,
          region: RegionCode.all,
          isMajorInfraction: false,
        );
        final spyFeedback = _SpyFeedbackService();
        final appState = await _createAppState(
          questions: <Question>[q1Major, q2Std],
          feedbackService: spyFeedback,
        );

        await tester.pumpWidget(
          _wrapWithApp(
            ExamPlayScreen(
              questions: <ExamQuestionItem>[
                _unshuffledItem(q1Major),
                _unshuffledItem(q2Std),
              ],
              appState: appState,
              questionDuration: const Duration(seconds: 5),
              selectionLockDuration: const Duration(milliseconds: 250),
              timeoutNoticeDuration: const Duration(milliseconds: 400),
            ),
          ),
        );

        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(find.text('5s'), findsOneWidget);

        // Elapse 2s -> 3s remaining (hits 3s red threshold + haptic tick #1)
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('3s'), findsOneWidget);
        expect(spyFeedback.playTickCalls, 1);

        // Elapse 1s -> 2s remaining (haptic tick #2)
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('2s'), findsOneWidget);
        expect(spyFeedback.playTickCalls, 2);

        // Elapse 1s -> 1s remaining (haptic tick #3)
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('1s'), findsOneWidget);
        expect(spyFeedback.playTickCalls, 3);

        // Elapse final 1s -> timer hits 0s, shows "Temps écoulé" notice for 400ms
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Temps écoulé'), findsOneWidget);

        // Late tap during the 400ms timeout notice MUST be ignored (no rescue or double-submit)
        await tester.tap(
          find.text('Option A timeout_major'),
          warnIfMissed: false,
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Question 1 / 2'), findsOneWidget);

        // Finish remaining 200ms of timeoutNoticeDuration -> auto-advances to Question 2 / 2
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Question 2 / 2'), findsOneWidget);
        expect(find.text('Temps écoulé'), findsNothing);

        // Answer Question 2 correctly
        await tester.tap(find.text('Option A answered_ok'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        // Final ExamResultScreen: 50 - 5 = 45 / 50 (PASS), 1 major infraction (-5), 1 timeout
        expect(find.byType(ExamResultScreen), findsOneWidget);
        expect(find.text('RÉUSSI'), findsOneWidget);
        expect(find.text('45 / 50'), findsOneWidget);
        expect(find.text('+200 XP'), findsOneWidget);

        // Timed-out major infraction recorded in missedQueue & history
        expect(appState.progress.xp, 200);
        expect(appState.progress.examHistory.single.score, 45);
        expect(appState.progress.examHistory.single.majorInfractionCount, 1);
        expect(appState.progress.examHistory.single.standardMistakeCount, 0);
        expect(
          appState.progress.missedQueue.containsKey('timeout_major'),
          isTrue,
        );

        // Scroll to review card and verify Faute grave -5 & timeout indicator
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Aucune réponse (temps écoulé)'),
          180,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Faute grave -5'), findsOneWidget);
        expect(find.text('Aucune réponse (temps écoulé)'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping close triggers exit confirmation dialog, pauses timer while open, and Cancel keeps exam active',
      (tester) async {
        final q1 = _makeQuestion(id: 'exit_1');
        final q2 = _makeQuestion(id: 'exit_2');
        final appState = await _createAppState(questions: <Question>[q1, q2]);

        await tester.pumpWidget(
          _wrapWithApp(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExamPlayScreen(
                            questions: <ExamQuestionItem>[
                              _unshuffledItem(q1),
                              _unshuffledItem(q2),
                            ],
                            appState: appState,
                            questionDuration: const Duration(seconds: 10),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open Test Exam'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Test Exam'));
        await tester.pumpAndSettle();

        expect(find.byType(ExamPlayScreen), findsOneWidget);
        expect(find.text('Question 1 / 2'), findsOneWidget);

        // Let 4 seconds elapse -> 6s remaining
        await tester.pump(const Duration(seconds: 4));
        expect(find.text('6s'), findsOneWidget);

        // Tap [✕] close button -> opens confirmation dialog & pauses countdown
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Quitter l’examen en cours ?'), findsOneWidget);
        expect(find.text('Continuer'), findsOneWidget);
        expect(find.text('Quitter l’examen'), findsOneWidget);

        // Wait 25 seconds while dialog is open -> timer MUST stay paused at 6s!
        await tester.pump(const Duration(seconds: 25));
        expect(find.text('Quitter l’examen en cours ?'), findsOneWidget);
        expect(find.text('Temps écoulé'), findsNothing);

        // Tap Cancel ('Continuer') -> dialog closes, exam stays on Q1 with 6s left
        await tester.tap(find.text('Continuer'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Quitter l’examen en cours ?'), findsNothing);
        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(find.text('6s'), findsOneWidget);

        // Timer resumes counting down from where it was paused (2s -> 4s remaining)
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('4s'), findsOneWidget);

        // System back navigation (PopScope) ALSO triggers the exit guard & pauses timer
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Quitter l’examen en cours ?'), findsOneWidget);
        await tester.pump(const Duration(seconds: 12));
        expect(find.text('Temps écoulé'), findsNothing);
        await tester.tap(find.text('Continuer'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Question 1 / 2'), findsOneWidget);

        // Tap [✕] again and confirm exit -> pops ExamPlayScreen without saving history
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();

        expect(find.byType(ExamPlayScreen), findsNothing);
        expect(find.text('Open Test Exam'), findsOneWidget);
        expect(appState.progress.examHistory, isEmpty);
      },
    );

    testWidgets(
      'ExamResultScreen renders PASS vs FAIL hero, filters Mistakes vs Major Infractions vs All, and launches FlashcardPlayScreen for mistakes',
      (tester) async {
        final qStdOk = _makeQuestion(
          id: 'std_ok',
          topic: TopicId.roadSigns,
          region: RegionCode.all,
          isMajorInfraction: false,
          ruleRef: 'Art. 68',
        );
        final qMajOk = _makeQuestion(
          id: 'maj_ok',
          topic: TopicId.signalsAgents,
          region: RegionCode.brussels,
          isMajorInfraction: true,
          ruleRef: 'Art. 4.2',
        );
        final qStdMiss = _makeQuestion(
          id: 'std_miss',
          topic: TopicId.parking,
          region: RegionCode.wallonia,
          isMajorInfraction: false,
          ruleRef: 'Art. 24.1',
        );
        final qMajMiss1 = _makeQuestion(
          id: 'maj_miss_1',
          topic: TopicId.safetyInfractions,
          region: RegionCode.flanders,
          isMajorInfraction: true,
          visual: const VisualRef(type: VisualType.sign, refs: <String>['C3']),
          ruleRef: 'Art. 34.2',
        );
        final qMajMiss2 = _makeQuestion(
          id: 'maj_miss_2',
          topic: TopicId.maneuversMotorway,
          region: RegionCode.all,
          isMajorInfraction: true,
          ruleRef: 'Art. 21.4',
        );

        final failResult = ExamScorer.score(<ExamAnswer>[
          ExamAnswer(
            question: qStdOk,
            presentedChoices: qStdOk.choices,
            selectedChoiceId: 'a',
          ),
          ExamAnswer(
            question: qMajOk,
            presentedChoices: qMajOk.choices,
            selectedChoiceId: 'a',
          ),
          ExamAnswer(
            question: qStdMiss,
            presentedChoices: qStdMiss.choices,
            selectedChoiceId: 'b',
          ),
          ExamAnswer(
            question: qMajMiss1,
            presentedChoices: qMajMiss1.choices,
            selectedChoiceId: 'c',
          ),
          ExamAnswer(
            question: qMajMiss2,
            presentedChoices: qMajMiss2.choices,
            selectedChoiceId: null,
            timedOut: true,
          ),
        ], completedAt: DateTime(2026, 12, 23, 15, 0));

        // 50 - 1 - 5 - 5 = 39 / 50 -> FAIL
        expect(failResult.score, 39);
        expect(failResult.passed, isFalse);

        final appState = await _createAppState(
          questions: <Question>[qStdOk, qMajOk, qStdMiss, qMajMiss1, qMajMiss2],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            ExamResultScreen(
              result: failResult,
              appState: appState,
              random: Random(7),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. FAIL Hero Banner & +100 XP completion reward
        expect(find.text('ÉCHOUÉ'), findsOneWidget);
        expect(find.text('39 / 50'), findsOneWidget);
        expect(find.text('+100 XP'), findsOneWidget);
        expect(find.text('Résultats par thème'), findsOneWidget);
        expect(find.text('Résultats par région'), findsOneWidget);

        final scrollable = find.byType(Scrollable).first;
        Future<void> scrollTo(Finder target) async {
          await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
          await tester.pumpAndSettle();
        }

        // 2. Default filter is Mistakes ('Erreurs') when mistakes exist
        await scrollTo(find.text('Correction détaillée'));
        expect(find.text('Erreurs'), findsOneWidget);
        expect(find.text('Fautes graves'), findsOneWidget);
        expect(find.text('Toutes'), findsOneWidget);

        // Lazy SliverList.separated renders visible items and builds offscreen items on scroll
        await scrollTo(find.text('Question std_miss en français ?'));
        expect(find.text('Question std_miss en français ?'), findsOneWidget);
        await scrollTo(find.text('Question maj_miss_1 en français ?'));
        expect(find.text('Question maj_miss_1 en français ?'), findsOneWidget);
        expect(
          find.text('Explication officielle pour maj_miss_1.'),
          findsOneWidget,
        );
        expect(find.text('Réf. : Art. 34.2'), findsOneWidget);
        await scrollTo(find.text('Question maj_miss_2 en français ?'));
        expect(find.text('Question maj_miss_2 en français ?'), findsOneWidget);
        expect(find.text('Question std_ok en français ?'), findsNothing);
        expect(find.text('Question maj_ok en français ?'), findsNothing);
        expect(find.text('Faute grave -5'), findsWidgets);
        expect(find.text('Faute grave'), findsNothing);

        // 3. Switch filter to Major Infractions ('Fautes graves')
        await tester.scrollUntilVisible(
          find.text('Fautes graves'),
          -200,
          scrollable: scrollable,
        );
        await tester.ensureVisible(find.text('Fautes graves'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fautes graves'));
        await tester.pumpAndSettle();

        await scrollTo(find.text('Question maj_ok en français ?'));
        expect(find.text('Question maj_ok en français ?'), findsOneWidget);
        // Answered-correct major infraction shows non-penalty 'Faute grave' chip alongside 'Correct'.
        expect(find.text('Faute grave'), findsOneWidget);
        expect(find.text('Correct'), findsOneWidget);
        await scrollTo(find.text('Question maj_miss_1 en français ?'));
        expect(find.text('Question maj_miss_1 en français ?'), findsOneWidget);
        await scrollTo(find.text('Question maj_miss_2 en français ?'));
        expect(find.text('Question maj_miss_2 en français ?'), findsOneWidget);
        expect(find.text('Question std_miss en français ?'), findsNothing);
        expect(find.text('Question std_ok en français ?'), findsNothing);
        expect(find.text('Faute grave -5'), findsWidgets);

        // 4. Switch filter to All ('Toutes')
        await tester.scrollUntilVisible(
          find.text('Toutes'),
          -200,
          scrollable: scrollable,
        );
        await tester.ensureVisible(find.text('Toutes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Toutes'));
        await tester.pumpAndSettle();

        await scrollTo(find.text('Question std_ok en français ?'));
        expect(find.text('Question std_ok en français ?'), findsOneWidget);
        await scrollTo(find.text('Question maj_miss_2 en français ?'));
        expect(find.text('Question maj_miss_2 en français ?'), findsOneWidget);

        // 5. Launch FlashcardPlayScreen for the 3 missed questions
        final practiceBtn = find.text('Réviser mes erreurs en Flashcards');
        await tester.scrollUntilVisible(
          practiceBtn,
          -250,
          scrollable: scrollable,
        );
        await tester.ensureVisible(practiceBtn);
        await tester.pumpAndSettle();
        await tester.tap(practiceBtn);
        await tester.pumpAndSettle();

        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 3'), findsOneWidget);

        // Close Flashcards back to ExamResultScreen
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(ExamResultScreen), findsOneWidget);

        // Verify live NL toggle at 360x640 mobile on ExamResultScreen has zero overflow
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('GEZAKT'),
          -300,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('GEZAKT'), findsOneWidget);
        expect(find.text('Zware overtredingen (-5)'), findsOneWidget);
        expect(find.textContaining('Focus voor herhaling:'), findsOneWidget);

        await tester.tap(find.text('FR'));
        await tester.pumpAndSettle();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await tester.pumpAndSettle();

        // 6. Verify PASS 50/50 hero banner defaults to 'Toutes', hides mistake drill button,
        // and 'Nouvel examen' replaces route with ExamPlayScreen
        final perfectResult = ExamScorer.score(<ExamAnswer>[
          ExamAnswer(
            question: qStdOk,
            presentedChoices: qStdOk.choices,
            selectedChoiceId: 'a',
          ),
        ]);
        await tester.pumpWidget(
          _wrapWithApp(
            key: UniqueKey(),
            ExamResultScreen(result: perfectResult, appState: appState),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('RÉUSSI'), findsOneWidget);
        expect(find.text('50 / 50'), findsOneWidget);
        expect(find.text('+200 XP'), findsOneWidget);
        expect(find.text('Réviser mes erreurs en Flashcards'), findsNothing);
        await tester.scrollUntilVisible(
          find.text('Question std_ok en français ?'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Question std_ok en français ?'), findsOneWidget);

        // Tap 'Nouvel examen' -> pushReplacement into ExamPlayScreen, then exit cleanly
        final newExamBtn = find.text('Nouvel examen');
        await tester.ensureVisible(newExamBtn);
        await tester.pumpAndSettle();
        await tester.tap(newExamBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ExamPlayScreen), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ExamIntroScreen renders official rules cleanly at 360x640 and starts a 50-question exam from Exam tab and Home tab',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final appState = await _createAppState(
          progress: UserProgress.initial().copyWith(
            examHistory: <ExamSummary>[
              ExamSummary(
                completedAt: DateTime(2026, 12, 22, 18, 0),
                score: 43,
                passed: true,
                majorInfractionCount: 1,
                standardMistakeCount: 2,
              ),
            ],
          ),
        );

        await tester.pumpWidget(_wrapWithApp(AppShell(appState: appState)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Navigate to Exam tab -> ExamIntroScreen at 360x640
        await tester.tap(find.text('Examen'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ExamIntroScreen), findsOneWidget);
        expect(find.text('Examen Théorique Blanc — Permis B'), findsOneWidget);
        expect(find.text('Dernier : 43/50 (Réussi)'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('50 questions uniques'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('50 questions uniques'), findsOneWidget);
        expect(find.textContaining('15 secondes maximum'), findsOneWidget);
        expect(find.textContaining('faute grave = -5 pts'), findsOneWidget);
        expect(find.textContaining('41/50'), findsWidgets);

        // Live NL check at 360x640 -> zero overflow
        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Theoretisch Proefexamen — Rijbewijs B'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Theoretisch Proefexamen — Rijbewijs B'),
          findsOneWidget,
        );

        await tester.tap(find.text('FR'));
        await tester.pumpAndSettle();

        // Start 50-question exam from ExamIntroScreen
        final startBtn = find.text('Lancer l’examen');
        await tester.scrollUntilVisible(
          startBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(ExamPlayScreen), findsOneWidget);
        expect(find.text('Question 1 / 50'), findsOneWidget);

        // Exit cleanly via [✕] -> Quitter l’examen so no timer remains active
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
        expect(find.byType(ExamPlayScreen), findsNothing);

        // Also verify 1280x800 desktop web Home tab 'Lancer l’examen' launches 50-question exam centered <= 560dp
        tester.view.physicalSize = const Size(1280, 800);
        await tester.tap(find.text('Accueil'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final homeStartBtn = find.text('Lancer l’examen');
        await tester.ensureVisible(homeStartBtn);
        await tester.pumpAndSettle();
        await tester.tap(homeStartBtn);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(ExamPlayScreen), findsOneWidget);
        expect(find.text('Question 1 / 50'), findsOneWidget);

        final tileRect = tester.getRect(find.byType(ChoiceTile).first);
        expect(tileRect.width, lessThanOrEqualTo(AppTheme.maxStudyWidth));
        expect(tileRect.center.dx, closeTo(640.0, 2.0));

        // Exit exam cleanly before test ends
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ExamResultScreen mistake drill shuffles questions and choices via FlashcardEngine.buildFlashcardDeck on launch and replay',
      (tester) async {
        final qOk = _makeQuestion(id: 'drill_ok');
        final qMiss1 = _makeQuestion(id: 'drill_miss_1');
        final qMiss2 = _makeQuestion(
          id: 'drill_miss_2',
          isMajorInfraction: true,
        );

        final result = ExamScorer.score(<ExamAnswer>[
          ExamAnswer(
            question: qOk,
            presentedChoices: qOk.choices,
            selectedChoiceId: 'a',
          ),
          ExamAnswer(
            question: qMiss1,
            presentedChoices: qMiss1.choices,
            selectedChoiceId: 'b',
          ),
          ExamAnswer(
            question: qMiss2,
            presentedChoices: qMiss2.choices,
            selectedChoiceId: 'c',
          ),
        ]);

        final appState = await _createAppState(
          questions: <Question>[qOk, qMiss1, qMiss2],
        );

        const seed = 7;
        final expectedRng = Random(seed);
        final missedPool = <Question>[qMiss1, qMiss2];
        final expectedFirstDeck = FlashcardEngine.buildFlashcardDeck(
          pool: missedPool,
          progress: appState.progress,
          random: expectedRng,
        );

        await tester.pumpWidget(
          _wrapWithApp(
            ExamResultScreen(
              result: result,
              appState: appState,
              random: Random(seed),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final practiceBtn = find.text('Réviser mes erreurs en Flashcards');
        await tester.ensureVisible(practiceBtn);
        await tester.pumpAndSettle();
        await tester.tap(practiceBtn);
        await tester.pumpAndSettle();

        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        final firstPlay = tester.widget<FlashcardPlayScreen>(
          find.byType(FlashcardPlayScreen),
        );

        expect(
          firstPlay.deck.map((item) => item.question.id).toList(),
          equals(expectedFirstDeck.map((item) => item.question.id).toList()),
        );
        final firstChoiceSignatures = <String>[];
        for (var i = 0; i < firstPlay.deck.length; i++) {
          final actualIds = firstPlay.deck[i].shuffledChoices
              .map((c) => c.id)
              .toList();
          final expectedIds = expectedFirstDeck[i].shuffledChoices
              .map((c) => c.id)
              .toList();
          expect(actualIds, equals(expectedIds));
          firstChoiceSignatures.add(
            '${firstPlay.deck[i].question.id}:${actualIds.join()}',
          );
        }
        // Choices must not statically reuse the unshuffled ['a','b','c','d'] exam order.
        expect(
          firstPlay.deck.any(
            (item) => item.shuffledChoices.map((c) => c.id).join() != 'abcd',
          ),
          isTrue,
        );

        // Complete the 2-card drill round to reach FlashcardSummaryScreen.
        await tester.tap(find.byType(ChoiceTile).first);
        await tester.pumpAndSettle();
        final nextBtn = find.text('Suivant');
        await tester.ensureVisible(nextBtn);
        await tester.pumpAndSettle();
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(ChoiceTile).first);
        await tester.pumpAndSettle();
        final summaryBtn = find.text('Voir le bilan');
        await tester.ensureVisible(summaryBtn);
        await tester.pumpAndSettle();
        await tester.tap(summaryBtn);
        await tester.pumpAndSettle();

        // Compute expected replay deck with updated progress and advancing RNG stream.
        final expectedReplayDeck = FlashcardEngine.buildFlashcardDeck(
          pool: missedPool,
          progress: appState.progress,
          random: expectedRng,
        );

        final replayBtn = find.text('Rejouer');
        await tester.ensureVisible(replayBtn);
        await tester.pumpAndSettle();
        await tester.tap(replayBtn);
        await tester.pumpAndSettle();

        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        final replayPlay = tester.widget<FlashcardPlayScreen>(
          find.byType(FlashcardPlayScreen),
        );
        expect(
          replayPlay.deck.map((item) => item.question.id).toList(),
          equals(expectedReplayDeck.map((item) => item.question.id).toList()),
        );
        final replayChoiceSignatures = <String>[];
        for (var i = 0; i < replayPlay.deck.length; i++) {
          final actualIds = replayPlay.deck[i].shuffledChoices
              .map((c) => c.id)
              .toList();
          final expectedIds = expectedReplayDeck[i].shuffledChoices
              .map((c) => c.id)
              .toList();
          expect(actualIds, equals(expectedIds));
          replayChoiceSignatures.add(
            '${replayPlay.deck[i].question.id}:${actualIds.join()}',
          );
        }
        expect(replayChoiceSignatures, isNot(equals(firstChoiceSignatures)));
      },
    );

    testWidgets(
      'ExamPlayScreen supports keyboard shortcut selection (Digit2) and renders cleanly in Dark Mode on desktop',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

        final q1 = _makeQuestion(id: 'ex_k1', topic: TopicId.priority);
        final q2 = _makeQuestion(id: 'ex_k2', topic: TopicId.roadSigns);
        final appState = await _createAppState(questions: <Question>[q1, q2]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: ExamPlayScreen(
              questions: <ExamQuestionItem>[
                ExamQuestionItem(question: q1, shuffledChoices: q1.choices),
                ExamQuestionItem(question: q2, shuffledChoices: q2.choices),
              ],
              appState: appState,
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Question 1 / 2'), findsOneWidget);
        expect(find.textContaining('Raccourcis :'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(find.text('Question 2 / 2'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Clean exit so no countdown timer remains pending.
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ExamPlayScreen on iOS uses CupertinoAlertDialog and pauses timer while open',
      (tester) async {
        final q1 = _makeQuestion(id: 'ios_ex_1');
        final appState = await _createAppState(questions: <Question>[q1]);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light().copyWith(platform: TargetPlatform.iOS),
            home: ExamPlayScreen(
              questions: <ExamQuestionItem>[_unshuffledItem(q1)],
              appState: appState,
              questionDuration: const Duration(seconds: 10),
            ),
          ),
        );

        await tester.pump(const Duration(seconds: 3));
        expect(find.text('7s'), findsOneWidget);

        await tester.tap(find.byIcon(CupertinoIcons.xmark));
        await tester.pumpAndSettle();
        expect(find.byType(CupertinoAlertDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);

        // Wait 15s while dialog is open -> timer MUST stay paused!
        await tester.pump(const Duration(seconds: 15));
        expect(find.text('Temps écoulé'), findsNothing);

        await tester.tap(find.text('Continuer'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('7s'), findsOneWidget);

        await tester.tap(find.byIcon(CupertinoIcons.xmark));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ExamPlayScreen speaks prompt automatically when examVoiceEnabled and stops on answer/exit',
      (tester) async {
        final q1 = _makeQuestion(id: 'tts_1');
        final q2 = _makeQuestion(id: 'tts_2');
        final spyTts = _SpyTtsService();
        final appState = await _createAppState(
          questions: <Question>[q1, q2],
          ttsService: spyTts,
        );
        await appState.toggleExamVoice();
        expect(appState.examVoiceEnabled, isTrue);

        await tester.pumpWidget(
          _wrapWithApp(
            ExamPlayScreen(
              questions: <ExamQuestionItem>[
                _unshuffledItem(q1),
                _unshuffledItem(q2),
              ],
              appState: appState,
              selectionLockDuration: const Duration(milliseconds: 200),
            ),
          ),
        );
        await tester.pump();
        expect(spyTts.spoken, contains('fr:Question tts_1 en français ?'));

        await tester.tap(find.text('Option A tts_1'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(spyTts.stopCalls, greaterThanOrEqualTo(1));
        expect(spyTts.spoken, contains('fr:Question tts_2 en français ?'));

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter l’examen'));
        await tester.pumpAndSettle();
      },
    );
  });
}
