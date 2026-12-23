import 'dart:math';

import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/domain/flashcard_engine.dart';
import 'package:code_route_be/l10n/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

Question _card(
  String id, {
  TopicId topic = TopicId.roadSigns,
  RegionCode region = RegionCode.all,
}) {
  return Question(
    id: id,
    topic: topic,
    region: region,
    isMajorInfraction: false,
    prompt: LocalizedText(fr: 'Carte $id ?', nl: 'Kaart $id?'),
    choices: <Choice>[
      Choice(
        id: 'a',
        text: LocalizedText(fr: '$id-A', nl: '$id-A'),
      ),
      Choice(
        id: 'b',
        text: LocalizedText(fr: '$id-B', nl: '$id-B'),
      ),
      Choice(
        id: 'c',
        text: LocalizedText(fr: '$id-C', nl: '$id-C'),
      ),
      Choice(
        id: 'd',
        text: LocalizedText(fr: '$id-D', nl: '$id-D'),
      ),
    ],
    correctChoiceId: 'c',
    explanation: LocalizedText(fr: 'Exp $id', nl: 'Uitleg $id'),
  );
}

void main() {
  group('FlashcardEngine XP, Combo Multipliers & Ranks', () {
    test('exposes XP and graduation constants', () {
      expect(FlashcardEngine.baseXpPerCorrect, 10);
      expect(FlashcardEngine.roundCompletionBonusStandard, 25);
      expect(FlashcardEngine.roundCompletionBonusPerfect, 50);
      expect(FlashcardEngine.missedGraduationTarget, 2);
      expect(FlashcardEngine.examCompletionBonus, 100);
      expect(FlashcardEngine.examPassBonus, 100);
    });

    test(
      'multiplierForStreak and xpForCorrectAnswer match all streak tiers',
      () {
        expect(FlashcardEngine.multiplierForStreak(-1), 1.0);
        expect(FlashcardEngine.multiplierForStreak(0), 1.0);
        expect(FlashcardEngine.multiplierForStreak(1), 1.0);
        expect(FlashcardEngine.multiplierForStreak(2), 1.0);
        expect(FlashcardEngine.multiplierForStreak(3), 1.5);
        expect(FlashcardEngine.multiplierForStreak(4), 1.5);
        expect(FlashcardEngine.multiplierForStreak(5), 2.0);
        expect(FlashcardEngine.multiplierForStreak(9), 2.0);
        expect(FlashcardEngine.multiplierForStreak(10), 3.0);
        expect(FlashcardEngine.multiplierForStreak(15), 3.0);

        expect(FlashcardEngine.xpForCorrectAnswer(0), 10);
        expect(FlashcardEngine.xpForCorrectAnswer(1), 10);
        expect(FlashcardEngine.xpForCorrectAnswer(2), 10);
        expect(FlashcardEngine.xpForCorrectAnswer(3), 15);
        expect(FlashcardEngine.xpForCorrectAnswer(4), 15);
        expect(FlashcardEngine.xpForCorrectAnswer(5), 20);
        expect(FlashcardEngine.xpForCorrectAnswer(9), 20);
        expect(FlashcardEngine.xpForCorrectAnswer(10), 30);
        expect(FlashcardEngine.xpForCorrectAnswer(15), 30);
      },
    );

    test('roundCompletionBonus returns 50 for perfect, 25 for partial, 0 for empty', () {
      expect(FlashcardEngine.roundCompletionBonus(correct: 10, total: 10), 50);
      expect(FlashcardEngine.roundCompletionBonus(correct: 7, total: 10), 25);
      expect(FlashcardEngine.roundCompletionBonus(correct: 0, total: 10), 25);
      expect(FlashcardEngine.roundCompletionBonus(correct: 0, total: 0), 0);
      expect(FlashcardEngine.roundCompletionBonus(correct: 0, total: -3), 0);
    });

    test(
      'rankForXp and nextRankForXp match all 6 bilingual rank thresholds',
      () {
        expect(FlashcardEngine.ranks, hasLength(6));
        expect(FlashcardEngine.ranks.map((r) => r.level).toList(), const <int>[
          1,
          2,
          3,
          4,
          5,
          6,
        ]);
        expect(FlashcardEngine.ranks.map((r) => r.minXp).toList(), const <int>[
          0,
          250,
          750,
          1500,
          3000,
          5000,
        ]);
        expect(
          FlashcardEngine.ranks.map((r) => r.title).toList(),
          equals(AppStrings.bilingualRankTitles),
        );

        expect(FlashcardEngine.rankForXp(0).level, 1);
        expect(FlashcardEngine.nextRankForXp(0)?.level, 2);

        expect(FlashcardEngine.rankForXp(249).level, 1);
        expect(FlashcardEngine.nextRankForXp(249)?.minXp, 250);

        expect(FlashcardEngine.rankForXp(250).level, 2);
        expect(FlashcardEngine.nextRankForXp(250)?.level, 3);

        expect(FlashcardEngine.rankForXp(750).level, 3);
        expect(FlashcardEngine.nextRankForXp(750)?.level, 4);

        expect(FlashcardEngine.rankForXp(1500).level, 4);
        expect(FlashcardEngine.nextRankForXp(1500)?.level, 5);

        expect(FlashcardEngine.rankForXp(3000).level, 5);
        expect(FlashcardEngine.nextRankForXp(3000)?.level, 6);

        expect(FlashcardEngine.rankForXp(5000).level, 6);
        expect(FlashcardEngine.nextRankForXp(5000), isNull);

        expect(FlashcardEngine.rankForXp(9999).level, 6);
        expect(FlashcardEngine.nextRankForXp(9999), isNull);
      },
    );
  });

  group('FlashcardEngine Missed Queue & Daily Streak', () {
    test('updateDailyStreak handles first day, same day, consecutive day, and 2-day gap', () {
      var progress = UserProgress.initial();

      // First day -> 1
      progress = FlashcardEngine.updateDailyStreak(
        progress,
        DateTime(2026, 2, 28, 9, 15),
      );
      expect(progress.dailyStreak, 1);
      expect(progress.bestStreak, 1);
      expect(progress.lastStudiedDate, '2026-02-28');

      // Same day -> stays 1
      progress = FlashcardEngine.updateDailyStreak(
        progress,
        DateTime(2026, 2, 28, 22, 45),
      );
      expect(progress.dailyStreak, 1);
      expect(progress.bestStreak, 1);
      expect(progress.lastStudiedDate, '2026-02-28');

      // Next calendar day across month boundary -> 2
      progress = FlashcardEngine.updateDailyStreak(
        progress,
        DateTime(2026, 3, 1, 8, 0),
      );
      expect(progress.dailyStreak, 2);
      expect(progress.bestStreak, 2);
      expect(progress.lastStudiedDate, '2026-03-01');

      // Another consecutive day -> 3
      progress = FlashcardEngine.updateDailyStreak(
        progress,
        DateTime(2026, 3, 2, 18, 30),
      );
      expect(progress.dailyStreak, 3);
      expect(progress.bestStreak, 3);
      expect(progress.lastStudiedDate, '2026-03-02');

      // 2-day gap (skipping March 3) -> resets dailyStreak to 1, preserves bestStreak 3
      progress = FlashcardEngine.updateDailyStreak(
        progress,
        DateTime(2026, 3, 4, 10, 0),
      );
      expect(progress.dailyStreak, 1);
      expect(progress.bestStreak, 3);
      expect(progress.lastStudiedDate, '2026-03-04');
    });

    test('recordFlashcardAnswer requires 2 consecutive correct answers to graduate from missedQueue', () {
      final day = DateTime(2026, 12, 23, 14, 0);
      var progress = UserProgress.initial().copyWith(
        masteredQuestionIds: <String>{'q_mastered'},
      );

      // Wrong answer on previously mastered card -> enters missedQueue at 0 and leaves mastered.
      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_mastered',
        isCorrect: false,
        xpEarned: 0,
        now: day,
      );
      expect(progress.missedQueue, <String, int>{'q_mastered': 0});
      expect(progress.masteredQuestionIds, isEmpty);
      expect(progress.xp, 0);
      expect(progress.dailyStreak, 1);

      // 1st correct -> increments count to 1, still in missedQueue, not yet mastered.
      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_mastered',
        isCorrect: true,
        xpEarned: 10,
        now: day,
      );
      expect(progress.missedQueue, <String, int>{'q_mastered': 1});
      expect(progress.masteredQuestionIds, isEmpty);
      expect(progress.xp, 10);

      // Wrong again -> resets count to 0.
      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_mastered',
        isCorrect: false,
        xpEarned: -5,
        now: day,
      );
      expect(progress.missedQueue, <String, int>{'q_mastered': 0});
      expect(progress.masteredQuestionIds, isEmpty);
      expect(progress.xp, 10); // negative xpEarned is ignored

      // Two consecutive correct answers -> graduates out of missedQueue into masteredQuestionIds.
      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_mastered',
        isCorrect: true,
        xpEarned: 10,
        now: day,
      );
      expect(progress.missedQueue, <String, int>{'q_mastered': 1});

      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_mastered',
        isCorrect: true,
        xpEarned: 10,
        now: day,
      );
      expect(progress.missedQueue, isEmpty);
      expect(progress.masteredQuestionIds, <String>{'q_mastered'});
      expect(progress.xp, 30);

      // Correct answer on unseen card -> added directly to masteredQuestionIds.
      progress = FlashcardEngine.recordFlashcardAnswer(
        progress,
        questionId: 'q_unseen',
        isCorrect: true,
        xpEarned: 15,
        now: day,
      );
      expect(progress.missedQueue, isEmpty);
      expect(progress.masteredQuestionIds, <String>{'q_mastered', 'q_unseen'});
      expect(progress.xp, 45);
    });
  });

  group('FlashcardEngine.buildFlashcardDeck', () {
    test('prioritizes missed -> unseen -> mastered, filters by topic & IDs, caps gracefully, and shuffles choices', () {
      final pool = <Question>[
        _card('m_1', topic: TopicId.roadSigns),
        _card('m_2', topic: TopicId.roadSigns),
        _card('u_1', topic: TopicId.roadSigns),
        _card('u_2', topic: TopicId.roadSigns),
        _card('k_1', topic: TopicId.roadSigns),
        _card('k_2', topic: TopicId.roadSigns),
        _card('other_topic', topic: TopicId.parking),
      ];

      final progress = UserProgress.initial().copyWith(
        missedQueue: <String, int>{'k_1': 0, 'k_2': 1},
        masteredQuestionIds: <String>{'m_1', 'm_2'},
      );

      final deck = FlashcardEngine.buildFlashcardDeck(
        pool: pool,
        progress: progress,
        topic: TopicId.roadSigns,
        random: Random(42),
      );

      expect(deck, hasLength(6));
      final ids = deck.map((item) => item.question.id).toList();
      // First 2 must be missed ('k_1', 'k_2'), next 2 unseen ('u_1', 'u_2'), last 2 mastered ('m_1', 'm_2').
      expect(ids.sublist(0, 2), unorderedEquals(<String>['k_1', 'k_2']));
      expect(ids.sublist(2, 4), unorderedEquals(<String>['u_1', 'u_2']));
      expect(ids.sublist(4, 6), unorderedEquals(<String>['m_1', 'm_2']));

      // Verify choices are valid 4-choice sets preserving correctChoiceId.
      var sawShuffledChoices = false;
      for (final item in deck) {
        final choiceIds = item.shuffledChoices.map((c) => c.id).toList();
        expect(choiceIds, unorderedEquals(const <String>['a', 'b', 'c', 'd']));
        if (choiceIds.join() != 'abcd') {
          sawShuffledChoices = true;
        }
        expect(
          item.shuffledChoices
              .singleWhere((c) => c.id == item.question.correctChoiceId)
              .id,
          'c',
        );
      }
      expect(sawShuffledChoices, isTrue);

      // Caps gracefully when filtered pool < limit.
      final subsetDeck = FlashcardEngine.buildFlashcardDeck(
        pool: pool,
        progress: progress,
        onlyQuestionIds: const <String>{'k_2', 'other_topic'},
        limit: 10,
        random: Random(7),
      );
      expect(
        subsetDeck.map((item) => item.question.id).toList(),
        equals(<String>['k_2', 'other_topic']),
      );

      // Caps to exact limit when filtered pool > limit, keeping highest priority buckets first.
      final cappedDeck = FlashcardEngine.buildFlashcardDeck(
        pool: pool,
        progress: progress,
        topic: TopicId.roadSigns,
        limit: 3,
        random: Random(99),
      );
      expect(cappedDeck, hasLength(3));
      expect(
        cappedDeck.take(2).map((item) => item.question.id),
        unorderedEquals(<String>['k_1', 'k_2']),
      );
      expect(<String>{'u_1', 'u_2'}, contains(cappedDeck[2].question.id));
    });
  });
}
