import 'dart:math';

import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/data/progress_repository.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/domain/exam_generator.dart';
import 'package:code_route_be/domain/flashcard_engine.dart';
import 'package:code_route_be/state/app_state.dart';
import 'package:code_route_be/state/feedback_service.dart';
import 'package:code_route_be/ui/screens/app_shell.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_hub_screen.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_play_screen.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_summary_screen.dart';
import 'package:code_route_be/ui/theme/app_theme.dart';
import 'package:code_route_be/ui/widgets/choice_tile.dart';
import 'package:code_route_be/ui/widgets/road_sign_view.dart';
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

  @override
  Future<void> playCorrect({required bool enabled}) async {
    playCorrectCalls++;
  }

  @override
  Future<void> playWrong({required bool enabled}) async {
    playWrongCalls++;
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
        text: LocalizedText(fr: 'Bonne $id', nl: 'Juist $id'),
      ),
      Choice(
        id: 'b',
        text: LocalizedText(fr: 'Fausse B $id', nl: 'Fout B $id'),
      ),
      Choice(
        id: 'c',
        text: LocalizedText(fr: 'Fausse C $id', nl: 'Fout C $id'),
      ),
      Choice(
        id: 'd',
        text: LocalizedText(fr: 'Fausse D $id', nl: 'Fout D $id'),
      ),
    ],
    correctChoiceId: 'a',
    explanation: LocalizedText(
      fr: 'Explication détaillée pour $id.',
      nl: 'Gedetailleerde uitleg voor $id.',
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

List<Question> _buildRichPool() {
  final pool = <Question>[];
  // 12 questions in speedRegions to test Sprint (10) vs Full Deck (12)
  for (var i = 1; i <= 12; i++) {
    final region = RegionCode.values[(i - 1) % RegionCode.values.length];
    pool.add(
      _makeQuestion(
        id: 'speed_regions_${i.toString().padLeft(3, '0')}',
        topic: TopicId.speedRegions,
        region: region,
        isMajorInfraction: i % 4 == 0,
        ruleRef: 'Art. 11.$i',
      ),
    );
  }
  // 2 questions in each of the remaining 7 topics
  for (final topic in TopicId.values.where((t) => t != TopicId.speedRegions)) {
    for (var i = 1; i <= 2; i++) {
      final region = RegionCode.values[(i - 1) % RegionCode.values.length];
      pool.add(
        _makeQuestion(
          id: '${topic.jsonKey}_00$i',
          topic: topic,
          region: region,
          isMajorInfraction: i == 2,
          ruleRef: 'Art. 20.$i',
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
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final progressRepo = ProgressRepository();
  await progressRepo.saveLocale(locale);
  if (progress != null) {
    await progressRepo.saveProgress(progress);
  }
  final appState = AppState(
    questionRepository: _FakeQuestionRepository(questions ?? _buildRichPool()),
    progressRepository: progressRepo,
    feedbackService: feedbackService ?? const FeedbackService(),
    clock: () => DateTime(2026, 12, 23, 10, 30),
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

  group('Flashcards Mini-Game Flow', () {
    testWidgets(
      'Answering correctly increments combo, awards scaled XP, shows explanation and ruleRef',
      (tester) async {
        final q1 = _makeQuestion(
          id: 'fl_70',
          topic: TopicId.speedRegions,
          region: RegionCode.flanders,
          visual: const VisualRef(
            type: VisualType.sign,
            refs: <String>['C43_70'],
          ),
          ruleRef: 'Art. 11.2 (Vlaanderen)',
        );
        final q2 = _makeQuestion(
          id: 'bx_30',
          topic: TopicId.speedRegions,
          region: RegionCode.brussels,
          ruleRef: 'Art. 11.1 (Bruxelles)',
        );
        final q3 = _makeQuestion(
          id: 'wa_90',
          topic: TopicId.speedRegions,
          region: RegionCode.wallonia,
          ruleRef: 'Art. 11.2 (Wallonie)',
        );
        final q4 = _makeQuestion(
          id: 'be_120',
          topic: TopicId.maneuversMotorway,
          region: RegionCode.all,
          ruleRef: 'Art. 11.2.1°',
        );

        final deck = <ExamQuestionItem>[
          _unshuffledItem(q1),
          _unshuffledItem(q2),
          _unshuffledItem(q3),
          _unshuffledItem(q4),
        ];
        final appState = await _createAppState(
          questions: <Question>[q1, q2, q3, q4],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            FlashcardPlayScreen(
              deck: deck,
              deckTitle: 'Vitesses & Régions',
              appState: appState,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initial HUD and card state
        expect(find.text('1 / 4'), findsOneWidget);
        expect(find.text('x1'), findsOneWidget);
        expect(find.text('+0 XP'), findsOneWidget);
        expect(find.text('Flandre'), findsOneWidget);
        expect(find.byType(RoadSignView), findsOneWidget);
        expect(find.text('Question fl_70 en français ?'), findsOneWidget);
        expect(find.byType(ChoiceTile), findsNWidgets(4));
        expect(find.textContaining('Art. 11.2 (Vlaanderen)'), findsNothing);

        // Live mid-study FR | NL | DE toggle preserves card progress
        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();
        expect(find.text('Vraag fl_70 in het Nederlands?'), findsOneWidget);
        expect(find.text('Vlaanderen'), findsOneWidget);

        await tester.tap(find.text('DE'));
        await tester.pumpAndSettle();
        expect(find.text('Flandern'), findsOneWidget);

        await tester.tap(find.text('FR'));
        await tester.pumpAndSettle();
        expect(find.text('Question fl_70 en français ?'), findsOneWidget);

        // Card 1: correct -> streak 1 (x1 = +10 XP)
        await tester.tap(find.text('Bonne fl_70'));
        await tester.pumpAndSettle();

        expect(find.text('Bonne réponse !'), findsOneWidget);
        expect(find.text('+10 XP'), findsWidgets);
        expect(find.text('Explication détaillée pour fl_70.'), findsOneWidget);
        expect(find.text('Réf. : Art. 11.2 (Vlaanderen)'), findsOneWidget);
        expect(appState.progress.xp, 10);
        expect(appState.progress.masteredQuestionIds, contains('fl_70'));

        final tilesAfterCard1 = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .toList();
        expect(tilesAfterCard1[0].state, ChoiceTileState.correct);
        expect(tilesAfterCard1[1].state, ChoiceTileState.dimmed);
        expect(tilesAfterCard1[2].state, ChoiceTileState.dimmed);
        expect(tilesAfterCard1[3].state, ChoiceTileState.dimmed);

        // Advance to Card 2 -> streak 2 (x1 = +10 XP, total +20 XP)
        await tester.tap(find.text('Suivant'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 4'), findsOneWidget);
        expect(find.text('Bruxelles'), findsOneWidget);

        await tester.tap(find.text('Bonne bx_30'));
        await tester.pumpAndSettle();
        expect(find.text('+20 XP'), findsOneWidget);
        expect(appState.progress.xp, 20);

        // Advance to Card 3 -> streak 3 (combo x1.5 = +15 XP, total +35 XP)
        await tester.tap(find.text('Suivant'));
        await tester.pumpAndSettle();
        expect(find.text('3 / 4'), findsOneWidget);
        expect(find.text('Wallonie'), findsOneWidget);

        await tester.tap(find.text('Bonne wa_90'));
        await tester.pumpAndSettle();
        expect(find.text('x1.5'), findsOneWidget);
        expect(find.text('+15 XP'), findsOneWidget);
        expect(find.text('+35 XP'), findsOneWidget);
        expect(appState.progress.xp, 35);
      },
    );

    testWidgets(
      'Answering incorrectly highlights wrong & correct choices, resets combo, shows explanation, and adds question to missedQueue',
      (tester) async {
        final q1 = _makeQuestion(id: 'q1');
        final q2 = _makeQuestion(id: 'q2');
        final q3 = _makeQuestion(id: 'q3');
        final q4 = _makeQuestion(
          id: 'q4_major',
          topic: TopicId.safetyInfractions,
          isMajorInfraction: true,
          ruleRef: 'Art. 34.2',
        );
        final deck = <ExamQuestionItem>[
          _unshuffledItem(q1),
          _unshuffledItem(q2),
          _unshuffledItem(q3),
          _unshuffledItem(q4),
        ];
        final appState = await _createAppState(
          questions: <Question>[q1, q2, q3, q4],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            FlashcardPlayScreen(
              deck: deck,
              deckTitle: 'Test Deck',
              appState: appState,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Build combo to 3 (x1.5, +35 XP)
        for (final id in <String>['q1', 'q2', 'q3']) {
          await tester.tap(find.text('Bonne $id'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Suivant'));
          await tester.pumpAndSettle();
        }

        expect(find.text('4 / 4'), findsOneWidget);
        expect(find.text('x1.5'), findsOneWidget);
        expect(find.text('+35 XP'), findsOneWidget);

        // Answer Card 4 INCORRECTLY (tap choice C)
        await tester.tap(find.text('Fausse C q4_major'));
        await tester.pumpAndSettle();

        final tiles = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .toList();
        expect(tiles[0].state, ChoiceTileState.correct);
        expect(tiles[1].state, ChoiceTileState.dimmed);
        expect(tiles[2].state, ChoiceTileState.wrong);
        expect(tiles[3].state, ChoiceTileState.dimmed);
        for (final tile in tiles) {
          expect(tile.onTap, isNull);
        }

        // Combo resets to x1, XP unchanged at 35, question added to missedQueue
        expect(find.text('x1'), findsOneWidget);
        expect(find.text('+35 XP'), findsOneWidget);
        expect(find.text('Mauvaise réponse'), findsOneWidget);
        expect(find.text('Ajoutée aux erreurs à revoir'), findsOneWidget);
        expect(find.text('Faute grave (-5 à l’examen)'), findsOneWidget);
        expect(
          find.text('Explication détaillée pour q4_major.'),
          findsOneWidget,
        );
        expect(find.text('Réf. : Art. 34.2'), findsOneWidget);
        expect(find.text('Voir le bilan'), findsOneWidget);

        expect(appState.progress.xp, 35);
        expect(appState.progress.missedQueue.containsKey('q4_major'), isTrue);
        expect(appState.progress.missedQueue['q4_major'], 0);
        expect(
          appState.progress.masteredQuestionIds.contains('q4_major'),
          isFalse,
        );
      },
    );

    testWidgets(
      'Rapid double-tap on choices registers only the first tap and does not double-award XP or skip cards',
      (tester) async {
        final q1 = _makeQuestion(id: 'lock_1');
        final q2 = _makeQuestion(id: 'lock_2');
        final q3 = _makeQuestion(id: 'lock_3');
        final spyFeedback = _SpyFeedbackService();
        final appState = await _createAppState(
          questions: <Question>[q1, q2, q3],
          feedbackService: spyFeedback,
        );

        await tester.pumpWidget(
          _wrapWithApp(
            FlashcardPlayScreen(
              deck: <ExamQuestionItem>[
                _unshuffledItem(q1),
                _unshuffledItem(q2),
                _unshuffledItem(q3),
              ],
              deckTitle: 'Single-Tap Lock',
              appState: appState,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rapid double-tap on correct choice + simultaneous tap on wrong choice
        // BEFORE pumping a frame, followed by another tap after pump!
        final correctFinder = find.text('Bonne lock_1');
        final wrongFinder = find.text('Fausse B lock_1');

        await tester.tap(correctFinder);
        await tester.tap(correctFinder);
        await tester.tap(wrongFinder);
        await tester.pump();
        await tester.tap(correctFinder, warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(find.text('1 / 3'), findsOneWidget);
        expect(appState.progress.xp, 10);
        expect(find.text('+10 XP'), findsWidgets);
        expect(appState.progress.missedQueue, isEmpty);
        expect(spyFeedback.playCorrectCalls, 1);
        expect(spyFeedback.playWrongCalls, 0);
      },
    );

    testWidgets(
      'Completing a round opens FlashcardSummaryScreen with accuracy, round bonus, and rank-up banner when rank threshold is crossed',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Verify full Play -> Summary flow at 360x640 mobile with zero overflow
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final q1 = _makeQuestion(id: 'sum_1');
        final q2 = _makeQuestion(id: 'sum_2');
        // Start at 200 XP (Rank 1: Piéton Curieux).
        // 2 correct cards (+20 XP) + Perfect Round Bonus (+50 XP) = 270 XP -> Rank 2 (Apprenti Conducteur, minXp 250)!
        final appState = await _createAppState(
          questions: <Question>[q1, q2],
          progress: UserProgress.initial().copyWith(xp: 200),
        );

        var replayCalls = 0;

        await tester.pumpWidget(
          _wrapWithApp(
            FlashcardPlayScreen(
              deck: <ExamQuestionItem>[
                _unshuffledItem(q1),
                _unshuffledItem(q2),
              ],
              deckTitle: 'Sprint Priorité',
              appState: appState,
              onReplay: () => replayCalls++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Bonne sum_1'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Suivant'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Bonne sum_2'));
        await tester.pumpAndSettle();
        expect(find.text('Voir le bilan'), findsOneWidget);

        await tester.tap(find.text('Voir le bilan'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(FlashcardSummaryScreen), findsOneWidget);
        expect(appState.progress.xp, 270);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('2 / 2'), findsOneWidget);
        expect(find.text('+70 XP'), findsOneWidget);
        expect(find.text('Bonus de série : +50 XP'), findsOneWidget);
        expect(find.text('Sans faute ! Bonus parfait'), findsOneWidget);
        expect(
          find.text('Nouveau rang débloqué : Apprenti Conducteur !'),
          findsOneWidget,
        );
        // No mistakes -> drill missed button hidden
        expect(find.textContaining('Travailler mes erreurs'), findsNothing);

        await tester.tap(find.text('Rejouer'));
        await tester.pump();
        expect(replayCalls, 1);

        // Also verify imperfect round (1/2) shows standard +25 bonus, no rank-up, and "Travailler mes erreurs (1)" launches missed drill
        final appState2 = await _createAppState(questions: <Question>[q1, q2]);
        await tester.pumpWidget(
          _wrapWithApp(
            key: UniqueKey(),
            FlashcardSummaryScreen(
              deckTitle: 'Sprint Priorité',
              totalCards: 2,
              correctCount: 1,
              maxCombo: 1,
              xpEarned: 10,
              roundBonusXp: 25,
              previousRank: FlashcardEngine.ranks[0],
              newRank: FlashcardEngine.ranks[0],
              missedInRound: <ExamQuestionItem>[_unshuffledItem(q2)],
              appState: appState2,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('50%'), findsOneWidget);
        expect(find.text('+35 XP'), findsOneWidget);
        expect(find.text('Bonus de série : +25 XP'), findsOneWidget);
        expect(find.textContaining('Nouveau rang débloqué'), findsNothing);

        final drillBtn = find.text('Travailler mes erreurs (1)');
        expect(drillBtn, findsOneWidget);
        await tester.tap(drillBtn);
        await tester.pumpAndSettle();

        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 1'), findsOneWidget);
        expect(find.text('Question sum_2 en français ?'), findsOneWidget);
      },
    );

    testWidgets(
      'FlashcardHubScreen renders Quick Mix, Missed Cards Drill when due, Sprint/Full toggle, and all 8 Topic Decks cleanly at 360x640',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final appState = await _createAppState(
          progress: UserProgress.initial().copyWith(
            masteredQuestionIds: const <String>{
              'speed_regions_001',
              'speed_regions_002',
              'road_signs_001',
            },
            missedQueue: const <String, int>{
              'priority_001': 0,
              'parking_002': 1,
            },
          ),
        );

        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: FlashcardHubScreen(appState: appState, random: Random(42)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.text('Mix Rapide (10 cartes)'), findsOneWidget);
        expect(find.text('Révision des erreurs (2)'), findsOneWidget);
        expect(find.text('Sprint 10'), findsOneWidget);
        expect(find.text('Complet'), findsOneWidget);

        // Tap Missed Cards Drill -> opens 2-card play screen
        await tester.tap(find.text('Révision des erreurs (2)'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 2'), findsOneWidget);

        // Close back to Hub
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardHubScreen), findsOneWidget);

        // Default Sprint (10) mode on 12-question Speed & Regions topic -> 10 cards
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Vitesses & Régions'),
          150,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Vitesses & Régions'));
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 10'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // Switch mode pill to Full Deck ('Complet') -> 12 cards!
        await tester.scrollUntilVisible(
          find.text('Complet'),
          -150,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Complet'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Vitesses & Régions'),
          150,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Vitesses & Régions'));
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 12'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // Scroll through all 8 Topic Decks at 360x640 with zero overflow
        for (final topic in TopicId.values) {
          final title = appState.strings.topicTitle(topic);
          await tester.scrollUntilVisible(
            find.text(title),
            180,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(title), findsOneWidget);
        }
      },
    );

    testWidgets(
      'HomeScreen Quick Mix and Review Missed Cards launch FlashcardPlayScreen cleanly',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

        final appState = await _createAppState(
          progress: UserProgress.initial().copyWith(
            missedQueue: const <String, int>{
              'speed_regions_003': 0,
              'priority_001': 1,
            },
          ),
        );

        await tester.pumpWidget(_wrapWithApp(AppShell(appState: appState)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 1. Home Quick Mix launches 10-card FlashcardPlayScreen
        await tester.tap(find.text('Sprint Mix (10)'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 10'), findsOneWidget);

        // Verify centered maxWidth <= maxStudyWidth (680) on 1280x800 desktop web
        final choiceRect = tester.getRect(find.byType(ChoiceTile).first);
        expect(choiceRect.width, lessThanOrEqualTo(AppTheme.maxStudyWidth));
        expect(choiceRect.center.dx, closeTo(640.0, 2.0));

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardPlayScreen), findsNothing);

        // 2. Home Review Missed Cards banner launches 2-card missed drill
        final missedBanner = find.text('Réviser mes erreurs (2 à revoir)');
        await tester.ensureVisible(missedBanner);
        await tester.pumpAndSettle();
        await tester.tap(missedBanner);
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardPlayScreen), findsOneWidget);
        expect(find.text('1 / 2'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 3. Home "Choisir un thème" navigates to FlashcardHubScreen tab
        await tester.tap(find.text('Choisir un thème'));
        await tester.pumpAndSettle();
        expect(find.byType(FlashcardHubScreen), findsOneWidget);
      },
    );

    testWidgets(
      'supports keyboard shortcuts (Digit1/Enter), shows missed-card graduation status (1/2 -> graduated), and guards mid-round exit in Dark Mode',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

        final q1 = _makeQuestion(
          id: 'speed_regions_001',
          topic: TopicId.speedRegions,
        );
        final q2 = _makeQuestion(id: 'priority_001', topic: TopicId.priority);
        final deck = <ExamQuestionItem>[
          ExamQuestionItem(question: q1, shuffledChoices: q1.choices),
          ExamQuestionItem(question: q2, shuffledChoices: q2.choices),
        ];

        final appState = await _createAppState(
          questions: <Question>[q1, q2],
          progress: UserProgress.initial().copyWith(
            missedQueue: const <String, int>{
              'speed_regions_001': 0,
              'priority_001': 1,
            },
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: FlashcardPlayScreen(
              deck: deck,
              deckTitle: 'Mix Rapide',
              appState: appState,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Desktop hint visible at 1280x800
        expect(find.textContaining('Raccourcis :'), findsOneWidget);

        // Press Digit1 -> selects correct choice 'a' and shows 1/2 progress pill
        await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
        await tester.pumpAndSettle();
        expect(find.text('Carte à revoir : 1/2 réussies'), findsOneWidget);

        // Press Enter -> advances to card 2
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        // Mid-round close triggers exit confirmation dialog; Cancel stays in game
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Quitter la série ?'), findsOneWidget);
        await tester.tap(find.text('Continuer'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 2'), findsOneWidget);

        // Press KeyA on card 2 (previously 1/2) -> graduates card!
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();
        expect(
          find.text('Carte maîtrisée ! Retirée des erreurs'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // Toggle bookmark star on card 2
        final bookmarkBtn = find.byIcon(Icons.bookmark_outline_rounded);
        expect(bookmarkBtn, findsOneWidget);
        await tester.tap(bookmarkBtn);
        await tester.pumpAndSettle();
        expect(appState.isBookmarked('priority_001'), isTrue);
        expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
      },
    );
  });
}
