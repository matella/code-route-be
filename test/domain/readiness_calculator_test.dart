import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/domain/flashcard_engine.dart';
import 'package:code_route_be/domain/readiness_calculator.dart';
import 'package:code_route_be/ui/navigation/web_url_sync.dart';
import 'package:flutter_test/flutter_test.dart';

Question _q(
  String id, {
  TopicId topic = TopicId.speedRegions,
  bool isMajor = false,
}) {
  return Question(
    id: id,
    topic: topic,
    region: RegionCode.all,
    isMajorInfraction: isMajor,
    prompt: LocalizedText(fr: 'FR $id', nl: 'NL $id', de: 'DE $id'),
    choices: const <Choice>[
      Choice(
        id: 'a',
        text: LocalizedText(fr: 'A', nl: 'A', de: 'A'),
      ),
      Choice(
        id: 'b',
        text: LocalizedText(fr: 'B', nl: 'B', de: 'B'),
      ),
      Choice(
        id: 'c',
        text: LocalizedText(fr: 'C', nl: 'C', de: 'C'),
      ),
      Choice(
        id: 'd',
        text: LocalizedText(fr: 'D', nl: 'D', de: 'D'),
      ),
    ],
    correctChoiceId: 'a',
    explanation: LocalizedText(fr: 'E $id', nl: 'E $id', de: 'E $id'),
    ruleRef: 'Art. 1',
  );
}

void main() {
  group('Spaced Repetition & Daily Goal', () {
    test('Leitner 3 / 7 / 14-day review intervals trigger accurately across dates', () {
      final base = DateTime(2026, 12, 1);
      final p0 = UserProgress.initial();

      // Correct answer on unseen card -> masteredAt=2026-12-01, streak=1, dailyCards=1
      final p1 = FlashcardEngine.recordFlashcardAnswer(
        p0,
        questionId: 'q1',
        isCorrect: true,
        xpEarned: 10,
        now: base,
      );
      expect(p1.masteredQuestionIds, contains('q1'));
      expect(p1.masteredAt['q1'], '2026-12-01');
      expect(p1.masteredStreak['q1'], 1);
      expect(p1.dailyCardsCompleted, 1);
      expect(p1.dailyGoalDate, '2026-12-01');

      // Day +6 is NOT yet due for streak=1 (interval index 1 -> 7 days)
      expect(
        FlashcardEngine.isDueForReview(p1, 'q1', DateTime(2026, 12, 7)),
        isFalse,
      );
      // Day +7 IS due!
      expect(
        FlashcardEngine.isDueForReview(p1, 'q1', DateTime(2026, 12, 8)),
        isTrue,
      );
      expect(
        FlashcardEngine.dueReviewQuestionIds(p1, DateTime(2026, 12, 8)),
        contains('q1'),
      );

      // Next day answer resets dailyCardsCompleted to 1; wrong answer clears masteredAt/streak
      final p2 = FlashcardEngine.recordFlashcardAnswer(
        p1,
        questionId: 'q1',
        isCorrect: false,
        xpEarned: 0,
        now: DateTime(2026, 12, 8),
      );
      expect(p2.dailyCardsCompleted, 1);
      expect(p2.dailyGoalDate, '2026-12-08');
      expect(p2.masteredAt.containsKey('q1'), isFalse);
      expect(p2.masteredStreak.containsKey('q1'), isFalse);
      expect(
        FlashcardEngine.isDueForReview(p2, 'q1', DateTime(2026, 12, 20)),
        isFalse,
      );
    });
  });

  group('ReadinessCalculator', () {
    test('computes ready status, weakest topic, due reviews, and daily progress', () {
      final pool = <Question>[
        _q('s1', topic: TopicId.speedRegions, isMajor: true),
        _q('s2', topic: TopicId.speedRegions),
        _q('p1', topic: TopicId.priority, isMajor: true),
        _q('p2', topic: TopicId.priority),
      ];

      final now = DateTime(2026, 12, 23);
      final progress = UserProgress.initial().copyWith(
        masteredQuestionIds: const <String>{'s1', 's2', 'p1'},
        masteredAt: const <String, String>{
          's1': '2026-12-01', // due!
          's2': '2026-12-22', // fresh
          'p1': '2026-12-22',
        },
        masteredStreak: const <String, int>{'s1': 0, 's2': 1, 'p1': 1},
        missedQueue: const <String, int>{'p2': 0},
        dailyCardsCompleted: 12,
        dailyGoalDate: '2026-12-23',
        dailyGoalTarget: 15,
        examHistory: <ExamSummary>[
          ExamSummary(
            completedAt: DateTime(2026, 12, 22),
            score: 45,
            passed: true,
            majorInfractionCount: 0,
            standardMistakeCount: 5,
          ),
          ExamSummary(
            completedAt: DateTime(2026, 12, 21),
            score: 43,
            passed: true,
            majorInfractionCount: 1,
            standardMistakeCount: 2,
          ),
          ExamSummary(
            completedAt: DateTime(2026, 12, 20),
            score: 39,
            passed: false,
            majorInfractionCount: 2,
            standardMistakeCount: 1,
          ),
        ],
      );

      final readiness = ReadinessCalculator.compute(
        progress: progress,
        questions: pool,
        now: now,
      );

      expect(readiness.isReady, isTrue);
      expect(readiness.recentPasses, 2);
      expect(readiness.recentTotal, 3);
      expect(readiness.overallMastery, closeTo(0.75, 1e-9));
      expect(readiness.majorMissedCount, 0);
      expect(readiness.weakestTopic, TopicId.priority);
      expect(readiness.weakestTopicMastery, closeTo(0.5, 1e-9));
      expect(readiness.dueReviewCount, 1);
      expect(readiness.dailyCardsToday, 12);
      expect(readiness.dailyGoalTarget, 15);
      expect(readiness.score, greaterThan(0.7));
    });
  });

  group('WebUrlSync hash mapping', () {
    test('maps all 5 tab indices cleanly and falls back safely to 0', () {
      expect(WebUrlSync.hashForIndex(0), '#/');
      expect(WebUrlSync.hashForIndex(1), '#/flashcards');
      expect(WebUrlSync.hashForIndex(2), '#/exam');
      expect(WebUrlSync.hashForIndex(3), '#/guide');
      expect(WebUrlSync.hashForIndex(4), '#/progress');
      expect(WebUrlSync.hashForIndex(99), '#/');

      expect(WebUrlSync.routePathForIndex(0), '/');
      expect(WebUrlSync.routePathForIndex(1), '/flashcards');
      expect(WebUrlSync.routePathForIndex(2), '/exam');
      expect(WebUrlSync.routePathForIndex(3), '/guide');
      expect(WebUrlSync.routePathForIndex(4), '/progress');
      expect(WebUrlSync.routePathForIndex(99), '/');

      expect(WebUrlSync.indexFromHash(null), 0);
      expect(WebUrlSync.indexFromHash(''), 0);
      expect(WebUrlSync.indexFromHash('#'), 0);
      expect(WebUrlSync.indexFromHash('#/'), 0);
      expect(WebUrlSync.indexFromHash('#/flashcards'), 1);
      expect(WebUrlSync.indexFromHash('#/exam'), 2);
      expect(WebUrlSync.indexFromHash('#/guide/'), 3);
      expect(WebUrlSync.indexFromHash('#/PROGRESS'), 4);
      expect(WebUrlSync.indexFromHash('#/unknown'), 0);
    });
  });
}
