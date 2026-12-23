import 'package:flutter/foundation.dart';

import '../data/models/question.dart';
import '../data/models/user_progress.dart';
import 'flashcard_engine.dart';

@immutable
class ExamReadiness {
  const ExamReadiness({
    required this.score,
    required this.isReady,
    required this.recentPasses,
    required this.recentTotal,
    required this.overallMastery,
    required this.majorMissedCount,
    required this.weakestTopic,
    required this.weakestTopicMastery,
    required this.dueReviewCount,
    required this.dailyCardsToday,
    required this.dailyGoalTarget,
  });

  final double score;
  final bool isReady;
  final int recentPasses;
  final int recentTotal;
  final double overallMastery;
  final int majorMissedCount;
  final TopicId? weakestTopic;
  final double weakestTopicMastery;
  final int dueReviewCount;
  final int dailyCardsToday;
  final int dailyGoalTarget;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ExamReadiness &&
            other.score == score &&
            other.isReady == isReady &&
            other.recentPasses == recentPasses &&
            other.recentTotal == recentTotal &&
            other.overallMastery == overallMastery &&
            other.majorMissedCount == majorMissedCount &&
            other.weakestTopic == weakestTopic &&
            other.weakestTopicMastery == weakestTopicMastery &&
            other.dueReviewCount == dueReviewCount &&
            other.dailyCardsToday == dailyCardsToday &&
            other.dailyGoalTarget == dailyGoalTarget);
  }

  @override
  int get hashCode => Object.hash(
    score,
    isReady,
    recentPasses,
    recentTotal,
    overallMastery,
    majorMissedCount,
    weakestTopic,
    weakestTopicMastery,
    dueReviewCount,
    dailyCardsToday,
    dailyGoalTarget,
  );
}

class ReadinessCalculator {
  const ReadinessCalculator._();

  static ExamReadiness compute({
    required UserProgress progress,
    required List<Question> questions,
    required DateTime now,
  }) {
    final poolIds = <String>{};
    final majorIds = <String>{};
    final topicTotals = <TopicId, int>{};
    final topicMastered = <TopicId, int>{};
    var masteredInPool = 0;

    for (final question in questions) {
      if (!poolIds.add(question.id)) {
        continue;
      }
      topicTotals[question.topic] = (topicTotals[question.topic] ?? 0) + 1;
      if (question.isMajorInfraction) {
        majorIds.add(question.id);
      }
      if (progress.masteredQuestionIds.contains(question.id)) {
        masteredInPool++;
        topicMastered[question.topic] =
            (topicMastered[question.topic] ?? 0) + 1;
      }
    }

    final total = poolIds.length;
    final overallMastery = total == 0 ? 0.0 : masteredInPool / total;

    final recentExams = progress.examHistory.take(3).toList(growable: false);
    final recentTotal = recentExams.length;
    final recentPasses = recentExams.where((exam) => exam.passed).length;

    TopicId? weakestTopic;
    var weakestTopicMastery = 0.0;
    for (final topic in TopicId.values) {
      final topicTotal = topicTotals[topic] ?? 0;
      if (topicTotal == 0) {
        continue;
      }
      final mastery = (topicMastered[topic] ?? 0) / topicTotal;
      if (weakestTopic == null || mastery < weakestTopicMastery) {
        weakestTopic = topic;
        weakestTopicMastery = mastery;
      }
    }

    final majorMissedCount = progress.missedQueue.keys
        .where(majorIds.contains)
        .length;

    final score =
        (0.45 * overallMastery +
                0.40 * (recentPasses / 3.0) +
                0.15 * (1.0 - (majorMissedCount.clamp(0, 5) / 5.0)))
            .clamp(0.0, 1.0);

    final isReady =
        recentPasses >= 2 && overallMastery >= 0.70 && majorMissedCount <= 2;

    final todayStr = FlashcardEngine.formatDate(
      DateTime(now.year, now.month, now.day),
    );
    final dailyCardsToday = progress.dailyGoalDate == todayStr
        ? progress.dailyCardsCompleted
        : 0;

    final dueReviewCount = FlashcardEngine.dueReviewQuestionIds(
      progress,
      now,
    ).where(poolIds.contains).length;

    return ExamReadiness(
      score: score,
      isReady: isReady,
      recentPasses: recentPasses,
      recentTotal: recentTotal,
      overallMastery: overallMastery,
      majorMissedCount: majorMissedCount,
      weakestTopic: weakestTopic,
      weakestTopicMastery: weakestTopicMastery,
      dueReviewCount: dueReviewCount,
      dailyCardsToday: dailyCardsToday,
      dailyGoalTarget: progress.dailyGoalTarget,
    );
  }
}
