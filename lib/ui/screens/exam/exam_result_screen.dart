import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/models/exam_models.dart';
import '../../../data/models/question.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/exam_scorer.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import '../flashcards/flashcard_play_screen.dart';
import 'exam_intro_screen.dart';
import 'exam_play_screen.dart';

enum ExamReviewFilter { mistakes, majorOnly, all }

/// Post-exam official Belgian Category B result & detailed correction screen.
class ExamResultScreen extends StatefulWidget {
  const ExamResultScreen({
    super.key,
    required this.result,
    required this.appState,
    this.random,
  });

  final ExamResult result;
  final AppState appState;
  final Random? random;

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  late ExamReviewFilter _selectedFilter;

  @override
  void initState() {
    super.initState();
    _selectedFilter = _defaultFilterFor(widget.result);
  }

  @override
  void didUpdateWidget(covariant ExamResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      _selectedFilter = _defaultFilterFor(widget.result);
    }
  }

  static ExamReviewFilter _defaultFilterFor(ExamResult result) {
    final hasMistakes = result.answers.any((answer) => !answer.isCorrect);
    return hasMistakes ? ExamReviewFilter.mistakes : ExamReviewFilter.all;
  }

  List<Question> _missedQuestions() {
    return List<Question>.unmodifiable(
      widget.result.answers
          .where((answer) => !answer.isCorrect)
          .map((answer) => answer.question),
    );
  }

  void _launchMistakesInFlashcards(List<Question> missedQuestions) {
    if (missedQuestions.isEmpty) {
      return;
    }
    final navigator = Navigator.of(context);

    void open({required bool replace}) {
      if (!navigator.mounted) {
        return;
      }
      final drillDeck = FlashcardEngine.buildFlashcardDeck(
        pool: missedQuestions,
        progress: widget.appState.progress,
        random: widget.random,
      );
      if (drillDeck.isEmpty) {
        return;
      }
      final route = MaterialPageRoute<void>(
        builder: (_) => FlashcardPlayScreen(
          deck: drillDeck,
          deckTitle: widget.appState.strings.missedDeckTitle(drillDeck.length),
          appState: widget.appState,
          onReplay: () => open(replace: true),
        ),
      );
      if (replace) {
        navigator.pushReplacement(route);
      } else {
        navigator.push(route);
      }
    }

    open(replace: false);
  }

  void _startNewExam() {
    if (widget.appState.questions.length >= ExamGenerator.examLength) {
      ExamIntroScreen.launchExam(
        context,
        appState: widget.appState,
        random: widget.random,
        replace: true,
      );
      return;
    }

    // Fallback when running with a compact test pool (< 50 questions).
    final rng = widget.random ?? Random();
    final fallbackQuestions = List<Question>.of(
      widget.appState.questions.isNotEmpty
          ? widget.appState.questions
          : widget.result.answers.map((a) => a.question),
    )..shuffle(rng);
    if (fallbackQuestions.isEmpty) {
      return;
    }
    final items = List<ExamQuestionItem>.unmodifiable(
      fallbackQuestions.map((q) {
        final shuffled = List<Choice>.of(q.choices)..shuffle(rng);
        return ExamQuestionItem(
          question: q,
          shuffledChoices: List<Choice>.unmodifiable(shuffled),
        );
      }),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            ExamPlayScreen(questions: items, appState: widget.appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;
        final locale = widget.appState.locale;
        final result = widget.result;

        final earnedXp =
            FlashcardEngine.examCompletionBonus +
            (result.passed ? FlashcardEngine.examPassBonus : 0);
        final missedQuestions = _missedQuestions();

        final indexedAnswers = <({int number, ExamAnswer answer})>[
          for (var i = 0; i < result.answers.length; i++)
            (number: i + 1, answer: result.answers[i]),
        ];

        final mistakesCount = indexedAnswers
            .where((entry) => !entry.answer.isCorrect)
            .length;
        final majorQuestionsCount = indexedAnswers
            .where((entry) => entry.answer.question.isMajorInfraction)
            .length;

        final filteredEntries = indexedAnswers
            .where((entry) {
              return switch (_selectedFilter) {
                ExamReviewFilter.mistakes => !entry.answer.isCorrect,
                ExamReviewFilter.majorOnly =>
                  entry.answer.question.isMajorInfraction,
                ExamReviewFilter.all => true,
              };
            })
            .toList(growable: false);

        return Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppTheme.cardBorder),
            ),
            leading: IconButton(
              tooltip: strings.backButton,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: Text(
              strings.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: AppTheme.inkDark,
              ),
            ),
            actions: <Widget>[
              _ResultLocalePill(
                currentLocale: locale,
                onSelect: widget.appState.setLocale,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // 1. Hero Result Banner
                    _HeroResultBanner(
                      result: result,
                      earnedXp: earnedXp,
                      strings: strings,
                    ),
                    const SizedBox(height: 14),

                    // 2. Penalty Breakdown Strip (2x2 grid)
                    _PenaltyBreakdownGrid(result: result, strings: strings),
                    const SizedBox(height: 14),

                    // 3. Per-Topic & Per-Region Accuracy Bars
                    if (result.byTopic.isNotEmpty) ...<Widget>[
                      _TopicBreakdownCard(
                        byTopic: result.byTopic,
                        strings: strings,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (result.byRegion.isNotEmpty) ...<Widget>[
                      _RegionBreakdownCard(
                        byRegion: result.byRegion,
                        strings: strings,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 4. Action Buttons
                    _buildActionButtons(
                      context: context,
                      strings: strings,
                      missedQuestions: missedQuestions,
                    ),
                    const SizedBox(height: 22),

                    // 5. Filterable Question Review List
                    Text(
                      strings.examReviewTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _ReviewFilterPill(
                          label: strings.filterMistakes,
                          count: mistakesCount,
                          selected:
                              _selectedFilter == ExamReviewFilter.mistakes,
                          accentColor: AppTheme.dangerRed,
                          onTap: () {
                            setState(() {
                              _selectedFilter = ExamReviewFilter.mistakes;
                            });
                          },
                        ),
                        _ReviewFilterPill(
                          label: strings.filterMajorInfractions,
                          count: majorQuestionsCount,
                          selected:
                              _selectedFilter == ExamReviewFilter.majorOnly,
                          accentColor: AppTheme.dangerRed,
                          onTap: () {
                            setState(() {
                              _selectedFilter = ExamReviewFilter.majorOnly;
                            });
                          },
                        ),
                        _ReviewFilterPill(
                          label: strings.filterAllQuestions,
                          count: result.answers.length,
                          selected: _selectedFilter == ExamReviewFilter.all,
                          accentColor: AppTheme.belgianBlue,
                          onTap: () {
                            setState(() {
                              _selectedFilter = ExamReviewFilter.all;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (filteredEntries.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            strings.noMatchingReviewItems,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      for (
                        var i = 0;
                        i < filteredEntries.length;
                        i++
                      ) ...<Widget>[
                        if (i > 0) const SizedBox(height: 12),
                        _ExamReviewQuestionCard(
                          questionNumber: filteredEntries[i].number,
                          answer: filteredEntries[i].answer,
                          locale: locale,
                          strings: strings,
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons({
    required BuildContext context,
    required AppStrings strings,
    required List<Question> missedQuestions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (missedQuestions.isNotEmpty) ...<Widget>[
          FilledButton.icon(
            onPressed: () => _launchMistakesInFlashcards(missedQuestions),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.belgianBlue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.style_rounded, size: 19),
            label: Text(strings.practiceMistakesInFlashcardsButton),
          ),
          const SizedBox(height: 10),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final newExamBtn = FilledButton.icon(
              onPressed: _startNewExam,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.inkDark,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: Text(strings.newExamButton),
            );
            final backBtn = OutlinedButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(strings.backButton),
            );

            if (constraints.maxWidth < 340) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  newExamBtn,
                  const SizedBox(height: 10),
                  backBtn,
                ],
              );
            }

            return Row(
              children: <Widget>[
                Expanded(child: newExamBtn),
                const SizedBox(width: 10),
                Expanded(child: backBtn),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroResultBanner extends StatelessWidget {
  const _HeroResultBanner({
    required this.result,
    required this.earnedXp,
    required this.strings,
  });

  final ExamResult result;
  final int earnedXp;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final passed = result.passed;
    final bgColor = passed ? AppTheme.safeGreenSoft : AppTheme.dangerRedSoft;
    final borderColor = passed ? AppTheme.safeGreen : AppTheme.dangerRed;
    final accentColor = passed ? const Color(0xFF15803D) : AppTheme.dangerRed;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                passed ? Icons.verified_rounded : Icons.cancel_rounded,
                color: accentColor,
                size: 26,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  passed ? strings.examPassedHero : strings.examFailedHero,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${result.score} / ${ExamScorer.maxScore}',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.0,
              height: 1.05,
              color: AppTheme.inkDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.examPassThresholdLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: passed ? AppTheme.safeGreen : AppTheme.belgianBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '+$earnedXp XP',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PenaltyBreakdownGrid extends StatelessWidget {
  const _PenaltyBreakdownGrid({required this.result, required this.strings});

  final ExamResult result;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatTile(
                label: strings.correctCountLabel,
                value: '${result.correctCount}',
                accentColor: AppTheme.safeGreen,
                bgColor: AppTheme.safeGreenSoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                label: strings.standardMistakesLabel,
                value: '${result.standardMistakeCount}',
                accentColor: const Color(0xFFB45309),
                bgColor: AppTheme.signalAmberSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _StatTile(
                label: strings.majorInfractionsLabel,
                value: '${result.majorInfractionCount}',
                accentColor: AppTheme.dangerRed,
                bgColor: AppTheme.dangerRedSoft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                label: strings.timeoutsCountLabel,
                value: '${result.timeoutCount}',
                accentColor: AppTheme.inkMuted,
                bgColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.bgColor,
  });

  final String label;
  final String value;
  final Color accentColor;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: accentColor,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkDark,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicBreakdownCard extends StatelessWidget {
  const _TopicBreakdownCard({required this.byTopic, required this.strings});

  final Map<TopicId, CategoryStat> byTopic;
  final AppStrings strings;

  static Color _barColor(double accuracy) {
    if (accuracy >= 0.82) {
      return AppTheme.safeGreen;
    }
    if (accuracy >= 0.60) {
      return AppTheme.signalAmber;
    }
    return AppTheme.dangerRed;
  }

  @override
  Widget build(BuildContext context) {
    final topics = TopicId.values
        .where(byTopic.containsKey)
        .toList(growable: false);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              strings.breakdownByTopicTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < topics.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 10),
              Builder(
                builder: (context) {
                  final topic = topics[i];
                  final stat = byTopic[topic]!;
                  final color = _barColor(stat.accuracy);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              strings.topicTitle(topic),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.inkDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${stat.correct} / ${stat.total}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: stat.accuracy.clamp(0.0, 1.0),
                          minHeight: 7,
                          color: color,
                          backgroundColor: AppTheme.cardBorder,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RegionBreakdownCard extends StatelessWidget {
  const _RegionBreakdownCard({required this.byRegion, required this.strings});

  final Map<RegionCode, CategoryStat> byRegion;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final regions = RegionCode.values
        .where(byRegion.containsKey)
        .toList(growable: false);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              strings.breakdownByRegionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < regions.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 10),
              Builder(
                builder: (context) {
                  final region = regions[i];
                  final stat = byRegion[region]!;
                  final color = _TopicBreakdownCard._barColor(stat.accuracy);
                  return Row(
                    children: <Widget>[
                      RegionBadge(region: region, strings: strings),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: stat.accuracy.clamp(0.0, 1.0),
                            minHeight: 7,
                            color: color,
                            backgroundColor: AppTheme.cardBorder,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${stat.correct} / ${stat.total}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewFilterPill extends StatelessWidget {
  const _ReviewFilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accentColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: selected ? accentColor : AppTheme.cardBorder,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppTheme.inkDark,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : AppTheme.surfaceBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppTheme.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamReviewQuestionCard extends StatelessWidget {
  const _ExamReviewQuestionCard({
    required this.questionNumber,
    required this.answer,
    required this.locale,
    required this.strings,
  });

  final int questionNumber;
  final ExamAnswer answer;
  final AppLocale locale;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final question = answer.question;
    final isCorrect = answer.isCorrect;
    final choices = answer.presentedChoices.isNotEmpty
        ? answer.presentedChoices
        : question.choices;

    Choice? selectedChoice;
    if (!answer.timedOut && answer.selectedChoiceId != null) {
      for (final choice in choices) {
        if (choice.id == answer.selectedChoiceId) {
          selectedChoice = choice;
          break;
        }
      }
    }

    Choice? correctChoice;
    for (final choice in choices) {
      if (choice.id == question.correctChoiceId) {
        correctChoice = choice;
        break;
      }
    }
    correctChoice ??= question.choices.firstWhere(
      (c) => c.id == question.correctChoiceId,
      orElse: () => question.choices.first,
    );

    final ruleRef = question.ruleRef?.trim();
    final borderColor = isCorrect
        ? const Color(0xFFBBF7D0)
        : (question.isMajorInfraction
              ? AppTheme.dangerRed
              : const Color(0xFFFECACA));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: (!isCorrect && question.isMajorInfraction) ? 2.0 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Text(
                  '#$questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkDark,
                  ),
                ),
              ),
              RegionBadge(region: question.region, strings: strings),
              if (!isCorrect && question.isMajorInfraction)
                _SeverityChip(
                  label: strings.reviewMajorPenaltyChip,
                  background: AppTheme.dangerRed,
                  foreground: Colors.white,
                ),
              if (isCorrect && question.isMajorInfraction)
                _SeverityChip(
                  label: strings.reviewMajorInfoChip,
                  background: AppTheme.signalAmberSoft,
                  foreground: const Color(0xFFB45309),
                  borderColor: const Color(0xFFFCD34D),
                ),
              if (!isCorrect && !question.isMajorInfraction)
                _SeverityChip(
                  label: strings.reviewStandardPenaltyChip,
                  background: AppTheme.dangerRedSoft,
                  foreground: AppTheme.dangerRed,
                  borderColor: const Color(0xFFFECACA),
                ),
              if (isCorrect)
                _SeverityChip(
                  label: strings.reviewCorrectChip,
                  background: AppTheme.safeGreenSoft,
                  foreground: const Color(0xFF15803D),
                  borderColor: const Color(0xFFBBF7D0),
                ),
            ],
          ),
          if (question.visual != null) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: RoadSignView(
                visual: question.visual!,
                locale: locale,
                height: 96,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            question.prompt.of(locale),
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              height: 1.38,
              color: AppTheme.inkDark,
            ),
          ),
          const SizedBox(height: 12),

          // User's chosen answer (or timeout)
          _AnswerComparisonRow(
            icon: isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            iconColor: isCorrect ? AppTheme.safeGreen : AppTheme.dangerRed,
            bgColor: isCorrect
                ? AppTheme.safeGreenSoft
                : AppTheme.dangerRedSoft,
            borderColor: isCorrect
                ? const Color(0xFFBBF7D0)
                : const Color(0xFFFECACA),
            label: isCorrect
                ? '${strings.yourAnswerLabel} • ${strings.correctAnswerLabel}'
                : strings.yourAnswerLabel,
            value: selectedChoice != null
                ? selectedChoice.text.of(locale)
                : strings.unansweredTimeoutLabel,
          ),

          // Official correct answer (always shown when user missed or timed out)
          if (!isCorrect) ...<Widget>[
            const SizedBox(height: 8),
            _AnswerComparisonRow(
              icon: Icons.check_circle_rounded,
              iconColor: AppTheme.safeGreen,
              bgColor: AppTheme.safeGreenSoft,
              borderColor: const Color(0xFFBBF7D0),
              label: strings.correctAnswerLabel,
              value: correctChoice.text.of(locale),
            ),
          ],

          const SizedBox(height: 12),
          Text(
            question.explanation.of(locale),
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppTheme.inkDark,
            ),
          ),
          if (ruleRef != null && ruleRef.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Text(
                strings.ruleReferenceLabel(ruleRef),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeverityChip extends StatelessWidget {
  const _SeverityChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: foreground,
        ),
      ),
    );
  }
}

class _AnswerComparisonRow extends StatelessWidget {
  const _AnswerComparisonRow({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultLocalePill extends StatelessWidget {
  const _ResultLocalePill({
    required this.currentLocale,
    required this.onSelect,
  });

  final AppLocale currentLocale;
  final ValueChanged<AppLocale> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ResultLocaleSegment(
            code: 'FR',
            selected: currentLocale == AppLocale.fr,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _ResultLocaleSegment(
            code: 'NL',
            selected: currentLocale == AppLocale.nl,
            onTap: () => onSelect(AppLocale.nl),
          ),
        ],
      ),
    );
  }
}

class _ResultLocaleSegment extends StatelessWidget {
  const _ResultLocaleSegment({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.belgianBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
