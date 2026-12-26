import 'dart:io';

import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/data/progress_repository.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/l10n/app_strings.dart';
import 'package:code_route_be/main.dart';
import 'package:code_route_be/state/app_state.dart';
import 'package:code_route_be/ui/screens/app_shell.dart';
import 'package:code_route_be/ui/screens/exam/exam_intro_screen.dart';
import 'package:code_route_be/ui/screens/flashcards/flashcard_hub_screen.dart';
import 'package:code_route_be/ui/screens/guide/guide_screen.dart';
import 'package:code_route_be/ui/screens/home_screen.dart';
import 'package:code_route_be/ui/screens/progress_screen.dart';
import 'package:code_route_be/ui/theme/app_theme.dart';
import 'package:code_route_be/ui/theme/platform_adaptive.dart';
import 'package:code_route_be/ui/widgets/choice_tile.dart';
import 'package:code_route_be/ui/widgets/rank_progress_card.dart';
import 'package:code_route_be/ui/widgets/region_badge.dart';
import 'package:code_route_be/ui/widgets/timer_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeQuestionRepository extends QuestionRepository {
  _FakeQuestionRepository(this._questions);

  final List<Question> _questions;

  @override
  Future<List<Question>> loadAll() async => _questions;
}

List<Question> _buildSampleQuestions() {
  final questions = <Question>[];
  var index = 1;
  for (final topic in TopicId.values) {
    for (var i = 1; i <= 2; i++) {
      final id = '${topic.jsonKey}_00$i';
      final region = RegionCode.values[(index - 1) % RegionCode.values.length];
      questions.add(
        Question(
          id: id,
          topic: topic,
          region: region,
          isMajorInfraction: i == 2,
          prompt: LocalizedText(
            fr: 'Question $id en français ?',
            nl: 'Vraag $id in het Nederlands?',
          ),
          choices: const <Choice>[
            Choice(
              id: 'a',
              text: LocalizedText(fr: 'Réponse A', nl: 'Antwoord A'),
            ),
            Choice(
              id: 'b',
              text: LocalizedText(fr: 'Réponse B', nl: 'Antwoord B'),
            ),
            Choice(
              id: 'c',
              text: LocalizedText(fr: 'Réponse C', nl: 'Antwoord C'),
            ),
            Choice(
              id: 'd',
              text: LocalizedText(fr: 'Réponse D', nl: 'Antwoord D'),
            ),
          ],
          correctChoiceId: 'a',
          explanation: LocalizedText(fr: 'Explication $id', nl: 'Uitleg $id'),
        ),
      );
      index++;
    }
  }
  return questions;
}

