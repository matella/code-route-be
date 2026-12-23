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
    Set<String> bookmarkedQuestionIds = const <String>{},
    Map<String, String> masteredAt = const <String, String>{},
    Map<String, int> masteredStreak = const <String, int>{},
    this.dailyCardsCompleted = 0,
    this.dailyGoalDate,
    int dailyGoalTarget = 15,
  }) : masteredQuestionIds = Set<String>.unmodifiable(masteredQuestionIds),
       missedQueue = Map<String, int>.unmodifiable(missedQueue),
       examHistory = List<ExamSummary>.unmodifiable(examHistory),
       bookmarkedQuestionIds = Set<String>.unmodifiable(bookmarkedQuestionIds),
       masteredAt = Map<String, String>.unmodifiable(masteredAt),
       masteredStreak = Map<String, int>.unmodifiable(masteredStreak),
       dailyGoalTarget = dailyGoalTarget.clamp(5, 100);

  factory UserProgress.initial() {
    return UserProgress(
      xp: 0,
      dailyStreak: 0,
      bestStreak: 0,
      lastStudiedDate: null,
      masteredQuestionIds: const <String>{},
      missedQueue: const <String, int>{},
      examHistory: const <ExamSummary>[],
      bookmarkedQuestionIds: const <String>{},
      masteredAt: const <String, String>{},
      masteredStreak: const <String, int>{},
      dailyCardsCompleted: 0,
      dailyGoalDate: null,
      dailyGoalTarget: 15,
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
    final rawBookmarked = json['bookmarkedQuestionIds'];
    final rawMasteredAt = json['masteredAt'];
    final rawMasteredStreak = json['masteredStreak'];
    final rawDailyCardsCompleted = json['dailyCardsCompleted'];
    final rawDailyGoalDate = json['dailyGoalDate'];
    final rawDailyGoalTarget = json['dailyGoalTarget'];

    if ((rawXp != null && rawXp is! num) ||
        (rawDailyStreak != null && rawDailyStreak is! num) ||
        (rawBestStreak != null && rawBestStreak is! num) ||
        (rawLastStudiedDate != null && rawLastStudiedDate is! String) ||
        (rawMastered != null && rawMastered is! List) ||
        (rawMissed != null && rawMissed is! Map) ||
        (rawHistory != null && rawHistory is! List) ||
        (rawBookmarked != null && rawBookmarked is! List) ||
        (rawMasteredAt != null && rawMasteredAt is! Map) ||
        (rawMasteredStreak != null && rawMasteredStreak is! Map) ||
        (rawDailyCardsCompleted != null && rawDailyCardsCompleted is! num) ||
        (rawDailyGoalDate != null && rawDailyGoalDate is! String) ||
        (rawDailyGoalTarget != null && rawDailyGoalTarget is! num)) {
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

    final bookmarked = <String>{};
    if (rawBookmarked is List) {
      for (final id in rawBookmarked) {
        if (id is! String) {
          throw const FormatException(
            'UserProgress.bookmarkedQuestionIds items must be Strings.',
          );
        }
        bookmarked.add(id);
      }
    }

    final parsedMasteredAt = <String, String>{};
    if (rawMasteredAt is Map) {
      for (final entry in rawMasteredAt.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is! String || value is! String) {
          throw const FormatException(
            'UserProgress.masteredAt entries must be String -> String.',
          );
        }
        parsedMasteredAt[key] = value;
      }
    }

    final parsedMasteredStreak = <String, int>{};
    if (rawMasteredStreak is Map) {
      for (final entry in rawMasteredStreak.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is! String || value is! num) {
          throw const FormatException(
            'UserProgress.masteredStreak entries must be String -> int.',
          );
        }
        parsedMasteredStreak[key] = value.toInt();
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
      bookmarkedQuestionIds: bookmarked,
      masteredAt: parsedMasteredAt,
      masteredStreak: parsedMasteredStreak,
      dailyCardsCompleted: (rawDailyCardsCompleted as num?)?.toInt() ?? 0,
      dailyGoalDate: rawDailyGoalDate as String?,
      dailyGoalTarget: ((rawDailyGoalTarget as num?)?.toInt() ?? 15).clamp(
        5,
        100,
      ),
    );
  }

  final int xp;
  final int dailyStreak;
  final int bestStreak;
  final String? lastStudiedDate;
  final Set<String> masteredQuestionIds;
  final Map<String, int> missedQueue;
  final List<ExamSummary> examHistory;
  final Set<String> bookmarkedQuestionIds;
  final Map<String, String> masteredAt;
  final Map<String, int> masteredStreak;
  final int dailyCardsCompleted;
  final String? dailyGoalDate;
  final int dailyGoalTarget;

  UserProgress copyWith({
    int? xp,
    int? dailyStreak,
    int? bestStreak,
    String? lastStudiedDate,
    bool clearLastStudiedDate = false,
    Set<String>? masteredQuestionIds,
    Map<String, int>? missedQueue,
    List<ExamSummary>? examHistory,
    Set<String>? bookmarkedQuestionIds,
    Map<String, String>? masteredAt,
    Map<String, int>? masteredStreak,
    int? dailyCardsCompleted,
    String? dailyGoalDate,
    bool clearDailyGoalDate = false,
    int? dailyGoalTarget,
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
      bookmarkedQuestionIds:
          bookmarkedQuestionIds ?? this.bookmarkedQuestionIds,
      masteredAt: masteredAt ?? this.masteredAt,
      masteredStreak: masteredStreak ?? this.masteredStreak,
      dailyCardsCompleted: dailyCardsCompleted ?? this.dailyCardsCompleted,
      dailyGoalDate: clearDailyGoalDate
          ? null
          : (dailyGoalDate ?? this.dailyGoalDate),
      dailyGoalTarget: dailyGoalTarget ?? this.dailyGoalTarget,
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
      'bookmarkedQuestionIds': bookmarkedQuestionIds.toList(growable: false),
      'masteredAt': masteredAt,
      'masteredStreak': masteredStreak,
      'dailyCardsCompleted': dailyCardsCompleted,
      'dailyGoalDate': dailyGoalDate,
      'dailyGoalTarget': dailyGoalTarget,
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
            listEquals(other.examHistory, examHistory) &&
            setEquals(other.bookmarkedQuestionIds, bookmarkedQuestionIds) &&
            mapEquals(other.masteredAt, masteredAt) &&
            mapEquals(other.masteredStreak, masteredStreak) &&
            other.dailyCardsCompleted == dailyCardsCompleted &&
            other.dailyGoalDate == dailyGoalDate &&
            other.dailyGoalTarget == dailyGoalTarget);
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
    Object.hashAllUnordered(bookmarkedQuestionIds),
    Object.hashAllUnordered(
      masteredAt.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(
      masteredStreak.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    dailyCardsCompleted,
    dailyGoalDate,
    dailyGoalTarget,
  );
}
