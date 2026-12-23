import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/question_repository.dart';
import 'package:code_route_be/domain/exam_generator.dart';
import 'package:code_route_be/ui/widgets/road_sign_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingAssetBundle extends CachingAssetBundle {
  _CountingAssetBundle(this._delegate);

  final AssetBundle _delegate;
  int loadStringCalls = 0;

  @override
  Future<ByteData> load(String key) => _delegate.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    loadStringCalls++;
    return _delegate.loadString(key, cache: cache);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuestionRepository & Question Bank Validation', () {
    late QuestionRepository repository;
    late List<Question> questions;

    setUpAll(() async {
      repository = QuestionRepository();
      questions = await repository.loadAll();
    });

    test('declares all 8 topic JSON asset paths', () {
      expect(QuestionRepository.questionAssetPaths, const <String>[
        'assets/data/questions/speed_regions.json',
        'assets/data/questions/road_signs.json',
        'assets/data/questions/signals_agents.json',
        'assets/data/questions/priority.json',
        'assets/data/questions/parking.json',
        'assets/data/questions/maneuvers_motorway.json',
        'assets/data/questions/safety_infractions.json',
        'assets/data/questions/vehicle_docs.json',
      ]);
    });

    test('contains >= 164 unique questions covering all 8 topics (>= 12 each)', () {
      expect(questions.length, greaterThanOrEqualTo(164));

      final ids = <String>{};
      final byTopic = <TopicId, int>{};
      for (final q in questions) {
        expect(ids.add(q.id), isTrue, reason: 'Duplicate question id: ${q.id}');
        byTopic[q.topic] = (byTopic[q.topic] ?? 0) + 1;
      }

      for (final topic in TopicId.values) {
        expect(
          byTopic[topic] ?? 0,
          greaterThanOrEqualTo(12),
          reason: 'Topic ${topic.jsonKey} has too few questions',
        );
      }
    });

    test('each JSON file only contains questions matching its topic filename', () async {
      for (final path in QuestionRepository.questionAssetPaths) {
        final fileName = path.split('/').last.replaceAll('.json', '');
        final expectedTopic = TopicId.fromJson(fileName);
        final raw = await rootBundle.loadString(path);
        final decoded = jsonDecode(raw) as List<dynamic>;
        expect(decoded, isNotEmpty, reason: '$path should not be empty');
        for (final entry in decoded) {
          final q = Question.fromJson(Map<String, dynamic>.from(entry as Map));
          expect(
            q.topic,
            expectedTopic,
            reason: 'Question ${q.id} in $path has topic ${q.topic.jsonKey}',
          );
        }
      }
    });

    test('satisfies regional quotas (>= 8 per region) and explicit region naming in FR & NL prompts', () {
      final byRegion = <RegionCode, int>{};
      for (final q in questions) {
        byRegion[q.region] = (byRegion[q.region] ?? 0) + 1;

        final frLower = q.prompt.fr.toLowerCase();
        final nlLower = q.prompt.nl.toLowerCase();

        switch (q.region) {
          case RegionCode.brussels:
            expect(
              frLower.contains('bruxelles') || frLower.contains('bruxellois'),
              isTrue,
              reason: '${q.id} (brussels) FR prompt must mention Bruxelles: ${q.prompt.fr}',
            );
            expect(
              nlLower.contains('brussel'),
              isTrue,
              reason: '${q.id} (brussels) NL prompt must mention Brussel: ${q.prompt.nl}',
            );
          case RegionCode.wallonia:
            expect(
              frLower.contains('wallonie') || frLower.contains('wallon'),
              isTrue,
              reason: '${q.id} (wallonia) FR prompt must mention Wallonie: ${q.prompt.fr}',
            );
            expect(
              nlLower.contains('wallonië') || nlLower.contains('waals'),
              isTrue,
              reason: '${q.id} (wallonia) NL prompt must mention Wallonië: ${q.prompt.nl}',
            );
          case RegionCode.flanders:
            expect(
              frLower.contains('flandre') || frLower.contains('flamand'),
              isTrue,
              reason: '${q.id} (flanders) FR prompt must mention Flandre: ${q.prompt.fr}',
            );
            expect(
              nlLower.contains('vlaanderen') || nlLower.contains('vlaams'),
              isTrue,
              reason: '${q.id} (flanders) NL prompt must mention Vlaanderen: ${q.prompt.nl}',
            );
          case RegionCode.all:
            break;
        }
      }

      expect(byRegion[RegionCode.brussels] ?? 0, greaterThanOrEqualTo(8));
      expect(byRegion[RegionCode.wallonia] ?? 0, greaterThanOrEqualTo(8));
      expect(byRegion[RegionCode.flanders] ?? 0, greaterThanOrEqualTo(8));
    });

    test('maintains realistic major infraction ratio between 22% and 35%', () {
      final majorCount = questions.where((q) => q.isMajorInfraction).length;
      final ratio = majorCount / questions.length;
      expect(
        ratio,
        inInclusiveRange(0.22, 0.35),
        reason: 'Major infraction ratio was ${(ratio * 100).toStringAsFixed(1)}% ($majorCount/${questions.length})',
      );
    });

    test('validates schema, bilingual text quality, choices, and ruleRef for every question', () {
      const validChoiceIds = <String>{'a', 'b', 'c', 'd'};

      for (final q in questions) {
        expect(q.rulesetVersion, 'be-1975-2026', reason: '${q.id} rulesetVersion');
        expect(q.prompt.fr.trim(), isNotEmpty, reason: '${q.id} prompt.fr');
        expect(q.prompt.nl.trim(), isNotEmpty, reason: '${q.id} prompt.nl');
        expect(
          q.prompt.fr.trim(),
          isNot(equals(q.prompt.nl.trim())),
          reason: '${q.id} FR and NL prompts must differ',
        );

        expect(q.explanation.fr.trim(), isNotEmpty, reason: '${q.id} explanation.fr');
        expect(q.explanation.nl.trim(), isNotEmpty, reason: '${q.id} explanation.nl');
        expect(
          q.explanation.fr.trim(),
          isNot(equals(q.explanation.nl.trim())),
          reason: '${q.id} FR and NL explanations must differ',
        );

        expect(q.ruleRef, isNotNull, reason: '${q.id} ruleRef is null');
        expect(q.ruleRef!.trim(), isNotEmpty, reason: '${q.id} ruleRef is empty');

        expect(q.choices, hasLength(4), reason: '${q.id} must have 4 choices');
        expect(
          q.choices.map((c) => c.id).toSet(),
          equals(validChoiceIds),
          reason: '${q.id} choice IDs must be {a, b, c, d}',
        );
        expect(
          validChoiceIds.contains(q.correctChoiceId),
          isTrue,
          reason: '${q.id} invalid correctChoiceId: ${q.correctChoiceId}',
        );

        final frChoices = <String>{};
        final nlChoices = <String>{};
        for (final choice in q.choices) {
          final frText = choice.text.fr.trim();
          final nlText = choice.text.nl.trim();
          expect(frText, isNotEmpty, reason: '${q.id}.${choice.id} empty FR');
          expect(nlText, isNotEmpty, reason: '${q.id}.${choice.id} empty NL');
          expect(
            frChoices.add(frText),
            isTrue,
            reason: '${q.id} duplicate FR choice text: $frText',
          );
          expect(
            nlChoices.add(nlText),
            isTrue,
            reason: '${q.id} duplicate NL choice text: $nlText',
          );
        }
      }
    });

    test('all visual refs exist on disk, all 12 diagrams are used, and >= 3 sign_group visuals exist', () {
      final visualQuestions = questions.where((q) => q.visual != null).toList();
      expect(visualQuestions.length, greaterThanOrEqualTo(85));

      final referencedDiagrams = <String>{};
      var signGroupCount = 0;

      for (final q in visualQuestions) {
        final visual = q.visual!;
        if (visual.type == VisualType.signGroup) {
          signGroupCount++;
          expect(
            visual.refs.length,
            greaterThanOrEqualTo(2),
            reason: '${q.id} sign_group must contain at least 2 refs',
          );
        }
        for (final ref in visual.refs) {
          final assetPath = RoadSignView.assetPathFor(visual.type, ref);
          expect(
            File(assetPath).existsSync(),
            isTrue,
            reason: '${q.id} visual ref "$ref" missing file at $assetPath',
          );
          if (visual.type == VisualType.diagram) {
            referencedDiagrams.add(ref);
          }
        }
      }

      final diagramFiles = Directory('assets/diagrams')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.svg'))
          .map((f) => f.uri.pathSegments.last.replaceAll('.svg', ''))
          .toSet();

      expect(diagramFiles, hasLength(12));
      for (final diagram in diagramFiles) {
        expect(
          referencedDiagrams.contains(diagram),
          isTrue,
          reason: 'Diagram "$diagram" is never referenced by any question',
        );
      }

      expect(signGroupCount, greaterThanOrEqualTo(3));
    });

    test('ExamGenerator succeeds across 30 deterministic seeds with all quotas met', () {
      for (var seed = 0; seed < 30; seed++) {
        final exam = ExamGenerator(random: Random(seed)).generate(questions);
        expect(exam, hasLength(50), reason: 'Seed $seed length');

        final ids = exam.map((item) => item.question.id).toSet();
        expect(ids, hasLength(50), reason: 'Seed $seed duplicate question');

        final topics = exam.map((item) => item.question.topic).toSet();
        expect(
          topics,
          equals(TopicId.values.toSet()),
          reason: 'Seed $seed missing topics',
        );

        final brusselsCount = exam
            .where((item) => item.question.region == RegionCode.brussels)
            .length;
        final walloniaCount = exam
            .where((item) => item.question.region == RegionCode.wallonia)
            .length;
        final flandersCount = exam
            .where((item) => item.question.region == RegionCode.flanders)
            .length;
        final majorCount = exam
            .where((item) => item.question.isMajorInfraction)
            .length;

        expect(brusselsCount, greaterThanOrEqualTo(2), reason: 'Seed $seed brussels');
        expect(walloniaCount, greaterThanOrEqualTo(2), reason: 'Seed $seed wallonia');
        expect(flandersCount, greaterThanOrEqualTo(2), reason: 'Seed $seed flanders');
        expect(
          majorCount,
          inInclusiveRange(8, 10),
          reason: 'Seed $seed majorCount=$majorCount',
        );
      }
    });

    test('QuestionRepository.loadAll() caches immutable list across repeated calls', () async {
      final countingBundle = _CountingAssetBundle(rootBundle);
      final cachedRepo = QuestionRepository(bundle: countingBundle);

      final first = await cachedRepo.loadAll();
      final callsAfterFirst = countingBundle.loadStringCalls;
      final second = await cachedRepo.loadAll();

      expect(callsAfterFirst, QuestionRepository.questionAssetPaths.length);
      expect(countingBundle.loadStringCalls, callsAfterFirst);
      expect(identical(first, second), isTrue);
      expect(() => first.add(first.first), throwsUnsupportedError);
    });
  });
}
