import 'dart:math';

import '../data/models/question.dart';
import '../data/models/user_progress.dart';
import 'exam_generator.dart';

class FlashcardEngine {
  const FlashcardEngine._();

  static const int baseXpPerCorrect = 10;
  static const int roundCompletionBonusStandard = 25;
  static const int roundCompletionBonusPerfect = 50;
  static const int missedGraduationTarget = 2;
  static const int examCompletionBonus = 100;
  static const int examPassBonus = 100;
  static const List<int> spacedIntervalsDays = <int>[3, 7, 14];

  static const List<PlayerRank> ranks = <PlayerRank>[
    PlayerRank(
      level: 1,
      minXp: 0,
      title: LocalizedText(
        fr: 'Piéton Curieux',
        nl: 'Nieuwsgierige Voetganger',
        de: 'Neugieriger Fußgänger',
      ),
    ),
    PlayerRank(
      level: 2,
      minXp: 250,
      title: LocalizedText(
        fr: 'Apprenti Conducteur',
        nl: 'Leerling-Bestuurder',
        de: 'Fahrschüler',
      ),
    ),
    PlayerRank(
      level: 3,
      minXp: 750,
      title: LocalizedText(
        fr: 'Pilote Urbain',
        nl: 'Stadsbestuurder',
        de: 'Stadtfahrer',
      ),
    ),
    PlayerRank(
      level: 4,
      minXp: 1500,
      title: LocalizedText(
        fr: 'As de la Priorité',
        nl: 'Voorrangskampioen',
        de: 'Vorrangprofi',
      ),
    ),
    PlayerRank(
      level: 5,
      minXp: 3000,
      title: LocalizedText(
        fr: 'Maître des Trois Régions',
        nl: 'Meester van de Drie Gewesten',
        de: 'Meister der drei Regionen',
      ),
    ),
    PlayerRank(
      level: 6,
      minXp: 5000,
      title: LocalizedText(
        fr: 'Permis en Poche',
        nl: 'Rijbewijs op Zak',
        de: 'Führerschein sicher',
      ),
    ),
  ];

  static double multiplierForStreak(int streak) {
    if (streak >= 10) {
      return 3.0;
    }
    if (streak >= 5) {
      return 2.0;
    }
    if (streak >= 3) {
      return 1.5;
    }
    return 1.0;
  }

  static int xpForCorrectAnswer(int newStreak) {
    return (baseXpPerCorrect * multiplierForStreak(newStreak)).round();
  }

  static int roundCompletionBonus({required int correct, required int total}) {
    if (total <= 0) {
      return 0;
    }
    return correct == total
        ? roundCompletionBonusPerfect
        : roundCompletionBonusStandard;
  }

  static PlayerRank rankForXp(int xp) {
    for (var i = ranks.length - 1; i >= 0; i--) {
      if (xp >= ranks[i].minXp) {
        return ranks[i];
      }
    }
    return ranks.first;
  }

  static PlayerRank? nextRankForXp(int xp) {
    final current = rankForXp(xp);
    final nextIndex = current.level;
    if (nextIndex >= ranks.length) {
      return null;
    }
    return ranks[nextIndex];
  }

  static UserProgress updateDailyStreak(UserProgress current, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final todayStr = _formatDate(today);
    final yesterdayStr = _formatDate(yesterday);

    final int newDailyStreak;
    if (current.lastStudiedDate == todayStr) {
      newDailyStreak = current.dailyStreak;
    } else if (current.lastStudiedDate == yesterdayStr) {
      newDailyStreak = current.dailyStreak + 1;
    } else {
      newDailyStreak = 1;
    }

    final newBestStreak = max(current.bestStreak, newDailyStreak);
    return current.copyWith(
      dailyStreak: newDailyStreak,
      bestStreak: newBestStreak,
      lastStudiedDate: todayStr,
    );
  }

  static bool isDueForReview(
    UserProgress progress,
    String questionId,
    DateTime now,
  ) {
    if (!progress.masteredQuestionIds.contains(questionId)) {
      return false;
    }
    final rawDate = progress.masteredAt[questionId];
    if (rawDate == null || rawDate.isEmpty) {
      return false;
    }
    final masteredDate = _parseDateUtc(rawDate);
    if (masteredDate == null) {
      return false;
    }
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final elapsedDays = todayUtc.difference(masteredDate).inDays;
    final streak = progress.masteredStreak[questionId] ?? 0;
    final intervalIndex = streak.clamp(0, spacedIntervalsDays.length - 1);
    return elapsedDays >= spacedIntervalsDays[intervalIndex];
  }

