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
import '../../theme/platform_adaptive.dart';
import '../../widgets/locale_segmented_pill.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import '../flashcards/flashcard_play_screen.dart';
import 'exam_intro_screen.dart';
import 'exam_play_screen.dart';

enum ExamReviewFilter { mistakes, majorOnly, all }

/// Post-exam official Belgian Category B result & detailed correction screen
/// using `CustomScrollView` + `SliverList.builder` for smooth 50-question review scrolling.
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

  static ({TopicId topic, CategoryStat stat})? _weakestTopic(
    Map<TopicId, CategoryStat> byTopic,
  ) {
    ({TopicId topic, CategoryStat stat})? worst;
    for (final topic in TopicId.values) {
      final stat = byTopic[topic];
      if (stat == null || stat.total <= 0 || stat.correct >= stat.total) {
        continue;
      }
      if (worst == null ||
          stat.accuracy < worst.stat.accuracy ||
          (stat.accuracy == worst.stat.accuracy &&
              (stat.total - stat.correct) >
                  (worst.stat.total - worst.stat.correct))) {
        worst = (topic: topic, stat: stat);
      }
    }
    return worst;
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
      final route = PlatformAdaptive.adaptivePageRoute<void>(
        context: navigator.context,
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
      PlatformAdaptive.adaptivePageRoute<void>(
        context: context,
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
        final colors = AppColors.of(context);
        final locale = widget.appState.locale;
        final result = widget.result;

        final earnedXp =
            FlashcardEngine.examCompletionBonus +
            (result.passed ? FlashcardEngine.examPassBonus : 0);
        final missedQuestions = _missedQuestions();
        final weakest = _weakestTopic(result.byTopic);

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

        final windowWidth = MediaQuery.sizeOf(context).width;
        final isWide = windowWidth >= 760;
        final contentWidth = windowWidth >= 900
            ? AppTheme.maxReviewWidth
            : (windowWidth >= 840
                  ? AppTheme.maxStudyWidth
                  : AppTheme.maxContentWidth);

        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            bottom: const BelgianTricolorBar(height: 3),
            leading: IconButton(
              tooltip: strings.backButton,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(PlatformAdaptive.backIcon(context)),
            ),
            title: Text(
              strings.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: colors.ink,
              ),
            ),
            actions: <Widget>[
              LocaleSegmentedPill(
                currentLocale: locale,
                onSelect: widget.appState.setLocale,
                compact: true,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: CustomScrollView(
                physics: PlatformAdaptive.scrollPhysics(context),
                slivers: <Widget>[
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 24 : 16,
                      isWide ? 20 : 16,
                      isWide ? 24 : 16,
                      14,
                    ),
                    sliver: SliverToBoxAdapter(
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

                          // 2. Penalty Breakdown Strip (4-col row on wide, 2x2 grid on mobile)
                          _PenaltyBreakdownGrid(
                            result: result,
                            strings: strings,
                            isWide: isWide,
                          ),
                          const SizedBox(height: 14),

                          // 3. Per-Topic & Per-Region Accuracy Bars (side-by-side on wide)
                          if (windowWidth >= 860 &&
                              result.byTopic.isNotEmpty &&
                              result.byRegion.isNotEmpty) ...<Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  flex: 6,
                                  child: _TopicBreakdownCard(
                                    byTopic: result.byTopic,
                                    strings: strings,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 6,
                                  child: _RegionBreakdownCard(
                                    byRegion: result.byRegion,
                                    strings: strings,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ] else ...<Widget>[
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
                              const SizedBox(height: 14),
                            ],
                          ],

                          // 4. Weakest Topic Focus Callout (H9: help recognize & act on errors)
                          if (weakest != null) ...<Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: colors.amberSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: colors.amberBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.track_changes_rounded,
                                    size: 19,
                                    color: colors.amberText,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      strings.weakestTopicCallout(
                                        strings.topicTitle(weakest.topic),
                                        weakest.stat.correct,
                                        weakest.stat.total,
                                      ),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: colors.amberText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // 5. Action Buttons
                          _buildActionButtons(
                            context: context,
                            strings: strings,
                            missedQuestions: missedQuestions,
                          ),
                          const SizedBox(height: 22),

                          // 6. Filterable Question Review Header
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
                                    _selectedFilter ==
                                    ExamReviewFilter.mistakes,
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
                                    _selectedFilter ==
                                    ExamReviewFilter.majorOnly,
                                accentColor: AppTheme.dangerRed,
                                onTap: () {
                                  setState(() {
                                    _selectedFilter =
                                        ExamReviewFilter.majorOnly;
                                  });
                                },
                              ),
                              _ReviewFilterPill(
                                label: strings.filterAllQuestions,
                                count: result.answers.length,
                                selected:
                                    _selectedFilter == ExamReviewFilter.all,
                                accentColor: colors.primaryAccent,
                                onTap: () {
                                  setState(() {
                                    _selectedFilter = ExamReviewFilter.all;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filteredEntries.isEmpty)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 24 : 16,
                        0,
                        isWide ? 24 : 16,
                        32,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              strings.noMatchingReviewItems,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 24 : 16,
                        0,
                        isWide ? 24 : 16,
                        32,
                      ),
                      sliver: SliverList.separated(
                        itemCount: filteredEntries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final entry = filteredEntries[i];
                          final questionId = entry.answer.question.id;
                          return _ExamReviewQuestionCard(
                            questionNumber: entry.number,
                            answer: entry.answer,
                            locale: locale,
                            strings: strings,
                            isBookmarked: widget.appState.isBookmarked(
                              questionId,
                            ),
                            onToggleBookmark: () =>
                                widget.appState.toggleBookmark(questionId),
                          );
                        },
                      ),
                    ),
                ],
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
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (missedQuestions.isNotEmpty) ...<Widget>[
          FilledButton.icon(
            onPressed: () => _launchMistakesInFlashcards(missedQuestions),
            style: FilledButton.styleFrom(
              backgroundColor: colors.primaryAccent,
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
                backgroundColor: colors.examCtaBg,
                foregroundColor: colors.examCtaFg,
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
    final colors = AppColors.of(context);
    final passed = result.passed;
    final topBarColor = passed ? colors.green : colors.red;
    final statusBg = passed ? colors.greenSoft : colors.redSoft;
    final statusBorder = passed ? colors.greenBorder : colors.redBorder;
    final accentColor = passed ? colors.greenText : colors.redText;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          Container(height: 3.5, color: topBarColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusBorder, width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        passed ? Icons.verified_rounded : Icons.cancel_rounded,
                        color: accentColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          passed
                              ? strings.examPassedHero
                              : strings.examFailedHero,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${result.score} / ${ExamScorer.maxScore}',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                    height: 1.05,
                    color: colors.ink,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.examPassThresholdLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.cardElevated,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    '+$earnedXp XP',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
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

class _PenaltyBreakdownGrid extends StatelessWidget {
  const _PenaltyBreakdownGrid({
    required this.result,
    required this.strings,
    this.isWide = false,
  });

  final ExamResult result;
  final AppStrings strings;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final correctTile = _StatTile(
      label: strings.correctCountLabel,
      value: '${result.correctCount}',
      accentColor: colors.greenText,
    );
    final standardTile = _StatTile(
      label: strings.standardMistakesLabel,
      value: '${result.standardMistakeCount}',
      accentColor: colors.amberText,
    );
    final majorTile = _StatTile(
      label: strings.majorInfractionsLabel,
      value: '${result.majorInfractionCount}',
      accentColor: colors.redText,
    );
    final timeoutTile = _StatTile(
      label: strings.timeoutsCountLabel,
      value: '${result.timeoutCount}',
      accentColor: colors.inkMuted,
    );

    if (isWide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(child: correctTile),
            const SizedBox(width: 10),
            Expanded(child: standardTile),
            const SizedBox(width: 10),
            Expanded(child: majorTile),
            const SizedBox(width: 10),
            Expanded(child: timeoutTile),
          ],
        ),
      );
    }

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: correctTile),
            const SizedBox(width: 10),
            Expanded(child: standardTile),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(child: majorTile),
            const SizedBox(width: 10),
            Expanded(child: timeoutTile),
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
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accentColor,
              height: 1.1,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.inkMuted,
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

  static Color _barColor(double accuracy, AppColors colors) {
    if (accuracy >= 0.82) {
      return colors.green;
    }
    if (accuracy >= 0.60) {
      return colors.amber;
    }
    return colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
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
                  final barColor = _barColor(stat.accuracy, colors);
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
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${stat.correct} / ${stat.total}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: barColor,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
                          color: barColor,
                          backgroundColor: colors.progressTrack,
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
    final colors = AppColors.of(context);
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
                  final barColor = _TopicBreakdownCard._barColor(
                    stat.accuracy,
                    colors,
                  );
                  return LayoutBuilder(
                    builder: (context, rowConstraints) {
                      final bar = ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: stat.accuracy.clamp(0.0, 1.0),
                          minHeight: 7,
                          color: barColor,
                          backgroundColor: colors.progressTrack,
                        ),
                      );
                      final scoreText = Text(
                        '${stat.correct} / ${stat.total}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: barColor,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      );
                      if (rowConstraints.maxWidth < 280) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                RegionBadge(region: region, strings: strings),
                                const Spacer(),
                                scoreText,
                              ],
                            ),
                            const SizedBox(height: 5),
                            bar,
                          ],
                        );
                      }
                      return Row(
                        children: <Widget>[
                          RegionBadge(region: region, strings: strings),
                          const SizedBox(width: 10),
                          Expanded(child: bar),
                          const SizedBox(width: 10),
                          scoreText,
                        ],
                      );
                    },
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
    final colors = AppColors.of(context);
    return Material(
      color: selected ? colors.ink : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? colors.ink : colors.border,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.canvas : colors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.canvas.withValues(alpha: 0.16)
                      : colors.cardElevated,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.canvas : colors.inkMuted,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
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
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final int questionNumber;
  final ExamAnswer answer;
  final AppLocale locale;
  final AppStrings strings;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leftAccent = isCorrect ? colors.green : colors.red;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(width: 3.5, color: leftAccent),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            spacing: 7,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.cardElevated,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: colors.border),
                                ),
                                child: Text(
                                  '#$questionNumber',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.ink,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              RegionBadge(
                                region: question.region,
                                strings: strings,
                              ),
                              if (!isCorrect && question.isMajorInfraction)
                                _SeverityChip(
                                  label: strings.reviewMajorPenaltyChip,
                                  background: AppTheme.dangerRed,
                                  foreground: Colors.white,
                                ),
                              if (isCorrect && question.isMajorInfraction)
                                _SeverityChip(
                                  label: strings.reviewMajorInfoChip,
                                  background: colors.amberSoft,
                                  foreground: colors.amberText,
                                  borderColor: colors.amberBorder,
                                ),
                              if (!isCorrect && !question.isMajorInfraction)
                                _SeverityChip(
                                  label: strings.reviewStandardPenaltyChip,
                                  background: colors.redSoft,
                                  foreground: colors.redText,
                                  borderColor: colors.redBorder,
                                ),
                              if (isCorrect)
                                _SeverityChip(
                                  label: strings.reviewCorrectChip,
                                  background: colors.greenSoft,
                                  foreground: colors.greenText,
                                  borderColor: colors.greenBorder,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          tooltip: isBookmarked
                              ? strings.bookmarkedTooltip
                              : strings.bookmarkTooltip,
                          onPressed: onToggleBookmark,
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            size: 19,
                            color: isBookmarked
                                ? colors.amberText
                                : colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    if (question.visual != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.cardElevated.withValues(
                            alpha: isDark ? 0.55 : 0.65,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: colors.border.withValues(alpha: 0.75),
                          ),
                        ),
                        child: Center(
                          child: RoadSignView(
                            visual: question.visual!,
                            locale: locale,
                            height: 96,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      question.prompt.of(locale),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.42,
                        letterSpacing: -0.1,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // User's chosen answer (or timeout)
                    _AnswerComparisonRow(
                      icon: isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      iconColor: isCorrect ? colors.green : colors.red,
                      bgColor: isCorrect ? colors.greenSoft : colors.redSoft,
                      borderColor: isCorrect
                          ? colors.greenBorder
                          : colors.redBorder,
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
                        iconColor: colors.green,
                        bgColor: colors.greenSoft,
                        borderColor: colors.greenBorder,
                        label: strings.correctAnswerLabel,
                        value: correctChoice.text.of(locale),
                      ),
                    ],

                    const SizedBox(height: 11),
                    Text(
                      question.explanation.of(locale),
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                        color: colors.ink,
                      ),
                    ),
                    if (ruleRef != null && ruleRef.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        strings.ruleReferenceLabel(ruleRef),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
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
    final colors = AppColors.of(context);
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
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.ink,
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
