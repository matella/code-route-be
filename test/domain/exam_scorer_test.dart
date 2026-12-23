import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/domain/exam_scorer.dart';
import 'package:flutter_test/flutter_test.dart';

Choice _choice(String id) => Choice(
  id: id,
  text: LocalizedText(fr: 'Choix $id', nl: 'Keuze $id'),
);

final List<Choice> _defaultChoices = <Choice>[
  _choice('a'),
  _choice('b'),
  _choice('c'),
  _choice('d'),
];

Question _makeQuestion({
  required String id,
  TopicId topic = TopicId.speedRegions,
  RegionCode region = RegionCode.all,
  bool isMajor = false,
  String correctChoiceId = 'b',
}) {
  return Question(
    id: id,
    topic: topic,
    region: region,
    isMajorInfraction: isMajor,
    prompt: LocalizedText(fr: 'Question $id ?', nl: 'Vraag $id?'),
    choices: _defaultChoices,
    correctChoiceId: correctChoiceId,
    explanation: LocalizedText(fr: 'Explication $id', nl: 'Uitleg $id'),
  );
}

ExamAnswer _correctAnswer(
  int index, {
  TopicId topic = TopicId.speedRegions,
  RegionCode region = RegionCode.all,
  bool isMajor = false,
}) {
  final q = _makeQuestion(
    id: 'q_$index',
    topic: topic,
    region: region,
    isMajor: isMajor,
  );
  return ExamAnswer(
    question: q,
    presentedChoices: _defaultChoices,
    selectedChoiceId: q.correctChoiceId,
  );
}

ExamAnswer _wrongAnswer(
  int index, {
  TopicId topic = TopicId.speedRegions,
  RegionCode region = RegionCode.all,
  bool isMajor = false,
  bool timedOut = false,
  String? selectedChoiceId = 'a',
}) {
  final q = _makeQuestion(
    id: 'q_$index',
    topic: topic,
    region: region,
    isMajor: isMajor,
  );
  return ExamAnswer(
    question: q,
    presentedChoices: _defaultChoices,
    selectedChoiceId: selectedChoiceId,
    timedOut: timedOut,
  );
}