Future<AppState> _createInitializedAppState({
  UserProgress? progress,
  AppLocale locale = AppLocale.fr,
  bool soundEnabled = true,
  List<Question>? questions,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final progressRepo = ProgressRepository();
  await progressRepo.saveLocale(locale);
  await progressRepo.saveSoundEnabled(soundEnabled);
  if (progress != null) {
    await progressRepo.saveProgress(progress);
  }

  final appState = AppState(
    questionRepository: _FakeQuestionRepository(
      questions ?? _buildSampleQuestions(),
    ),
    progressRepository: progressRepo,
  );
  await appState.init();
  return appState;
}

Widget _wrapWithApp(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Shared Widgets', () {
    testWidgets(
      'ChoiceTile enforces minimum 56dp height and renders idle/selected/correct/wrong states',
      (tester) async {
        var tapCount = 0;

        for (final state in ChoiceTileState.values) {
          await tester.pumpWidget(
            _wrapWithApp(
              Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ChoiceTile(
                    letter: 'A',
                    text:
                        'Je cède le passage aux conducteurs venant de droite.',
                    state: state,
                    onTap: () => tapCount++,
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final size = tester.getSize(find.byType(ChoiceTile));
          expect(
            size.height,
            greaterThanOrEqualTo(56.0),
            reason: 'ChoiceTile must be at least 56dp tall in state $state',
          );
          expect(find.text('A'), findsOneWidget);
          expect(
            find.text('Je cède le passage aux conducteurs venant de droite.'),
            findsOneWidget,
          );

          if (state == ChoiceTileState.correct) {
            expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
            expect(find.byIcon(Icons.cancel_rounded), findsNothing);
          } else if (state == ChoiceTileState.wrong) {
            expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
            expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
          } else {
            expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
            expect(find.byIcon(Icons.cancel_rounded), findsNothing);
          }
        }

        await tester.tap(find.byType(ChoiceTile));
        await tester.pump();
        expect(tapCount, 1);
      },
    );

    testWidgets('TimerBar switches color thresholds at >5s, <=5s, <=3s', (
      tester,
    ) async {
      // > 5s -> AppTheme.belgianBlue
      await tester.pumpWidget(
        _wrapWithApp(
          const Scaffold(
            body: TimerBar(remainingSeconds: 11, totalSeconds: 15),
          ),
        ),
      );
      expect(find.text('11s'), findsOneWidget);
      var indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.color, AppTheme.belgianBlue);

      // <= 5s && > 3s -> AppTheme.signalAmber
      await tester.pumpWidget(
        _wrapWithApp(
          const Scaffold(body: TimerBar(remainingSeconds: 5, totalSeconds: 15)),
        ),
      );
      expect(find.text('5s'), findsOneWidget);
      indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.color, AppTheme.signalAmber);

      await tester.pumpWidget(
        _wrapWithApp(
          const Scaffold(body: TimerBar(remainingSeconds: 4, totalSeconds: 15)),
        ),
      );
      expect(find.text('4s'), findsOneWidget);
      indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.color, AppTheme.signalAmber);

      // <= 3s -> AppTheme.dangerRed
      await tester.pumpWidget(
        _wrapWithApp(
          const Scaffold(body: TimerBar(remainingSeconds: 3, totalSeconds: 15)),
        ),
      );
      expect(find.text('3s'), findsOneWidget);
      indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.color, AppTheme.dangerRed);
    });

    testWidgets(
      'RegionBadge and RankProgressCard render localized region pills and max-rank states',
      (tester) async {
        final frStrings = AppStrings.of(AppLocale.fr);
        final nlStrings = AppStrings.of(AppLocale.nl);
        final maxRankProgress = UserProgress.initial().copyWith(
          xp: 5400,
          dailyStreak: 7,
          bestStreak: 12,
          masteredQuestionIds: const <String>{'q1', 'q2', 'q3'},
        );

        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    for (final region in RegionCode.values)
                      RegionBadge(region: region, strings: frStrings),
                    RankProgressCard(
                      progress: maxRankProgress,
                      strings: nlStrings,
                      totalQuestions: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Belgique'), findsOneWidget);
        expect(find.text('Bruxelles'), findsOneWidget);
        expect(find.text('Wallonie'), findsOneWidget);
        expect(find.text('Flandre'), findsOneWidget);
        expect(find.text('Rijbewijs op Zak'), findsOneWidget);
        expect(find.text('5400 XP'), findsOneWidget);
        expect(find.text('Maximale rang bereikt!'), findsOneWidget);
        expect(find.textContaining('50%'), findsOneWidget);
      },
    );

    testWidgets(
      'RegionBadge renders cleanly inside unconstrained Row and horizontal ScrollView without RenderFlex error',
      (tester) async {
        final frStrings = AppStrings.of(AppLocale.fr);

        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      RegionBadge(
                        region: RegionCode.brussels,
                        strings: frStrings,
                      ),
                      const Spacer(),
                      const Text('Topic'),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        for (final region in RegionCode.values)
                          RegionBadge(region: region, strings: frStrings),
                      ],
                    ),
                  ),
                  IntrinsicWidth(
                    child: RegionBadge(
                      region: RegionCode.wallonia,
                      strings: frStrings,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: find.byType(RegionBadge),
            matching: find.byType(Flexible),
          ),
          findsNothing,
        );
        expect(find.text('Topic'), findsOneWidget);
        expect(find.text('Bruxelles'), findsNWidgets(2));
        expect(find.text('Wallonie'), findsNWidgets(2));
      },
    );
  });

  group('AppShell, HomeScreen & ProgressScreen', () {
    testWidgets(
      'HomeScreen renders in French by default and switches live to Dutch on FR|NL tap',
      (tester) async {
        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 300,
            dailyStreak: 3,
            bestStreak: 5,
            masteredQuestionIds: const <String>{'speed_regions_001'},
          ),
        );

        await tester.pumpWidget(CodeRouteApp(appState: appState));
        await tester.pumpAndSettle();

        // French defaults
        expect(find.text('Code de la Route Belgique'), findsOneWidget);
        expect(find.text('Apprenti Conducteur'), findsOneWidget);
        expect(find.text('Flashcards Mini-Jeu'), findsOneWidget);
        expect(find.text('Sprint Mix (10)'), findsOneWidget);
        expect(find.text('Choisir un thème'), findsOneWidget);
        final homeScrollable = find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Examen Blanc (50 questions)'),
          200,
          scrollable: homeScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Examen Blanc (50 questions)'), findsOneWidget);
        expect(find.text('Lancer l’examen'), findsOneWidget);
        expect(find.text('Accueil'), findsOneWidget);
        expect(find.text('Progrès'), findsOneWidget);
        expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

        // Tap NL in top-bar FR | NL segmented toggle pill
        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();

        expect(appState.locale, AppLocale.nl);
        expect(appState.progress.xp, 300);
        await tester.scrollUntilVisible(
          find.text('Leerling-Bestuurder'),
          -200,
          scrollable: homeScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Leerling-Bestuurder'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Proefexamen (50 vragen)'),
          200,
          scrollable: homeScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Flashcards Minigame'), findsOneWidget);
        expect(find.text('Snelle Mix (10)'), findsOneWidget);
        expect(find.text('Kies een thema'), findsOneWidget);
        expect(find.text('Proefexamen (50 vragen)'), findsOneWidget);
        expect(find.text('Start examen'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Voortgang'), findsOneWidget);

        // Tap DE in top-bar FR | NL | DE segmented toggle pill
        await tester.tap(find.text('DE'));
        await tester.pumpAndSettle();

        expect(appState.locale, AppLocale.de);
        expect(appState.progress.xp, 300);
        await tester.scrollUntilVisible(
          find.text('Fahrschüler'),
          -200,
          scrollable: homeScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Fahrschüler'), findsOneWidget);
        expect(find.text('Start'), findsOneWidget);
        expect(find.text('Lernkarten'), findsOneWidget);
        expect(find.text('Prüfung'), findsOneWidget);
        expect(find.text('Fortschritt'), findsOneWidget);

        // Toggle sound button
        await tester.tap(find.byIcon(Icons.volume_up_rounded));
        await tester.pumpAndSettle();
        expect(appState.soundEnabled, isFalse);
        expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'HomeScreen displays Review Missed Cards banner only when missedQueue is non-empty',
      (tester) async {
        final appState = await _createInitializedAppState();
        var reviewMissedTapped = 0;

        await tester.pumpWidget(
          _wrapWithApp(
            AppShell(
              appState: appState,
              onReviewMissedTap: () => reviewMissedTapped++,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Empty missedQueue -> banner is NOT rendered
        expect(find.textContaining('Réviser mes erreurs'), findsNothing);

        // Record a wrong answer so missedQueue becomes non-empty
        await appState.recordFlashcardAnswer(
          questionId: 'speed_regions_001',
          isCorrect: false,
          xpEarned: 0,
        );
        await tester.pumpAndSettle();

        final bannerFinder = find.text('Réviser mes erreurs (1 à revoir)');
        await tester.scrollUntilVisible(
          bannerFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(bannerFinder);
        await tester.pumpAndSettle();
        expect(bannerFinder, findsOneWidget);

        await tester.tap(bannerFinder);
        await tester.pumpAndSettle();
        expect(reviewMissedTapped, 1);
      },
    );

    testWidgets(
      'AppShell renders cleanly with zero overflow at 360x640 mobile and 1280x800 desktop web',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final richProgress = UserProgress.initial().copyWith(
          xp: 1650,
          dailyStreak: 4,
          bestStreak: 9,
          masteredQuestionIds: const <String>{
            'speed_regions_001',
            'road_signs_001',
            'priority_001',
          },
          missedQueue: const <String, int>{
            'parking_001': 0,
            'vehicle_docs_002': 1,
          },
          examHistory: <ExamSummary>[
            ExamSummary(
              completedAt: DateTime(2026, 12, 22, 16, 15),
              score: 44,
              passed: true,
              majorInfractionCount: 0,
              standardMistakeCount: 6,
            ),
          ],
        );
        final appState = await _createInitializedAppState(
          progress: richProgress,
        );

        // 1. Mobile portrait 360x640
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        await tester.pumpWidget(_wrapWithApp(AppShell(appState: appState)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Navigate across all 4 bottom tabs on 360x640
        await tester.tap(find.text('Flashcards'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Examen'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Progrès'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Switch to Dutch on narrow 360x640 and scroll through ProgressScreen
        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Return to Home tab
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. Desktop web 1280x800 uses Left Sidebar (no bottom bar) and wide Bento layout
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(CupertinoTabBar), findsNothing);

        final homeRect = tester.getRect(find.byType(HomeScreen));
        expect(homeRect.width, greaterThan(AppTheme.maxContentWidth));
        expect(homeRect.width, lessThanOrEqualTo(AppTheme.maxWebContentWidth));
      },
    );

    testWidgets(
      'ProgressScreen renders per-topic mastery, exam history, be-1975-2026 ruleset badge, triggers Buy Me a Coffee callback, and requires double confirmation to reset progress',
      (tester) async {
        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 820,
            dailyStreak: 5,
            bestStreak: 8,
            masteredQuestionIds: const <String>{
              'speed_regions_001',
              'road_signs_001',
            },
            examHistory: <ExamSummary>[
              ExamSummary(
                completedAt: DateTime(2026, 12, 22, 14, 30),
                score: 46,
                passed: true,
                majorInfractionCount: 0,
                standardMistakeCount: 4,
              ),
              ExamSummary(
                completedAt: DateTime(2026, 12, 20, 10, 0),
                score: 38,
                passed: false,
                majorInfractionCount: 2,
                standardMistakeCount: 2,
              ),
            ],
          ),
        );

        var supportUrlLaunched = 0;

        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: ProgressScreen(
                appState: appState,
                onLaunchSupportUrl: () {
                  supportUrlLaunched++;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );

        Future<void> scrollTo(Finder target) async {
          await tester.scrollUntilVisible(target.first, 200, scrollable: scrollable);
          await tester.pumpAndSettle();
        }

        // 1. RankProgressCard + 6-tier Rank Ladder
        expect(find.text('820 XP'), findsOneWidget);
        expect(find.text('Pilote Urbain'), findsWidgets);

        await scrollTo(find.text('Permis en Poche'));
        expect(find.text('Permis en Poche'), findsOneWidget);

        // 2. Per-topic mastery across topics
        await scrollTo(find.text('Vitesses & Régions'));
        expect(find.text('Vitesses & Régions'), findsWidgets);

        await scrollTo(find.text('Véhicule, Documents & Éco-conduite'));
        expect(find.text('Véhicule, Documents & Éco-conduite'), findsOneWidget);

        // 3. Past 50-question Exam History (most recent first)
        await scrollTo(find.text('46/50'));
        expect(find.text('46/50'), findsWidgets);
        expect(find.text('Réussi'), findsOneWidget);
        expect(find.text('Fautes graves : 0 • Erreurs : 4'), findsOneWidget);

        await scrollTo(find.text('38/50'));
        expect(find.text('38/50'), findsWidgets);
        expect(find.text('Échoué'), findsOneWidget);
        expect(find.text('Fautes graves : 2 • Erreurs : 2'), findsOneWidget);

        // 4. Ruleset version badge (be-1975-2026) & Buy Me a Coffee callback
        await scrollTo(find.textContaining('be-1975-2026'));
        expect(find.textContaining('be-1975-2026'), findsOneWidget);

        final coffeeButton = find.text('Offrir un café');
        await scrollTo(coffeeButton);
        await tester.tap(coffeeButton);
        await tester.pumpAndSettle();
        expect(supportUrlLaunched, 1);

        // 5. Double-confirmed Reset Progress
        final resetButton = find.text('Réinitialiser la progression');
        await scrollTo(resetButton);

        // Cancel on 1st dialog -> progress preserved
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        expect(find.text('Réinitialiser vos statistiques ?'), findsOneWidget);
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(appState.progress.xp, 820);

        // Confirm 1st dialog, cancel on 2nd dialog -> progress STILL preserved
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuer'));
        await tester.pumpAndSettle();
        expect(find.text('Confirmation définitive'), findsOneWidget);
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(appState.progress.xp, 820);

        // Confirm 1st dialog AND confirm 2nd dialog -> progress wiped!
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuer'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tout effacer'));
        await tester.pumpAndSettle();

        expect(appState.progress.xp, 0);
        expect(appState.progress.examHistory, isEmpty);
        expect(find.text('Progression réinitialisée.'), findsOneWidget);

        await tester.drag(scrollable, const Offset(0, 400));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Passez votre premier examen blanc de 50 questions pour suivre vos scores ici.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CodeRouteApp renders loading screen before AppState.init finishes and AppShell supports custom tab builders and callbacks',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final uninitializedState = AppState(
          questionRepository: _FakeQuestionRepository(_buildSampleQuestions()),
          progressRepository: ProgressRepository(),
        );
        expect(uninitializedState.isLoaded, isFalse);

        await tester.pumpWidget(CodeRouteApp(appState: uninitializedState));
        // First frame before async init completes shows loading view
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pumpAndSettle();
        expect(uninitializedState.isLoaded, isTrue);
        expect(find.byType(AppShell), findsOneWidget);

        // Verify AppShell extension hooks for Tasks 7 & 8
        var quickMixCount = 0;
        var startExamCount = 0;
        await tester.pumpWidget(
          _wrapWithApp(
            AppShell(
              appState: uninitializedState,
              onQuickMixTap: () => quickMixCount++,
              onStartExamTap: () => startExamCount++,
              flashcardsTabBuilder: (_) =>
                  const Center(child: Text('Custom Flashcards Hook')),
              examTabBuilder: (_) =>
                  const Center(child: Text('Custom Exam Hook')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final homeScrollable = find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first;
        final quickMixBtn = find.text('Sprint Mix (10)');
        await tester.scrollUntilVisible(
          quickMixBtn,
          200,
          scrollable: homeScrollable,
        );
        await tester.ensureVisible(quickMixBtn);
        await tester.pumpAndSettle();
        await tester.tap(quickMixBtn);
        await tester.pump();
        expect(quickMixCount, 1);

        final startExamBtn = find.text('Lancer l’examen');
        await tester.scrollUntilVisible(
          startExamBtn,
          200,
          scrollable: homeScrollable,
        );
        await tester.ensureVisible(startExamBtn);
        await tester.pumpAndSettle();
        await tester.tap(startExamBtn);
        await tester.pump();
        expect(startExamCount, 1);

        await tester.tap(find.text('Flashcards'));
        await tester.pumpAndSettle();
        expect(find.text('Custom Flashcards Hook'), findsOneWidget);

        await tester.tap(find.text('Examen'));
        await tester.pumpAndSettle();
        expect(find.text('Custom Exam Hook'), findsOneWidget);
      },
    );

    testWidgets(
      'Dark theme toggle in AppShell and Appearance selector in ProgressScreen work with zero overflow at 360x640 and 1280x800',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 500,
            dailyStreak: 4,
            missedQueue: const <String, int>{'spd_001': 0},
          ),
        );

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        await tester.pumpWidget(CodeRouteApp(appState: appState));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

        // Toggle dark mode from top bar
        await tester.tap(find.byIcon(Icons.dark_mode_rounded).first);
        await tester.pumpAndSettle();
        expect(appState.themeMode, ThemeMode.dark);
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

        // Switch to Progress tab and verify 3-way Appearance selector
        await tester.tap(find.text('Progrès'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Apparence'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Apparence'), findsOneWidget);
        expect(find.text('Système'), findsOneWidget);
        expect(find.text('Clair'), findsOneWidget);
        expect(find.text('Sombre'), findsOneWidget);

        await tester.ensureVisible(find.text('Clair'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Clair'));
        await tester.pumpAndSettle();
        expect(appState.themeMode, ThemeMode.light);

        await tester.ensureVisible(find.text('Sombre'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sombre'));
        await tester.pumpAndSettle();
        expect(appState.themeMode, ThemeMode.dark);

        // Verify wide desktop viewport in Dark Mode
        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'Generated bespoke Belgian car/flag app icons exist across all target platforms',
      () {
        const expectedIconFiles = <String>[
          'assets/icons/app_icon_1024.png',
          'assets/store/play_store_icon_512.png',
          'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
          'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
          'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png',
          'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png',
          'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
          'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png',
          'android/app/src/main/res/values/ic_launcher_background.xml',
          'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
          'web/favicon.png',
          'web/icons/Icon-192.png',
          'web/icons/Icon-512.png',
          'web/icons/Icon-maskable-192.png',
          'web/icons/Icon-maskable-512.png',
          'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
        ];
        for (final path in expectedIconFiles) {
          final file = File(path);
          expect(file.existsSync(), isTrue, reason: 'Missing icon file: $path');
          expect(file.lengthSync(), greaterThan(0), reason: 'Empty icon file: $path');
        }
      },
    );

    testWidgets(
      'Desktop Web (1280x800) shows left sidebar with missed badge, sidebar toggles, and wide 2-column Bento tabs',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 900,
            dailyStreak: 6,
            missedQueue: const <String, int>{
              'speed_regions_001': 0,
              'priority_001': 1,
            },
          ),
        );

        await tester.pumpWidget(CodeRouteApp(appState: appState));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Desktop sidebar replaces bottom NavigationBar and mobile AppBar
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(CupertinoTabBar), findsNothing);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('2'), findsOneWidget); // missed badge pill in sidebar

        // Walk all 4 tabs in Light Mode
        await tester.tap(find.text('Flashcards'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Mix Rapide (10 cartes)'), findsOneWidget);

        await tester.tap(find.text('Examen'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Examen Théorique Blanc — Permis B'), findsOneWidget);

        await tester.tap(find.text('Progrès'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Maîtrise par thème'), findsOneWidget);

        // Sidebar footer toggles work live
        await tester.tap(find.text('NL'));
        await tester.pumpAndSettle();
        expect(appState.locale, AppLocale.nl);
        expect(find.text('Voortgang'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.dark_mode_rounded).first);
        await tester.pumpAndSettle();
        expect(appState.themeMode, ThemeMode.dark);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Tablet viewport (820x1180) renders compact left rail without bottom navigation bar',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(820, 1180);

        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 400,
            missedQueue: const <String, int>{'speed_regions_001': 0},
          ),
        );

        await tester.pumpWidget(_wrapWithApp(AppShell(appState: appState)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(CupertinoTabBar), findsNothing);
        expect(find.byType(AppBar), findsOneWidget);

        for (final label in <String>['Flashcards', 'Examen', 'Progrès', 'Accueil']) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Native iOS (390x844) renders CupertinoTabBar, CupertinoSlidingSegmentedControl, centered nav bar, CupertinoActivityIndicator, and CupertinoAlertDialog',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light().copyWith(platform: TargetPlatform.iOS),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: PlatformAdaptive.loadingIndicator(context),
                ),
              ),
            ),
          ),
        );
        expect(find.byType(CupertinoActivityIndicator), findsOneWidget);

        final iosAppState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 520,
            missedQueue: const <String, int>{'speed_regions_001': 0},
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light().copyWith(platform: TargetPlatform.iOS),
            home: AppShell(appState: iosAppState),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(CupertinoTabBar), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.text('FR'), findsOneWidget);
        expect(find.text('NL'), findsOneWidget);
        expect(find.text('DE'), findsOneWidget);
        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.centerTitle, isTrue);

        // Flashcards tab shows CupertinoSlidingSegmentedControl for Sprint/Full
        await tester.tap(find.text('Flashcards'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byType(CupertinoSlidingSegmentedControl<bool>),
          findsOneWidget,
        );

        // Progress tab shows CupertinoSlidingSegmentedControl for ThemeMode & CupertinoAlertDialog on reset
        await tester.tap(find.text('Progrès'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byType(CupertinoSlidingSegmentedControl<ThemeMode>),
          findsOneWidget,
        );

        final scrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        final resetBtn = find.text('Réinitialiser la progression');
        await tester.scrollUntilVisible(resetBtn, 200, scrollable: scrollable);
        await tester.ensureVisible(resetBtn);
        await tester.pumpAndSettle();
        await tester.tap(resetBtn);
        await tester.pumpAndSettle();
        expect(find.byType(CupertinoAlertDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();

        // Dark mode iOS renders cleanly with zero overflow
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark().copyWith(platform: TargetPlatform.iOS),
            home: AppShell(appState: iosAppState),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(CupertinoTabBar), findsOneWidget);
      },
    );

    testWidgets(
      'Native Android (360x640) renders Material 3 NavigationBar with missed Badge and Material AlertDialog',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        final appState = await _createInitializedAppState(
          progress: UserProgress.initial().copyWith(
            xp: 300,
            missedQueue: const <String, int>{'speed_regions_001': 0},
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light().copyWith(platform: TargetPlatform.android),
            home: AppShell(appState: appState),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(CupertinoTabBar), findsNothing);
        expect(find.byType(Badge), findsWidgets);

        await tester.tap(find.text('Progrès'));
        await tester.pumpAndSettle();
        final scrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        final resetBtn = find.text('Réinitialiser la progression');
        await tester.scrollUntilVisible(resetBtn, 200, scrollable: scrollable);
        await tester.ensureVisible(resetBtn);
        await tester.pumpAndSettle();
        await tester.tap(resetBtn);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byType(CupertinoAlertDialog), findsNothing);
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'GuideScreen (5th tab) searches/filters 68 signs, switches sub-tabs cleanly, and store gate hides Buy Me a Coffee',
      (tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

        final appState = await _createInitializedAppState();
        await tester.pumpWidget(CodeRouteApp(appState: appState));
        await tester.pumpAndSettle();

        // Open Mémo (5th destination) on desktop web
        await tester.tap(find.text('Mémo'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Mémo & Signalisation'), findsOneWidget);

        // Search for B5 STOP sign (matches EditableText query + sign badge)
        await tester.enterText(find.byType(TextField), 'B5');
        await tester.pumpAndSettle();
        expect(find.text('B5'), findsAtLeastNWidgets(2));

        // Switch across Speeds, Distances, Fautes graves sub-tabs
        await tester.tap(find.text('Vitesses'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Distances'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Fautes graves'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Mobile 390x844 check across 5-tab bar in DE
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
        await tester.tap(find.text('DE'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Memo'), findsOneWidget);

        // Verify STORE_RELEASE gate hides Buy Me a Coffee & keeps Official Sources + Privacy Policy visible
        var privacyLaunched = 0;
        final launchedSources = <Uri>[];
        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: ProgressScreen(
                appState: appState,
                showExternalSupport: false,
                onLaunchPrivacyUrl: () => privacyLaunched++,
                onLaunchSourceUrl: launchedSources.add,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Offrir un café'), findsNothing);
        expect(find.text('Koop een koffie'), findsNothing);
        final justelLink = find.text('www.ejustice.just.fgov.be');
        await tester.scrollUntilVisible(
          justelLink,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('mobilit.belgium.be'), findsOneWidget);
        expect(find.text('mobilite-mobiliteit.brussels'), findsOneWidget);
        expect(find.text('www.vlaanderen.be'), findsOneWidget);
        expect(find.text('mobilite.wallonie.be'), findsOneWidget);
        await tester.tap(justelLink);
        expect(launchedSources, hasLength(1));
        expect(
          launchedSources.single.toString(),
          AppStrings.officialSourceJustelUrl,
        );
        final privacyBtn = find.text('Datenschutzerklärung');
        await tester.scrollUntilVisible(
          privacyBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(privacyBtn);
        expect(privacyLaunched, 1);

        // Verify Play Store feature graphic & privacy policy HTML exist on disk
        expect(
          File('assets/store/play_store_feature_graphic_1024x500.png')
              .existsSync(),
          isTrue,
        );
        expect(File('web/privacy/index.html').existsSync(), isTrue);
      },
    );

    testWidgets(
      'CodeRouteApp preserves initial /guide deep link across async init and handles tab & pushed routes cleanly',
      (tester) async {
        tester.platformDispatcher.defaultRouteNameTestValue = '/guide';
        addTearDown(
          tester.platformDispatcher.clearDefaultRouteNameTestValue,
        );

        SharedPreferences.setMockInitialValues(<String, Object>{});
        final uninitializedState = AppState(
          questionRepository: _FakeQuestionRepository(_buildSampleQuestions()),
          progressRepository: ProgressRepository(),
        );

        await tester.pumpWidget(CodeRouteApp(appState: uninitializedState));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(GuideScreen), findsOneWidget);

        await tester.tap(find.text('Examen'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ExamIntroScreen), findsOneWidget);

        await tester.tap(find.text('Flashcards'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(FlashcardHubScreen), findsOneWidget);

        await tester.binding.handlePushRoute('/progress');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ProgressScreen), findsOneWidget);
      },
    );
  });
}
