import '../data/models/exam_models.dart';
import '../data/models/question.dart';

class ExamScorer {
  const ExamScorer._();

  static const int maxScore = 50;
  static const int passThreshold = 41;
  static const int standardPenalty = 1;
  static const int majorPenalty = 5;

  static ExamResult score(List<ExamAnswer> answers, {DateTime? completedAt}) {
    var correctCount = 0;
    var standardMistakeCount = 0;
    var majorInfractionCount = 0;
    var timeoutCount = 0;
    var totalPenalty = 0;

    final topicCorrect = <TopicId, int>{};
    final topicTotal = <TopicId, int>{};
    final regionCorrect = <RegionCode, int>{};
    final regionTotal = <RegionCode, int>{};

    for (final answer in answers) {
      final question = answer.question;
      final topic = question.topic;
      final region = question.region;

      topicTotal[topic] = (topicTotal[topic] ?? 0) + 1;
      regionTotal[region] = (regionTotal[region] ?? 0) + 1;

      if (answer.timedOut) {
        timeoutCount++;
      }

      if (answer.isCorrect) {
        correctCount++;
        topicCorrect[topic] = (topicCorrect[topic] ?? 0) + 1;
        regionCorrect[region] = (regionCorrect[region] ?? 0) + 1;
      } else {
        if (question.isMajorInfraction) {
          majorInfractionCount++;
          totalPenalty += majorPenalty;
        } else {
          standardMistakeCount++;
          totalPenalty += standardPenalty;
        }
      }
    }

    final finalScore = (maxScore - totalPenalty).clamp(0, maxScore);
    final passed = finalScore >= passThreshold;

    final byTopic = <TopicId, CategoryStat>{
      for (final entry in topicTotal.entries)
        entry.key: CategoryStat(
          correct: topicCorrect[entry.key] ?? 0,
          total: entry.value,
        ),
    };

    final byRegion = <RegionCode, CategoryStat>{
      for (final entry in regionTotal.entries)
        entry.key: CategoryStat(
          correct: regionCorrect[entry.key] ?? 0,
          total: entry.value,
        ),
    };

    return ExamResult(
      score: finalScore,
      passed: passed,
      correctCount: correctCount,
      standardMistakeCount: standardMistakeCount,
      majorInfractionCount: majorInfractionCount,
      timeoutCount: timeoutCount,
      answers: List<ExamAnswer>.unmodifiable(answers),
      byTopic: Map<TopicId, CategoryStat>.unmodifiable(byTopic),
      byRegion: Map<RegionCode, CategoryStat>.unmodifiable(byRegion),
      completedAt: completedAt ?? DateTime.now(),
    );
  }
}
