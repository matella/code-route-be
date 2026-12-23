import 'package:flutter/foundation.dart';

enum AppLocale {
  fr('fr'),
  nl('nl'),
  de('de');

  const AppLocale(this.code);

  final String code;

  static AppLocale fromCode(String? code) {
    return switch (code) {
      'nl' => AppLocale.nl,
      'de' => AppLocale.de,
      _ => AppLocale.fr,
    };
  }
}

enum TopicId {
  speedRegions('speed_regions'),
  roadSigns('road_signs'),
  signalsAgents('signals_agents'),
  priority('priority'),
  parking('parking'),
  maneuversMotorway('maneuvers_motorway'),
  safetyInfractions('safety_infractions'),
  vehicleDocs('vehicle_docs');

  const TopicId(this.jsonKey);

  final String jsonKey;

  static TopicId fromJson(String value) {
    for (final topic in TopicId.values) {
      if (topic.jsonKey == value) {
        return topic;
      }
    }
    throw FormatException('Unknown TopicId: "$value"');
  }
}

enum RegionCode {
  all('all'),
  brussels('brussels'),
  wallonia('wallonia'),
  flanders('flanders');

  const RegionCode(this.jsonKey);

  final String jsonKey;

  bool get isRegional => this != RegionCode.all;

  static RegionCode fromJson(String value) {
    for (final region in RegionCode.values) {
      if (region.jsonKey == value) {
        return region;
      }
    }
    throw FormatException('Unknown RegionCode: "$value"');
  }
}

enum VisualType {
  sign('sign'),
  signGroup('sign_group'),
  diagram('diagram');

  const VisualType(this.jsonKey);

  final String jsonKey;

  static VisualType fromJson(String value) {
    for (final visualType in VisualType.values) {
      if (visualType.jsonKey == value) {
        return visualType;
      }
    }
    throw FormatException('Unknown VisualType: "$value"');
  }
}

@immutable
class LocalizedText {
  const LocalizedText({required this.fr, required this.nl, String? de})
    : de = de ?? fr;

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    final fr = json['fr'];
    final nl = json['nl'];
    if (fr is! String || nl is! String) {
      throw const FormatException(
        'LocalizedText requires String "fr" and "nl" fields.',
      );
    }
    final rawDe = json['de'];
    if (rawDe != null && rawDe is! String) {
      throw const FormatException(
        'LocalizedText "de" field must be a String when provided.',
      );
    }
    return LocalizedText(fr: fr, nl: nl, de: rawDe as String?);
  }

  final String fr;
  final String nl;
  final String de;

  String of(AppLocale locale) => switch (locale) {
    AppLocale.fr => fr,
    AppLocale.nl => nl,
    AppLocale.de => de,
  };

  Map<String, dynamic> toJson() => <String, dynamic>{
    'fr': fr,
    'nl': nl,
    'de': de,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is LocalizedText &&
            other.fr == fr &&
            other.nl == nl &&
            other.de == de);
  }

  @override
  int get hashCode => Object.hash(fr, nl, de);

  @override
  String toString() => 'LocalizedText(fr: $fr, nl: $nl, de: $de)';
}

@immutable
class VisualRef {
  const VisualRef({required this.type, required this.refs, this.caption});

  factory VisualRef.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'];
    if (rawType is! String) {
      throw const FormatException('VisualRef.type must be a String.');
    }
    final type = VisualType.fromJson(rawType);

    final List<String> refs;
    final rawRefs = json['refs'];
    final rawRef = json['ref'];
    if (rawRefs != null) {
      if (rawRefs is! List) {
        throw const FormatException('VisualRef.refs must be a List<String>.');
      }
      final parsed = <String>[];
      for (final item in rawRefs) {
        if (item is! String || item.isEmpty) {
          throw const FormatException(
            'Each VisualRef.refs item must be a non-empty String.',
          );
        }
        parsed.add(item);
      }
      if (parsed.isEmpty) {
        throw const FormatException('VisualRef.refs must not be empty.');
      }
      refs = List<String>.unmodifiable(parsed);
    } else if (rawRef is String && rawRef.isNotEmpty) {
      refs = List<String>.unmodifiable(<String>[rawRef]);
    } else {
      throw const FormatException(
        'VisualRef requires a non-empty "ref" or "refs" field.',
      );
    }

    final rawCaption = json['caption'];
    LocalizedText? caption;
    if (rawCaption != null) {
      if (rawCaption is! Map) {
        throw const FormatException('VisualRef.caption must be a Map.');
      }
      caption = LocalizedText.fromJson(Map<String, dynamic>.from(rawCaption));
    }

    return VisualRef(type: type, refs: refs, caption: caption);
  }

  final VisualType type;
  final List<String> refs;
  final LocalizedText? caption;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'type': type.jsonKey,
      if (type != VisualType.signGroup && refs.length == 1)
        'ref': refs.first
      else
        'refs': refs,
      if (caption != null) 'caption': caption!.toJson(),
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is VisualRef &&
            other.type == type &&
            listEquals(other.refs, refs) &&
            other.caption == caption);
  }

  @override
  int get hashCode => Object.hash(type, Object.hashAll(refs), caption);
}

@immutable
class Choice {
  const Choice({required this.id, required this.text});

