import 'dart:convert';

import 'package:code_route_be/data/models/exam_models.dart';
import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/data/models/user_progress.dart';
import 'package:code_route_be/l10n/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Enums & LocalizedText', () {
    test('LocalizedText.of returns French, Dutch, and German', () {
      const text = LocalizedText(
        fr: 'Vitesse maximale autorisée',
        nl: 'Toegestane maximumsnelheid',
        de: 'Zulässige Höchstgeschwindigkeit',
      );

      expect(text.of(AppLocale.fr), 'Vitesse maximale autorisée');
      expect(text.of(AppLocale.nl), 'Toegestane maximumsnelheid');
      expect(text.of(AppLocale.de), 'Zulässige Höchstgeschwindigkeit');
      expect(LocalizedText.fromJson(text.toJson()), equals(text));
    });

    test('TopicId, RegionCode, and VisualType map snake_case JSON keys', () {
      const expectedTopics = <TopicId, String>{
        TopicId.speedRegions: 'speed_regions',
        TopicId.roadSigns: 'road_signs',
        TopicId.signalsAgents: 'signals_agents',
        TopicId.priority: 'priority',
        TopicId.parking: 'parking',
        TopicId.maneuversMotorway: 'maneuvers_motorway',
        TopicId.safetyInfractions: 'safety_infractions',
        TopicId.vehicleDocs: 'vehicle_docs',
      };

      for (final entry in expectedTopics.entries) {
        expect(entry.key.jsonKey, entry.value);
        expect(TopicId.fromJson(entry.value), entry.key);
      }
      expect(() => TopicId.fromJson('unknown_topic'), throwsFormatException);

      const expectedRegions = <RegionCode, String>{
        RegionCode.all: 'all',
        RegionCode.brussels: 'brussels',
        RegionCode.wallonia: 'wallonia',
        RegionCode.flanders: 'flanders',
      };
      for (final entry in expectedRegions.entries) {
        expect(entry.key.jsonKey, entry.value);
        expect(RegionCode.fromJson(entry.value), entry.key);
      }
      expect(() => RegionCode.fromJson('luxembourg'), throwsFormatException);

      expect(VisualType.sign.jsonKey, 'sign');
      expect(VisualType.signGroup.jsonKey, 'sign_group');
      expect(VisualType.diagram.jsonKey, 'diagram');
      expect(VisualType.fromJson('sign_group'), VisualType.signGroup);
      expect(() => VisualType.fromJson('photo'), throwsFormatException);
    });
  });

  group('Question.fromJson & toJson', () {
    test('parses single sign visual, defaults rulesetVersion to be-1975-2026, and parses 4 choices + ruleRef', () {
      final rawJson = <String, dynamic>{
        'id': 'spd_001',
        'topic': 'speed_regions',
        'region': 'flanders',
        'isMajorInfraction': false,
        'visual': <String, dynamic>{'type': 'sign', 'ref': 'F3a'},
        'question': <String, dynamic>{
          'fr': 'En Flandre, hors agglomération sur route ordinaire, quelle est la vitesse maximale ?',
          'nl': 'Wat is in Vlaanderen buiten de bebouwde kom op een gewone weg de maximumsnelheid?',
        },
        'choices': <Map<String, dynamic>>[
          {'id': 'a', 'fr': '50 km/h', 'nl': '50 km/u'},
          {'id': 'b', 'fr': '70 km/h', 'nl': '70 km/u'},
          {'id': 'c', 'fr': '90 km/h', 'nl': '90 km/u'},
          {'id': 'd', 'fr': '120 km/h', 'nl': '120 km/u'},
        ],
        'correctChoiceId': 'b',
        'explanation': <String, dynamic>{
          'fr': 'En Flandre, la limite par défaut hors agglomération est 70 km/h.',
          'nl': 'In Vlaanderen geldt buiten de bebouwde kom standaard 70 km/u.',
        },
        'ruleRef': 'Art. 11.2 (Vlaanderen)',
      };

      final question = Question.fromJson(rawJson);

      expect(question.id, 'spd_001');
      expect(question.rulesetVersion, 'be-1975-2026');
      expect(question.topic, TopicId.speedRegions);
      expect(question.region, RegionCode.flanders);
      expect(question.isMajorInfraction, isFalse);
      expect(question.visual, isNotNull);
      expect(question.visual!.type, VisualType.sign);
      expect(question.visual!.refs, ['F3a']);
      expect(question.visual!.caption, isNull);
      expect(question.choices, hasLength(4));
      expect(question.choices.map((c) => c.id), ['a', 'b', 'c', 'd']);
      expect(question.choices[1].text.of(AppLocale.fr), '70 km/h');
      expect(question.choices[1].text.of(AppLocale.nl), '70 km/u');
      expect(question.correctChoiceId, 'b');
      expect(question.ruleRef, 'Art. 11.2 (Vlaanderen)');
    });

    test('parses sign_group refs list, caption, prompt key alias, and round-trips via toJson', () {
      final rawJson = <String, dynamic>{
        'id': 'sgn_012',
        'rulesetVersion': 'be-1975-2026',
        'topic': 'road_signs',
        'region': 'all',
        'isMajorInfraction': true,
        'visual': <String, dynamic>{
          'type': 'sign_group',
          'refs': <String>['C1', 'M2'],
          'caption': <String, dynamic>{
            'fr': 'Sens interdit sauf cyclistes',
            'nl': 'Verboden richting uitgezonderd fietsers',
          },
        },
        'prompt': <String, dynamic>{
          'fr': 'Que signifie cette combinaison de signaux ?',
          'nl': 'Wat betekent deze combinatie van verkeersborden?',
        },
        'choices': <Map<String, dynamic>>[
          {
            'id': 'a',
            'text': {
              'fr': 'Accès interdit à tous',
              'nl': 'Verboden voor iedereen',
            },
          },
          {
            'id': 'b',
            'text': {
              'fr': 'Sens interdit sauf pour les cyclistes',
              'nl': 'Verboden richting behalve voor fietsers',
            },
          },
          {
            'id': 'c',
            'text': {
              'fr': 'Piste cyclable obligatoire',
              'nl': 'Verplicht fietspad',
            },
          },
          {
            'id': 'd',
            'text': {'fr': 'Rue cyclable', 'nl': 'Fietsstraat'},
          },
        ],
        'correctChoiceId': 'b',
        'explanation': <String, dynamic>{
          'fr': 'Le panneau additionnel M2 exempte les cyclistes du C1.',
          'nl': 'Het onderbord M2 stelt fietsers vrij van het verbodsbord C1.',
        },
        'ruleRef': 'Art. 68.3 — C1 + M2',
      };

      final question = Question.fromJson(rawJson);
      expect(question.visual!.type, VisualType.signGroup);
      expect(question.visual!.refs, ['C1', 'M2']);
      expect(
        question.visual!.caption!.of(AppLocale.nl),
        'Verboden richting uitgezonderd fietsers',
      );
      expect(question.isMajorInfraction, isTrue);

      final roundTripped = Question.fromJson(
        jsonDecode(jsonEncode(question.toJson())) as Map<String, dynamic>,
      );
      expect(roundTripped.id, question.id);
      expect(roundTripped.rulesetVersion, question.rulesetVersion);
      expect(roundTripped.topic, question.topic);
      expect(roundTripped.region, question.region);
      expect(roundTripped.isMajorInfraction, question.isMajorInfraction);
      expect(roundTripped.visual, equals(question.visual));
      expect(roundTripped.prompt, equals(question.prompt));
      expect(roundTripped.choices, equals(question.choices));
      expect(roundTripped.correctChoiceId, question.correctChoiceId);
      expect(roundTripped.explanation, equals(question.explanation));
      expect(roundTripped.ruleRef, question.ruleRef);
    });
  });

  group('ExamAnswer, CategoryStat, ExamResult & ExamSummary', () {
    test(
      'ExamAnswer.isCorrect handles right, wrong, unanswered, and timedOut',
      () {
        const choices = <Choice>[
          Choice(
            id: 'a',
            text: LocalizedText(fr: 'A', nl: 'A'),
          ),
          Choice(
            id: 'b',
            text: LocalizedText(fr: 'B', nl: 'B'),
          ),
          Choice(
            id: 'c',
            text: LocalizedText(fr: 'C', nl: 'C'),
          ),
          Choice(
            id: 'd',
            text: LocalizedText(fr: 'D', nl: 'D'),
          ),
        ];
        const question = Question(
          id: 'q1',
          topic: TopicId.priority,
          region: RegionCode.all,
          isMajorInfraction: true,
          prompt: LocalizedText(fr: 'Q?', nl: 'V?'),
          choices: choices,
          correctChoiceId: 'c',
          explanation: LocalizedText(fr: 'Exp', nl: 'Uitleg'),
        );

        const correct = ExamAnswer(
          question: question,
          presentedChoices: choices,
          selectedChoiceId: 'c',
        );
        const wrong = ExamAnswer(
          question: question,
          presentedChoices: choices,
          selectedChoiceId: 'a',
        );
        const timedOutEvenWithSelection = ExamAnswer(
          question: question,
          presentedChoices: choices,
          selectedChoiceId: 'c',
          timedOut: true,
        );

        expect(correct.isCorrect, isTrue);
        expect(wrong.isCorrect, isFalse);
        expect(timedOutEvenWithSelection.isCorrect, isFalse);

        expect(
          const CategoryStat(correct: 3, total: 4).accuracy,
          closeTo(0.75, 1e-9),
        );
        expect(const CategoryStat(correct: 0, total: 0).accuracy, 0.0);

        final timestamp = DateTime.utc(2026, 12, 23, 10, 0);
        final result = ExamResult(
          score: 45,
          passed: true,
          correctCount: 49,
          standardMistakeCount: 0,
          majorInfractionCount: 1,
          timeoutCount: 1,
          answers: const [correct, timedOutEvenWithSelection],
          byTopic: const {TopicId.priority: CategoryStat(correct: 1, total: 2)},
          byRegion: const {RegionCode.all: CategoryStat(correct: 1, total: 2)},
          completedAt: timestamp,
        );
        final summary = result.toSummary();
        expect(summary.score, 45);
        expect(summary.passed, isTrue);
        expect(summary.majorInfractionCount, 1);
        expect(summary.standardMistakeCount, 0);
        expect(ExamSummary.fromJson(summary.toJson()), equals(summary));
      },
    );
  });

  group('UserProgress & PlayerRank', () {
    test('UserProgress JSON round-trip preserves xp, streaks, mastered, missedQueue, examHistory', () {
      final completedAt = DateTime.utc(2026, 12, 23, 14, 30);
      final original = UserProgress.initial().copyWith(
        xp: 845,
        dailyStreak: 6,
        bestStreak: 9,
        lastStudiedDate: '2026-12-23',
        masteredQuestionIds: {'spd_001', 'pri_004', 'sgn_010'},
        missedQueue: {'saf_002': 0, 'par_007': 1},
        examHistory: [
          ExamSummary(
            completedAt: completedAt,
            score: 44,
            passed: true,
            majorInfractionCount: 1,
            standardMistakeCount: 1,
          ),
        ],
      );

      final encoded = jsonEncode(original.toJson());
      final decoded = UserProgress.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );

      expect(decoded.xp, 845);
      expect(decoded.dailyStreak, 6);
      expect(decoded.bestStreak, 9);
      expect(decoded.lastStudiedDate, '2026-12-23');
      expect(decoded.masteredQuestionIds, {'spd_001', 'pri_004', 'sgn_010'});
      expect(decoded.missedQueue, {'saf_002': 0, 'par_007': 1});
      expect(decoded.examHistory, hasLength(1));
      expect(decoded.examHistory.first.completedAt, completedAt);
      expect(decoded.examHistory.first.score, 44);
      expect(decoded.examHistory.first.passed, isTrue);
      expect(decoded.examHistory.first.majorInfractionCount, 1);
      expect(decoded.examHistory.first.standardMistakeCount, 1);
      expect(decoded, equals(original));

      const rank = PlayerRank(
        level: 3,
        minXp: 750,
        title: LocalizedText(fr: 'Pilote Urbain', nl: 'Stadsbestuurder'),
      );
      expect(rank.level, 3);
      expect(rank.minXp, 750);
      expect(rank.title.of(AppLocale.nl), 'Stadsbestuurder');

      expect(
        () => UserProgress.fromJson(<String, dynamic>{'xp': 'corrupt'}),
        throwsFormatException,
      );
    });
  });

  group('AppStrings', () {
    test('provides non-empty FR, NL, and DE labels for all 8 topics, 4 regions, and 6 ranks', () {
      final fr = AppStrings.of(AppLocale.fr);
      final nl = AppStrings.of(AppLocale.nl);
      final de = AppStrings.of(AppLocale.de);

      for (final topic in TopicId.values) {
        expect(fr.topicTitle(topic).trim(), isNotEmpty);
        expect(nl.topicTitle(topic).trim(), isNotEmpty);
        expect(de.topicTitle(topic).trim(), isNotEmpty);
        expect(fr.topicTitle(topic), isNot(equals(nl.topicTitle(topic))));
        expect(de.topicTitle(topic), isNot(equals(fr.topicTitle(topic))));
        expect(de.topicTitle(topic), isNot(equals(nl.topicTitle(topic))));
        expect(fr.topicDescription(topic).trim(), isNotEmpty);
        expect(nl.topicDescription(topic).trim(), isNotEmpty);
        expect(de.topicDescription(topic).trim(), isNotEmpty);
      }

      expect(fr.regionLabel(RegionCode.all), 'Belgique');
      expect(nl.regionLabel(RegionCode.all), 'België');
      expect(de.regionLabel(RegionCode.all), 'Belgien');
      expect(fr.regionLabel(RegionCode.brussels), 'Bruxelles');
      expect(nl.regionLabel(RegionCode.brussels), 'Brussel');
      expect(de.regionLabel(RegionCode.brussels), 'Brüssel');
      expect(fr.regionLabel(RegionCode.wallonia), 'Wallonie');
      expect(nl.regionLabel(RegionCode.wallonia), 'Wallonië');
      expect(de.regionLabel(RegionCode.wallonia), 'Wallonien');
      expect(fr.regionLabel(RegionCode.flanders), 'Flandre');
      expect(nl.regionLabel(RegionCode.flanders), 'Vlaanderen');
      expect(de.regionLabel(RegionCode.flanders), 'Flandern');

      const expectedFrRanks = <String>[
        'Piéton Curieux',
        'Apprenti Conducteur',
        'Pilote Urbain',
        'As de la Priorité',
        'Maître des Trois Régions',
        'Permis en Poche',
      ];
      const expectedNlRanks = <String>[
        'Nieuwsgierige Voetganger',
        'Leerling-Bestuurder',
        'Stadsbestuurder',
        'Voorrangskampioen',
        'Meester van de Drie Gewesten',
        'Rijbewijs op Zak',
      ];
      const expectedDeRanks = <String>[
        'Neugieriger Fußgänger',
        'Fahrschüler',
        'Stadtfahrer',
        'Vorrangprofi',
        'Meister der drei Regionen',
        'Führerschein sicher',
      ];

      expect(fr.rankTitles, expectedFrRanks);
      expect(nl.rankTitles, expectedNlRanks);
      expect(de.rankTitles, expectedDeRanks);
      for (var i = 0; i < 6; i++) {
        expect(fr.rankTitle(i), expectedFrRanks[i]);
        expect(nl.rankTitle(i), expectedNlRanks[i]);
        expect(de.rankTitle(i), expectedDeRanks[i]);
      }

      expect(AppStrings.supportUrl, 'https://buymeacoffee.com/matella');
      expect(AppStrings.activeRulesetVersion, 'be-1975-2026');
      expect(fr.buyMeACoffeeButton, isNotEmpty);
      expect(nl.buyMeACoffeeButton, isNotEmpty);
      expect(de.buyMeACoffeeButton, isNotEmpty);
      expect(
        fr.rulesetBadgeLabel(AppStrings.activeRulesetVersion),
        contains('be-1975-2026'),
      );
      expect(
        nl.rulesetBadgeLabel(AppStrings.activeRulesetVersion),
        contains('be-1975-2026'),
      );
      expect(
        de.rulesetBadgeLabel(AppStrings.activeRulesetVersion),
        contains('be-1975-2026'),
      );
    });
  });
}
