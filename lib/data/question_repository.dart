import 'dart:convert';

import 'package:flutter/services.dart';

import 'models/question.dart';

/// Loads and caches the bundled offline Belgian Category B theory question bank.
class QuestionRepository {
  QuestionRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const List<String> questionAssetPaths = <String>[
    'assets/data/questions/speed_regions.json',
    'assets/data/questions/road_signs.json',
    'assets/data/questions/signals_agents.json',
    'assets/data/questions/priority.json',
    'assets/data/questions/parking.json',
    'assets/data/questions/maneuvers_motorway.json',
    'assets/data/questions/safety_infractions.json',
    'assets/data/questions/vehicle_docs.json',
  ];

  final AssetBundle _bundle;
  List<Question>? _cachedQuestions;

  Future<List<Question>> loadAll() async {
    final cached = _cachedQuestions;
    if (cached != null) {
      return cached;
    }

    final batches = await Future.wait<List<Question>>(
      questionAssetPaths.map(_loadAssetFile),
    );
    final combined = <Question>[
      for (final batch in batches) ...batch,
    ];

    if (combined.isEmpty) {
      throw StateError('Question bank is empty across all bundled assets.');
    }

    final immutable = List<Question>.unmodifiable(combined);
    _cachedQuestions = immutable;
    return immutable;
  }

  Future<List<Question>> _loadAssetFile(String assetPath) async {
    final rawJson = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! List<dynamic>) {
      throw FormatException(
        'Expected JSON array in $assetPath, got ${decoded.runtimeType}.',
      );
    }

    final parsed = <Question>[];
    for (var i = 0; i < decoded.length; i++) {
      final entry = decoded[i];
      if (entry is! Map) {
        throw FormatException(
          'Expected JSON object at index $i in $assetPath.',
        );
      }
      parsed.add(Question.fromJson(Map<String, dynamic>.from(entry)));
    }
    return parsed;
  }
}
