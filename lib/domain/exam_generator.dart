import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/models/question.dart';

@immutable
class ExamQuestionItem {
  const ExamQuestionItem({
    required this.question,
    required this.shuffledChoices,
  });

  final Question question;
  final List<Choice> shuffledChoices;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ExamQuestionItem &&
            other.question == question &&
            listEquals(other.shuffledChoices, shuffledChoices));
  }

  @override
  int get hashCode => Object.hash(question, Object.hashAll(shuffledChoices));
}

class ExamGenerator {
  ExamGenerator({Random? random}) : _random = random ?? Random();

  static const int examLength = 50;
  static const int minPerRegion = 2;
  static const int minMajorInfractions = 8;
  static const int maxMajorInfractions = 10;

  static const List<RegionCode> _regionalCodes = <RegionCode>[
    RegionCode.brussels,
    RegionCode.wallonia,
    RegionCode.flanders,
  ];

  final Random _random;

  List<ExamQuestionItem> generate(List<Question> pool) {
    final uniqueById = <String, Question>{};
    for (final question in pool) {
      uniqueById.putIfAbsent(question.id, () => question);
    }

    if (uniqueById.length < examLength) {
      throw ArgumentError(
        'ExamGenerator requires at least $examLength unique questions, '
        'but received ${uniqueById.length}.',
      );
    }

    final candidates = uniqueById.values.toList()..shuffle(_random);

    final poolTopicTotals = <TopicId, int>{};
    var totalPoolMajors = 0;
    for (final q in candidates) {
      poolTopicTotals[q.topic] = (poolTopicTotals[q.topic] ?? 0) + 1;
      if (q.isMajorInfraction) {
        totalPoolMajors++;
      }
    }
    final totalPoolNonMajors = candidates.length - totalPoolMajors;

    final minPossibleMajors = max(0, examLength - totalPoolNonMajors);
    final maxPossibleMajors = min(examLength, totalPoolMajors);

    final int lowMajor;
    final int highMajor;
    if (maxPossibleMajors < minMajorInfractions) {
      lowMajor = maxPossibleMajors;
      highMajor = maxPossibleMajors;
    } else if (minPossibleMajors > maxMajorInfractions) {
      lowMajor = minPossibleMajors;
      highMajor = minPossibleMajors;
    } else {
      lowMajor = max(minMajorInfractions, minPossibleMajors);
      highMajor = min(maxMajorInfractions, maxPossibleMajors);
    }

    var targetMajors = lowMajor + _random.nextInt(highMajor - lowMajor + 1);

    final selected = <Question>[];
    final selectedIds = <String>{};
    final selectedByTopic = <TopicId, int>{};
    final selectedByRegion = <RegionCode, int>{};
    var selectedMajors = 0;

    void addQuestion(Question q) {
      selected.add(q);
      selectedIds.add(q.id);
      selectedByTopic[q.topic] = (selectedByTopic[q.topic] ?? 0) + 1;
      selectedByRegion[q.region] = (selectedByRegion[q.region] ?? 0) + 1;
      if (q.isMajorInfraction) {
        selectedMajors++;
      }
    }

    bool fitsBudget(Question q, {required int majorCap}) {
      if (q.isMajorInfraction) {
        return selectedMajors < majorCap;
      }
      final selectedNonMajors = selected.length - selectedMajors;
      return selectedNonMajors < (examLength - lowMajor);
    }

    Question? firstWhereOrNull(bool Function(Question) predicate) {
      for (final q in candidates) {
        if (!selectedIds.contains(q.id) && predicate(q)) {
          return q;
        }
      }
      return null;
    }

    int unselectedNonMajorCount(bool Function(Question) filter) {
      var count = 0;
      for (final q in candidates) {
        if (!selectedIds.contains(q.id) && !q.isMajorInfraction && filter(q)) {
          count++;
        }
      }
      return count;
    }

    // Step 0: Any topic that has ONLY major questions in the pool claims its 1
    // mandatory slot upfront (preferring regional items) so regional minimums
    // cannot accidentally crowd out a major-only topic.
    final initialTopics = List<TopicId>.of(TopicId.values)..shuffle(_random);
    for (final topic in initialTopics) {
      if ((poolTopicTotals[topic] ?? 0) == 0) continue;
      final nonMajors = unselectedNonMajorCount((q) => q.topic == topic);
      if (nonMajors == 0 && selected.length < examLength) {
        final pick =
            firstWhereOrNull(
              (q) =>
                  q.topic == topic &&
                  q.region.isRegional &&
                  fitsBudget(q, majorCap: highMajor),
            ) ??
            firstWhereOrNull(
              (q) => q.topic == topic && fitsBudget(q, majorCap: highMajor),
            ) ??
            firstWhereOrNull((q) => q.topic == topic);
        if (pick != null) {
          addQuestion(pick);
          if (selectedMajors > targetMajors) {
            targetMajors = min(highMajor, selectedMajors);
          }
        }
      }
    }

    // Step 1: Satisfy regional minimums (>= 2 each for Brussels, Wallonia,
    // Flanders when available), processing regions with fewer non-major
    // alternatives first.
    final regionsOrder = List<RegionCode>.of(_regionalCodes)..shuffle(_random);
    regionsOrder.sort(
      (a, b) =>
          unselectedNonMajorCount((q) => q.region == a)
              .compareTo(unselectedNonMajorCount((q) => q.region == b)),
    );

    for (final region in regionsOrder) {
      while ((selectedByRegion[region] ?? 0) < minPerRegion &&
          selected.length < examLength) {
        final pick =
            firstWhereOrNull(
              (q) =>
                  q.region == region &&
                  (selectedByTopic[q.topic] ?? 0) == 0 &&
                  fitsBudget(q, majorCap: targetMajors),
            ) ??
            firstWhereOrNull(
              (q) =>
                  q.region == region && fitsBudget(q, majorCap: targetMajors),
            ) ??
            firstWhereOrNull(
              (q) => q.region == region && fitsBudget(q, majorCap: highMajor),
            ) ??
            firstWhereOrNull((q) => q.region == region);

        if (pick == null) {
          break;
        }
        addQuestion(pick);
        if (selectedMajors > targetMajors) {
          targetMajors = min(highMajor, selectedMajors);
        }
      }
    }

    // Step 2: Ensure all 8 topics present in pool have at least 1 question.
    final topicsOrder = List<TopicId>.of(TopicId.values)..shuffle(_random);
    topicsOrder.sort(
      (a, b) =>
          unselectedNonMajorCount((q) => q.topic == a)
              .compareTo(unselectedNonMajorCount((q) => q.topic == b)),
    );

    for (final topic in topicsOrder) {
      if ((selectedByTopic[topic] ?? 0) > 0 || selected.length >= examLength) {
        continue;
      }
      final pick =
          firstWhereOrNull(
            (q) => q.topic == topic && fitsBudget(q, majorCap: targetMajors),
          ) ??
          firstWhereOrNull(
            (q) => q.topic == topic && fitsBudget(q, majorCap: highMajor),
          ) ??
          firstWhereOrNull((q) => q.topic == topic);

      if (pick != null) {
        addQuestion(pick);
        if (selectedMajors > targetMajors) {
          targetMajors = min(highMajor, selectedMajors);
        }
      }
    }

    Question? pickBalanced({required bool isMajor}) {
      double? bestRatio;
      final bestTopics = <TopicId>[];

      for (final topic in TopicId.values) {
        final totalInPool = poolTopicTotals[topic] ?? 0;
        if (totalInPool == 0) continue;

        final hasCandidate = candidates.any(
          (q) =>
              !selectedIds.contains(q.id) &&
              q.topic == topic &&
              q.isMajorInfraction == isMajor,
        );
        if (!hasCandidate) continue;

        final ratio = (selectedByTopic[topic] ?? 0) / totalInPool;
        if (bestRatio == null || ratio < bestRatio - 1e-12) {
          bestRatio = ratio;
          bestTopics
            ..clear()
            ..add(topic);
        } else if ((ratio - bestRatio).abs() <= 1e-12) {
          bestTopics.add(topic);
        }
      }

      if (bestTopics.isEmpty) {
        return null;
      }

      final chosenTopic = bestTopics[_random.nextInt(bestTopics.length)];
      return firstWhereOrNull(
        (q) => q.topic == chosenTopic && q.isMajorInfraction == isMajor,
      );
    }

    // Step 3: Fill remaining major infraction slots up to targetMajors (8..10),
    // distributed proportionally across topics.
    while (selected.length < examLength && selectedMajors < targetMajors) {
      final nextMajor = pickBalanced(isMajor: true);
      if (nextMajor == null) {
        break;
      }
      addQuestion(nextMajor);
    }

    // Step 4: Fill remaining non-major slots proportionally across all topics.
    while (selected.length < examLength) {
      final nextNonMajor = pickBalanced(isMajor: false);
      if (nextNonMajor != null) {
        addQuestion(nextNonMajor);
        continue;
      }
      final fallback = pickBalanced(isMajor: true);
      if (fallback == null) {
        break;
      }
      addQuestion(fallback);
    }

    // Step 5: Shuffle final 50-question presentation order and each question's
    // 4 choices while preserving choice.id -> correctChoiceId.
    selected.shuffle(_random);

    return List<ExamQuestionItem>.unmodifiable(
      selected.map((question) {
        final shuffledChoices = List<Choice>.of(question.choices)
          ..shuffle(_random);
        return ExamQuestionItem(
          question: question,
          shuffledChoices: List<Choice>.unmodifiable(shuffledChoices),
        );
      }),
    );
  }
}