  factory Choice.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Choice.id must be a non-empty String.');
    }
    final rawText = json['text'];
    final LocalizedText text;
    if (rawText != null) {
      if (rawText is! Map) {
        throw const FormatException('Choice.text must be a Map.');
      }
      text = LocalizedText.fromJson(Map<String, dynamic>.from(rawText));
    } else {
      text = LocalizedText.fromJson(json);
    }
    return Choice(id: id, text: text);
  }

  final String id;
  final LocalizedText text;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'fr': text.fr,
    'nl': text.nl,
    'de': text.de,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Choice && other.id == id && other.text == text);
  }

  @override
  int get hashCode => Object.hash(id, text);
}

@immutable
class Question {
  const Question({
    required this.id,
    this.rulesetVersion = defaultRulesetVersion,
    required this.topic,
    required this.region,
    required this.isMajorInfraction,
    this.visual,
    required this.prompt,
    required this.choices,
    required this.correctChoiceId,
    required this.explanation,
    this.ruleRef,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Question.id must be a non-empty String.');
    }

    final rawRuleset = json['rulesetVersion'];
    if (rawRuleset != null && rawRuleset is! String) {
      throw const FormatException('Question.rulesetVersion must be a String.');
    }
    final rulesetVersion = (rawRuleset is String && rawRuleset.isNotEmpty)
        ? rawRuleset
        : defaultRulesetVersion;

    final rawTopic = json['topic'];
    if (rawTopic is! String) {
      throw const FormatException('Question.topic must be a String.');
    }
    final topic = TopicId.fromJson(rawTopic);

    final rawRegion = json['region'];
    if (rawRegion is! String) {
      throw const FormatException('Question.region must be a String.');
    }
    final region = RegionCode.fromJson(rawRegion);

    final rawMajor = json['isMajorInfraction'];
    if (rawMajor is! bool) {
      throw const FormatException('Question.isMajorInfraction must be a bool.');
    }

    final rawVisual = json['visual'];
    VisualRef? visual;
    if (rawVisual != null) {
      if (rawVisual is! Map) {
        throw const FormatException('Question.visual must be a Map.');
      }
      visual = VisualRef.fromJson(Map<String, dynamic>.from(rawVisual));
    }

    final rawPrompt = json['question'] ?? json['prompt'];
    if (rawPrompt is! Map) {
      throw const FormatException(
        'Question requires a "question" or "prompt" LocalizedText Map.',
      );
    }
    final prompt = LocalizedText.fromJson(Map<String, dynamic>.from(rawPrompt));

    final rawChoices = json['choices'];
    if (rawChoices is! List) {
      throw const FormatException('Question.choices must be a List.');
    }
    final choices = List<Choice>.unmodifiable(
      rawChoices.map((item) {
        if (item is! Map) {
          throw const FormatException('Each Question choice must be a Map.');
        }
        return Choice.fromJson(Map<String, dynamic>.from(item));
      }),
    );

    final correctChoiceId = json['correctChoiceId'];
    if (correctChoiceId is! String || correctChoiceId.isEmpty) {
      throw const FormatException(
        'Question.correctChoiceId must be a non-empty String.',
      );
    }

    final rawExplanation = json['explanation'];
    if (rawExplanation is! Map) {
      throw const FormatException('Question.explanation must be a Map.');
    }
    final explanation = LocalizedText.fromJson(
      Map<String, dynamic>.from(rawExplanation),
    );

    final rawRuleRef = json['ruleRef'];
    if (rawRuleRef != null && rawRuleRef is! String) {
      throw const FormatException('Question.ruleRef must be a String.');
    }

    return Question(
      id: id,
      rulesetVersion: rulesetVersion,
      topic: topic,
      region: region,
      isMajorInfraction: rawMajor,
      visual: visual,
      prompt: prompt,
      choices: choices,
      correctChoiceId: correctChoiceId,
      explanation: explanation,
      ruleRef: rawRuleRef as String?,
    );
  }

  static const String defaultRulesetVersion = 'be-1975-2026';

  final String id;
  final String rulesetVersion;
  final TopicId topic;
  final RegionCode region;
  final bool isMajorInfraction;
  final VisualRef? visual;
  final LocalizedText prompt;
  final List<Choice> choices;
  final String correctChoiceId;
  final LocalizedText explanation;
  final String? ruleRef;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'rulesetVersion': rulesetVersion,
      'topic': topic.jsonKey,
      'region': region.jsonKey,
      'isMajorInfraction': isMajorInfraction,
      if (visual != null) 'visual': visual!.toJson(),
      'question': prompt.toJson(),
      'choices': choices.map((c) => c.toJson()).toList(growable: false),
      'correctChoiceId': correctChoiceId,
      'explanation': explanation.toJson(),
      if (ruleRef != null) 'ruleRef': ruleRef,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Question &&
            other.id == id &&
            other.rulesetVersion == rulesetVersion &&
            other.topic == topic &&
            other.region == region &&
            other.isMajorInfraction == isMajorInfraction &&
            other.visual == visual &&
            other.prompt == prompt &&
            listEquals(other.choices, choices) &&
            other.correctChoiceId == correctChoiceId &&
            other.explanation == explanation &&
            other.ruleRef == ruleRef);
  }

  @override
  int get hashCode => Object.hash(
    id,
    rulesetVersion,
    topic,
    region,
    isMajorInfraction,
    visual,
    prompt,
    Object.hashAll(choices),
    correctChoiceId,
    explanation,
    ruleRef,
  );
}
