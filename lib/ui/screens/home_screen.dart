import 'package:flutter/material.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/rank_progress_card.dart';
import '../widgets/region_badge.dart';

/// Main arcade hub displaying rank progress, Flashcards mini-game entrypoints,
/// 50-question official Belgian exam card, and conditional missed-cards drill banner.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    this.onQuickMixTap,
    this.onPickTopicTap,
    this.onStartExamTap,
    this.onReviewMissedTap,
  });

  final AppState appState;
  final VoidCallback? onQuickMixTap;
  final VoidCallback? onPickTopicTap;
  final VoidCallback? onStartExamTap;
  final VoidCallback? onReviewMissedTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => _buildContent(context),
    );
  }

  static ExamSummary? _latestExam(List<ExamSummary> history) {
    if (history.isEmpty) {
      return null;
    }
    ExamSummary latest = history.first;
    for (final entry in history.skip(1)) {
      if (entry.completedAt.isAfter(latest.completedAt)) {
        latest = entry;
      }
    }
    return latest;
  }

  Widget _buildContent(BuildContext context) {
    final strings = appState.strings;
    final colors = AppColors.of(context);
    final progress = appState.progress;
    final missedCount = progress.missedQueue.length;
    final lastExam = _latestExam(progress.examHistory);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            Text(
              strings.appTagline,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
              ),
            ),
            RegionBadge(region: RegionCode.all, strings: strings),
          ],
        ),
        const SizedBox(height: 12),
        RankProgressCard(
          progress: progress,
          strings: strings,
          totalQuestions: appState.questions.length,
        ),
        const SizedBox(height: 16),

        // Primary arcade card: Flashcards Mini-Game
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.primaryBorder),
                      ),
                      child: Icon(
                        Icons.style_rounded,
                        color: colors.primaryText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strings.homeFlashcardsTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontSize: 17),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.homeFlashcardsSubtitle,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final quickMixBtn = FilledButton.icon(
                      onPressed: onQuickMixTap,
                      icon: const Icon(Icons.flash_on_rounded, size: 18),
                      label: Text(strings.playQuickMixButton),
                    );
                    final pickTopicBtn = OutlinedButton.icon(
                      onPressed: onPickTopicTap,
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: Text(strings.pickTopicButton),
                    );

                    if (constraints.maxWidth < 360) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          quickMixBtn,
                          const SizedBox(height: 10),
                          pickTopicBtn,
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        Expanded(child: quickMixBtn),
                        const SizedBox(width: 10),
                        Expanded(child: pickTopicBtn),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Primary exam card: 50-Question Official Belgian Exam
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.redSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.redBorder),
                      ),
                      child: Icon(
                        Icons.fact_check_rounded,
                        color: colors.redText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strings.homeExamTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontSize: 17),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.homeExamSubtitle,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (lastExam != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: lastExam.passed
                          ? colors.greenSoft
                          : colors.redSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: lastExam.passed
                            ? colors.greenBorder
                            : colors.redBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          lastExam.passed
                              ? Icons.check_circle_rounded
                              : Icons.warning_amber_rounded,
                          size: 15,
                          color: lastExam.passed ? colors.green : colors.red,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            strings.lastExamSummary(
                              lastExam.score,
                              lastExam.passed,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: lastExam.passed
                                  ? colors.greenText
                                  : colors.redText,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    strings.noExamYet,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontStyle: FontStyle.italic),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onStartExamTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.examCtaBg,
                      foregroundColor: colors.examCtaFg,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: Text(strings.startExamButton),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Conditional Review Missed Cards banner (ONLY when missedQueue is non-empty)
        if (missedCount > 0) ...<Widget>[
          const SizedBox(height: 14),
          Material(
            color: colors.amberSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.amber, width: 2.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onReviewMissedTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.amber.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.replay_rounded,
                        color: colors.amberText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strings.reviewMissedBannerTitle(missedCount),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: colors.amberText,
                                  fontSize: 15,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.reviewMissedBannerSubtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.amberText.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: colors.amberText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
