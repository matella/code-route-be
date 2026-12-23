import 'package:flutter/foundation.dart';

import 'exam_models.dart';
import 'question.dart';

@immutable
class PlayerRank {
  const PlayerRank({
    required this.level,
    required this.minXp,
    required this.title,
  });

  final int level;
  final int minXp;
  final LocalizedText title;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PlayerRank &&
            other.level == level &&
            other.minXp == minXp &&
            other.title == title);
  }

  @override
  int get hashCode => Object.hash(level, minXp, title);
}

@immutable
class UserProgress {
  UserProgress({
    required this.xp,
    required this.dailyStreak,
    required this.bestStreak,
    this.lastStudiedDate,
    required Set<String> masteredQuestionIds,
    required Map<String, int> missedQueue,
    required List<ExamSummary> examHistory,
  }) : masteredQuestionIds = Set<String>.unmodifiable(masteredQuestionIds),
       missedQueue = Map<String, int>.unmodifiable(missedQueue),
       examHistory = List<ExamSummary>.unmodifiable(examHistory);

  factory UserProgress.initial() {
    return UserProgress(
      xp: 0,
      dailyStreak: 0,
      bestStreak: 0,
      lastStudiedDate: null,
      masteredQuestionIds: const <String>{},
      missedQueue: const <String, int>{},
      examHistory: const <ExamSummary>[],
    );
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final rawXp = json['xp'];
    final rawDailyStreak = json['dailyStreak'];
    final rawBestStreak = json['bestStreak'];
    final rawLastStudiedDate = json['lastStudiedDate'];
    final rawMastered = json['masteredQuestionIds'];
    final rawMissed = json['missedQueue'];
    final rawHistory = json['examHistory'];

    if ((rawXp != null && rawXp is! num) ||
        (rawDailyStreak != null && rawDailyStreak is! num) ||
        (rawBestStreak != null && rawBestStreak is! num) ||
        (rawLastStudiedDate != null && rawLastStudiedDate is! String) ||
        (rawMastered != null && rawMastered is! List) ||
        (rawMissed != null && rawMissed is! Map) ||
        (rawHistory != null && rawHistory is! List)) {
      throw const FormatException('Invalid UserProgress JSON field types.');
    }

    final mastered = <String>{};
    if (rawMastered is List) {
      for (final id in rawMastered) {
        if (id is! String) {
          throw const FormatException(
            'UserProgress.masteredQuestionIds items must be Strings.',
          );
        }
        mastered.add(id);
      }
    }

    final missed = <String, int>{};
    if (rawMissed is Map) {
      for (final entry in rawMissed.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is! String || value is! num) {
          throw const FormatException(
            'UserProgress.missedQueue entries must be String -> int.',
          );
        }
        missed[key] = value.toInt();
      }
    }

    final history = <ExamSummary>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is! Map) {
          throw const FormatException(
            'UserProgress.examHistory items must be Maps.',
          );
        }
        history.add(ExamSummary.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    return UserProgress(
      xp: (rawXp as num?)?.toInt() ?? 0,
      dailyStreak: (rawDailyStreak as num?)?.toInt() ?? 0,
      bestStreak: (rawBestStreak as num?)?.toInt() ?? 0,
      lastStudiedDate: rawLastStudiedDate as String?,
      masteredQuestionIds: mastered,
      missedQueue: missed,
      examHistory: history,
    );
  }

  final int xp;
  final int dailyStreak;
  final int bestStreak;
  final String? lastStudiedDate;
  final Set<String> masteredQuestionIds;
  final Map<String, int> missedQueue;
  final List<ExamSummary> examHistory;

  UserProgress copyWith({
    int? xp,
    int? dailyStreak,
    int? bestStreak,
    String? lastStudiedDate,
    bool clearLastStudiedDate = false,
    Set<String>? masteredQuestionIds,
    Map<String, int>? missedQueue,
    List<ExamSummary>? examHistory,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastStudiedDate: clearLastStudiedDate
          ? null
          : (lastStudiedDate ?? this.lastStudiedDate),
      masteredQuestionIds: masteredQuestionIds ?? this.masteredQuestionIds,
      missedQueue: missedQueue ?? this.missedQueue,
      examHistory: examHistory ?? this.examHistory,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'xp': xp,
      'dailyStreak': dailyStreak,
      'bestStreak': bestStreak,
      'lastStudiedDate': lastStudiedDate,
      'masteredQuestionIds': masteredQuestionIds.toList(growable: false),
      'missedQueue': missedQueue,
      'examHistory': examHistory
          .map((summary) => summary.toJson())
          .toList(growable: false),
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserProgress &&
            other.xp == xp &&
            other.dailyStreak == dailyStreak &&
            other.bestStreak == bestStreak &&
            other.lastStudiedDate == lastStudiedDate &&
            setEquals(other.masteredQuestionIds, masteredQuestionIds) &&
            mapEquals(other.missedQueue, missedQueue) &&
            listEquals(other.examHistory, examHistory));
  }

  @override
  int get hashCode => Object.hash(
    xp,
    dailyStreak,
    bestStreak,
    lastStudiedDate,
    Object.hashAllUnordered(masteredQuestionIds),
    Object.hashAllUnordered(
      missedQueue.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAll(examHistory),
  );
}