  static Set<String> dueReviewQuestionIds(UserProgress progress, DateTime now) {
    final due = <String>{};
    for (final questionId in progress.masteredQuestionIds) {
      if (isDueForReview(progress, questionId, now)) {
        due.add(questionId);
      }
    }
    return due;
  }

  static UserProgress recordFlashcardAnswer(
    UserProgress current, {
    required String questionId,
    required bool isCorrect,
    required int xpEarned,
    required DateTime now,
  }) {
    final streakUpdated = updateDailyStreak(current, now);
    final addedXp = xpEarned > 0 ? xpEarned : 0;
    final todayStr = formatDate(DateTime(now.year, now.month, now.day));

    final dailyCardsCompleted = current.dailyGoalDate == todayStr
        ? current.dailyCardsCompleted + 1
        : 1;

    final mastered = Set<String>.of(streakUpdated.masteredQuestionIds);
    final missed = Map<String, int>.of(streakUpdated.missedQueue);
    final masteredAt = Map<String, String>.of(streakUpdated.masteredAt);
    final masteredStreak = Map<String, int>.of(streakUpdated.masteredStreak);

    if (!isCorrect) {
      missed[questionId] = 0;
      mastered.remove(questionId);
      masteredAt.remove(questionId);
      masteredStreak.remove(questionId);
    } else if (missed.containsKey(questionId)) {
      final newCount = (missed[questionId] ?? 0) + 1;
      if (newCount >= missedGraduationTarget) {
        missed.remove(questionId);
        mastered.add(questionId);
        masteredAt[questionId] = todayStr;
        final nextStep = (current.masteredStreak[questionId] ?? 0) + 1;
        masteredStreak[questionId] = nextStep.clamp(
          0,
          spacedIntervalsDays.length,
        );
      } else {
        missed[questionId] = newCount;
      }
    } else {
      mastered.add(questionId);
      masteredAt[questionId] = todayStr;
      final nextStep = (current.masteredStreak[questionId] ?? 0) + 1;
      masteredStreak[questionId] = nextStep.clamp(
        0,
        spacedIntervalsDays.length,
      );
    }

    return streakUpdated.copyWith(
      xp: streakUpdated.xp + addedXp,
      masteredQuestionIds: mastered,
      missedQueue: missed,
      masteredAt: masteredAt,
      masteredStreak: masteredStreak,
      dailyCardsCompleted: dailyCardsCompleted,
      dailyGoalDate: todayStr,
    );
  }

  static List<ExamQuestionItem> buildFlashcardDeck({
    required List<Question> pool,
    required UserProgress progress,
    TopicId? topic,
    Set<String>? onlyQuestionIds,
    int? limit,
    Random? random,
    DateTime? now,
    bool onlyMajorInfractions = false,
  }) {
    final rng = random ?? Random();
    final seenIds = <String>{};
    final missedBucket = <Question>[];
    final dueReviewBucket = <Question>[];
    final unseenBucket = <Question>[];
    final freshMasteredBucket = <Question>[];

    for (final question in pool) {
      if (topic != null && question.topic != topic) {
        continue;
      }
      if (onlyQuestionIds != null && !onlyQuestionIds.contains(question.id)) {
        continue;
      }
      if (onlyMajorInfractions && !question.isMajorInfraction) {
        continue;
      }
      if (!seenIds.add(question.id)) {
        continue;
      }

      if (progress.missedQueue.containsKey(question.id)) {
        missedBucket.add(question);
      } else if (progress.masteredQuestionIds.contains(question.id)) {
        if (now != null && isDueForReview(progress, question.id, now)) {
          dueReviewBucket.add(question);
        } else {
          freshMasteredBucket.add(question);
        }
      } else {
        unseenBucket.add(question);
      }
    }

    missedBucket.shuffle(rng);
    dueReviewBucket.shuffle(rng);
    unseenBucket.shuffle(rng);
    freshMasteredBucket.shuffle(rng);

    final ordered = <Question>[
      ...missedBucket,
      ...dueReviewBucket,
      ...unseenBucket,
      ...freshMasteredBucket,
    ];

    final targetCount = limit == null
        ? ordered.length
        : limit.clamp(0, ordered.length);

    return List<ExamQuestionItem>.unmodifiable(
      ordered.take(targetCount).map((question) {
        final shuffledChoices = List<Choice>.of(question.choices)..shuffle(rng);
        return ExamQuestionItem(
          question: question,
          shuffledChoices: List<Choice>.unmodifiable(shuffledChoices),
        );
      }),
    );
  }

  static String formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static String _formatDate(DateTime date) => formatDate(date);

  static DateTime? _parseDateUtc(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    final parsed = DateTime.utc(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }
}
