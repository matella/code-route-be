import 'package:flutter/foundation.dart';

import 'question.dart';

@immutable
class ExamAnswer {
  const ExamAnswer({
    required this.question,
    required this.presentedChoices,
    this.selectedChoiceId,
    this.timedOut = false,
  });

  final Question question;
  final List<Choice> presentedChoices;
  final String? selectedChoiceId;
  final bool timedOut;

  bool get isCorrect =>
      !timedOut &&
      selectedChoiceId != null &&
      selectedChoiceId == question.correctChoiceId;
}

@immutable
class CategoryStat {
  const CategoryStat({required this.correct, required this.total});

  final int correct;
  final int total;

  double get accuracy => total == 0 ? 0.0 : correct / total;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CategoryStat &&
            other.correct == correct &&
            other.total == total);
  }

  @override
  int get hashCode => Object.hash(correct, total);
}

@immutable
class ExamResult {
  const ExamResult({
    required this.score,
    required this.passed,
    required this.correctCount,
    required this.standardMistakeCount,
    required this.majorInfractionCount,
    required this.timeoutCount,
    required this.answers,
    required this.byTopic,
    required this.byRegion,
    required this.completedAt,
  });

  final int score;
  final bool passed;
  final int correctCount;
  final int standardMistakeCount;
  final int majorInfractionCount;
  final int timeoutCount;
  final List<ExamAnswer> answers;
  final Map<TopicId, CategoryStat> byTopic;
  final Map<RegionCode, CategoryStat> byRegion;
  final DateTime completedAt;

  ExamSummary toSummary() {
    return ExamSummary(
      completedAt: completedAt,
      score: score,
      passed: passed,
      majorInfractionCount: majorInfractionCount,
      standardMistakeCount: standardMistakeCount,
    );
  }
}

@immutable
class ExamSummary {
  const ExamSummary({
    required this.completedAt,
    required this.score,
    required this.passed,
    required this.majorInfractionCount,
    required this.standardMistakeCount,
  });

  factory ExamSummary.fromJson(Map<String, dynamic> json) {
    final rawDate = json['completedAt'];
    final rawScore = json['score'];
    final rawPassed = json['passed'];
    final rawMajor = json['majorInfractionCount'];
    final rawStandard = json['standardMistakeCount'];

    if (rawDate is! String ||
        rawScore is! num ||
        rawPassed is! bool ||
        rawMajor is! num ||
        rawStandard is! num) {
      throw const FormatException('Invalid ExamSummary JSON payload.');
    }

    return ExamSummary(
      completedAt: DateTime.parse(rawDate),
      score: rawScore.toInt(),
      passed: rawPassed,
      majorInfractionCount: rawMajor.toInt(),
      standardMistakeCount: rawStandard.toInt(),
    );
  }

  final DateTime completedAt;
  final int score;
  final bool passed;
  final int majorInfractionCount;
  final int standardMistakeCount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'completedAt': completedAt.toIso8601String(),
      'score': score,
      'passed': passed,
      'majorInfractionCount': majorInfractionCount,
      'standardMistakeCount': standardMistakeCount,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ExamSummary &&
            other.completedAt == completedAt &&
            other.score == score &&
            other.passed == passed &&
            other.majorInfractionCount == majorInfractionCount &&
            other.standardMistakeCount == standardMistakeCount);
  }

  @override
  int get hashCode => Object.hash(
    completedAt,
    score,
    passed,
    majorInfractionCount,
    standardMistakeCount,
  );
}
