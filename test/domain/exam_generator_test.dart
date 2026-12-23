import 'dart:math';

import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/domain/exam_generator.dart';
import 'package:flutter_test/flutter_test.dart';

List<Choice> _makeChoices(String questionId) => <Choice>[
  Choice(
    id: 'a',
    text: LocalizedText(fr: '$questionId-A', nl: '$questionId-A'),
  ),
  Choice(
    id: 'b',
    text: LocalizedText(fr: '$questionId-B', nl: '$questionId-B'),
  ),
  Choice(
    id: 'c',
    text: LocalizedText(fr: '$questionId-C', nl: '$questionId-C'),
  ),
  Choice(
    id: 'd',
    text: LocalizedText(fr: '$questionId-D', nl: '$questionId-D'),
  ),
];

/// Builds a realistic 160-question synthetic pool (20 per topic across all 8
/// topics, including regional questions for Brussels, Wallonia, and Flanders,
/// and 32 major infractions).
List<Question> _buildSyntheticPool({bool allRegionalAreMajor = false}) {
  const choiceIds = <String>['a', 'b', 'c', 'd'];
  final pool = <Question>[];

  for (var t = 0; t < TopicId.values.length; t++) {
    final topic = TopicId.values[t];
    for (var i = 0; i < 20; i++) {
      final index = t * 20 + i;
      final id = '${topic.jsonKey}_$i';
      final RegionCode region;
      if (i == 0 || (i == 1 && t < 4)) {
        region = RegionCode.brussels;
      } else if (i == 2 || (i == 3 && t < 4)) {
        region = RegionCode.wallonia;
      } else if (i == 4 || (i == 5 && t < 4)) {
        region = RegionCode.flanders;
      } else {
        region = RegionCode.all;
      }

      final isMajor = allRegionalAreMajor
          ? (region.isRegional || i == 6)
          : (i < 4);

      pool.add(
        Question(
          id: id,
          topic: topic,
          region: region,
          isMajorInfraction: isMajor,
          prompt: LocalizedText(fr: 'Q $id ?', nl: 'V $id?'),
          choices: _makeChoices(id),
          correctChoiceId: choiceIds[index % choiceIds.length],
          explanation: LocalizedText(fr: 'Exp $id', nl: 'Uitleg $id'),
        ),
      );
    }
  }
  return pool;
}

void main() {
  group('ExamGenerator', () {
    test('exposes official exam blueprint constants', () {
      expect(ExamGenerator.examLength, 50);
      expect(ExamGenerator.minPerRegion, 2);
      expect(ExamGenerator.minMajorInfractions, 8);
      expect(ExamGenerator.maxMajorInfractions, 10);
    });

    test('generates 50 unique questions across 20 seeds satisfying topic, regional, major-infraction, and choice-shuffle invariants', () {
      final pool = _buildSyntheticPool();
      expect(pool, hasLength(160));

      List<String>? firstSeedOrder;
      var sawDifferentExamOrdering = false;

      for (var seed = 0; seed < 20; seed++) {
        final generator = ExamGenerator(random: Random(seed));
        final exam = generator.generate(pool);

        expect(exam, hasLength(50), reason: 'seed $seed length');

        final ids = exam.map((item) => item.question.id).toList();
        expect(ids.toSet(), hasLength(50), reason: 'seed $seed unique IDs');

        if (firstSeedOrder == null) {
          firstSeedOrder = ids;
        } else if (ids.join(',') != firstSeedOrder.join(',')) {
          sawDifferentExamOrdering = true;
        }

        final topicCounts = <TopicId, int>{};
        final regionCounts = <RegionCode, int>{};
        var majorCount = 0;
        var reorderedChoicesCount = 0;

        for (final item in exam) {
          final q = item.question;
          topicCounts[q.topic] = (topicCounts[q.topic] ?? 0) + 1;
          regionCounts[q.region] = (regionCounts[q.region] ?? 0) + 1;
          if (q.isMajorInfraction) {
            majorCount++;
          }

          expect(item.shuffledChoices, hasLength(4));
          final presentedIds = item.shuffledChoices
              .map((c) => c.id)
              .toList(growable: false);
          expect(
            presentedIds,
            unorderedEquals(const <String>['a', 'b', 'c', 'd']),
          );
          if (presentedIds.join() != 'abcd') {
            reorderedChoicesCount++;
          }

          final originalCorrect = q.choices.singleWhere(
            (c) => c.id == q.correctChoiceId,
          );
          final presentedCorrect = item.shuffledChoices.singleWhere(
            (c) => c.id == q.correctChoiceId,
          );
          expect(presentedCorrect, equals(originalCorrect));
        }

        for (final topic in TopicId.values) {
          final count = topicCounts[topic] ?? 0;
          expect(
            count,
            greaterThanOrEqualTo(1),
            reason: 'seed $seed missing topic $topic',
          );
          // Balanced distribution across 8 equal-sized topics (50 / 8 = 6.25).
          expect(
            count,
            inInclusiveRange(4, 9),
            reason: 'seed $seed unbalanced topic $topic ($count)',
          );
        }

        expect(
          regionCounts[RegionCode.brussels] ?? 0,
          greaterThanOrEqualTo(2),
          reason: 'seed $seed brussels minimum',
        );
        expect(
          regionCounts[RegionCode.wallonia] ?? 0,
          greaterThanOrEqualTo(2),
          reason: 'seed $seed wallonia minimum',
        );
        expect(
          regionCounts[RegionCode.flanders] ?? 0,
          greaterThanOrEqualTo(2),
          reason: 'seed $seed flanders minimum',
        );

        expect(
          majorCount,
          inInclusiveRange(8, 10),
          reason: 'seed $seed major infraction count ($majorCount)',
        );
        expect(
          reorderedChoicesCount,
          greaterThan(30),
          reason: 'seed $seed choices should be shuffled',
        );
      }

      expect(sawDifferentExamOrdering, isTrue);
    });

    test('keeps major infractions within 8..10 even when all regional questions are major infractions', () {
      final pool = _buildSyntheticPool(allRegionalAreMajor: true);

      for (var seed = 0; seed < 10; seed++) {
        final exam = ExamGenerator(random: Random(seed + 100)).generate(pool);
        final majorCount = exam
            .where((item) => item.question.isMajorInfraction)
            .length;

        expect(exam, hasLength(50));
        expect(majorCount, inInclusiveRange(8, 10));
        for (final topic in TopicId.values) {
          expect(exam.any((item) => item.question.topic == topic), isTrue);
        }
        for (final region in const <RegionCode>[
          RegionCode.brussels,
          RegionCode.wallonia,
          RegionCode.flanders,
        ]) {
          expect(
            exam.where((item) => item.question.region == region).length,
            greaterThanOrEqualTo(2),
          );
        }
      }
    });

    test('throws ArgumentError if pool has fewer than 50 unique questions', () {
      final pool = _buildSyntheticPool();
      final tooSmall = pool.take(49).toList();
      expect(
        () => ExamGenerator(random: Random(1)).generate(tooSmall),
        throwsArgumentError,
      );

      final duplicatesOnly49Unique = <Question>[
        ...tooSmall,
        ...tooSmall.take(15),
      ];
      expect(duplicatesOnly49Unique, hasLength(64));
      expect(
        () => ExamGenerator(random: Random(1)).generate(duplicatesOnly49Unique),
        throwsArgumentError,
      );
    });
  });
}