void main() {
  group('ExamScorer', () {
    test('exposes official Belgian Category B scoring constants', () {
      expect(ExamScorer.maxScore, 50);
      expect(ExamScorer.passThreshold, 41);
      expect(ExamScorer.standardPenalty, 1);
      expect(ExamScorer.majorPenalty, 5);
    });

    test('scores 50 correct answers as 50/50 and passed true', () {
      final completedAt = DateTime.utc(2026, 12, 23, 12, 0);
      final answers = List<ExamAnswer>.generate(
        50,
        (i) => _correctAnswer(i, isMajor: i < 9),
      );

      final result = ExamScorer.score(answers, completedAt: completedAt);

      expect(result.score, 50);
      expect(result.passed, isTrue);
      expect(result.correctCount, 50);
      expect(result.standardMistakeCount, 0);
      expect(result.majorInfractionCount, 0);
      expect(result.timeoutCount, 0);
      expect(result.completedAt, completedAt);
      expect(result.answers, hasLength(50));
    });

    test('scores 1 major + 4 standard errors as 41/50 and passed true', () {
      final answers = <ExamAnswer>[
        _wrongAnswer(0, isMajor: true),
        for (var i = 1; i <= 4; i++) _wrongAnswer(i, isMajor: false),
        for (var i = 5; i < 50; i++) _correctAnswer(i),
      ];

      final result = ExamScorer.score(answers);

      expect(result.score, 41);
      expect(result.passed, isTrue);
      expect(result.correctCount, 45);
      expect(result.majorInfractionCount, 1);
      expect(result.standardMistakeCount, 4);
      expect(result.timeoutCount, 0);
    });

    test(
      'fails with 40/50 when 2 major infractions occur even with 48 correct',
      () {
        final answers = <ExamAnswer>[
          _wrongAnswer(0, isMajor: true),
          _wrongAnswer(1, isMajor: true),
          for (var i = 2; i < 50; i++) _correctAnswer(i),
        ];

        final result = ExamScorer.score(answers);

        expect(result.score, 40);
        expect(result.passed, isFalse);
        expect(result.correctCount, 48);
        expect(result.majorInfractionCount, 2);
        expect(result.standardMistakeCount, 0);
        expect(result.timeoutCount, 0);
      },
    );

    test('timeout on major infraction deducts 5 and increments both timeoutCount and majorInfractionCount', () {
      final answers = <ExamAnswer>[
        _wrongAnswer(0, isMajor: true, timedOut: true, selectedChoiceId: null),
        // Even if a choice ID was present when timedOut is true, it is still a timeout penalty.
        _wrongAnswer(1, isMajor: false, timedOut: true, selectedChoiceId: 'b'),
        // Unanswered without timedOut flag counts as mistake without incrementing timeoutCount.
        _wrongAnswer(
          2,
          isMajor: false,
          timedOut: false,
          selectedChoiceId: null,
        ),
        for (var i = 3; i < 50; i++) _correctAnswer(i),
      ];

      final result = ExamScorer.score(answers);

      expect(result.score, 43); // 50 - 5 - 1 - 1
      expect(result.passed, isTrue);
      expect(result.correctCount, 47);
      expect(result.majorInfractionCount, 1);
      expect(result.standardMistakeCount, 2);
      expect(result.timeoutCount, 2);
    });

    test('clamps score to 0 on 12 major infractions (-60 penalty)', () {
      final answers = <ExamAnswer>[
        for (var i = 0; i < 12; i++) _wrongAnswer(i, isMajor: true),
        for (var i = 12; i < 50; i++) _correctAnswer(i),
      ];

      final result = ExamScorer.score(answers);

      expect(result.score, 0);
      expect(result.passed, isFalse);
      expect(result.correctCount, 38);
      expect(result.majorInfractionCount, 12);
      expect(result.standardMistakeCount, 0);
    });

    test(
      'computes accurate byTopic and byRegion stats for present categories',
      () {
        final answers = <ExamAnswer>[
          _correctAnswer(
            0,
            topic: TopicId.speedRegions,
            region: RegionCode.brussels,
          ),
          _wrongAnswer(
            1,
            topic: TopicId.speedRegions,
            region: RegionCode.flanders,
          ),
          _correctAnswer(
            2,
            topic: TopicId.speedRegions,
            region: RegionCode.flanders,
          ),
          _correctAnswer(3, topic: TopicId.priority, region: RegionCode.all),
          _wrongAnswer(
            4,
            topic: TopicId.safetyInfractions,
            region: RegionCode.wallonia,
            isMajor: true,
          ),
        ];

        final result = ExamScorer.score(answers);

        expect(
          result.byTopic.keys,
          unorderedEquals(<TopicId>[
            TopicId.speedRegions,
            TopicId.priority,
            TopicId.safetyInfractions,
          ]),
        );
        expect(
          result.byTopic[TopicId.speedRegions],
          const CategoryStat(correct: 2, total: 3),
        );
        expect(
          result.byTopic[TopicId.priority],
          const CategoryStat(correct: 1, total: 1),
        );
        expect(
          result.byTopic[TopicId.safetyInfractions],
          const CategoryStat(correct: 0, total: 1),
        );

        expect(
          result.byRegion.keys,
          unorderedEquals(<RegionCode>[
            RegionCode.brussels,
            RegionCode.flanders,
            RegionCode.all,
            RegionCode.wallonia,
          ]),
        );
        expect(
          result.byRegion[RegionCode.brussels],
          const CategoryStat(correct: 1, total: 1),
        );
        expect(
          result.byRegion[RegionCode.flanders],
          const CategoryStat(correct: 1, total: 2),
        );
        expect(
          result.byRegion[RegionCode.all],
          const CategoryStat(correct: 1, total: 1),
        );
        expect(
          result.byRegion[RegionCode.wallonia],
          const CategoryStat(correct: 0, total: 1),
        );
      },
    );
  });
}
