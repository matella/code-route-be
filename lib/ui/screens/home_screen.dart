import 'package:flutter/material.dart';

import '../../data/models/exam_models.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/rank_progress_card.dart';

/// Main Bento hub featuring a single-surface Belgian Cobalt rank hero,
/// an energetic cobalt-accented Flashcards play card, a distinct Exam Ticket
/// card with compact spec chips, and a conditional amber-accented missed drill banner.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = appState.progress;
    final missedCount = progress.missedQueue.length;
    final lastExam = _latestExam(progress.examHistory);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        // 1. Single-surface Rank & Mastery Hero Banner
        RankProgressCard(
          progress: progress,
          strings: strings,
          totalQuestions: appState.questions.length,
        ),

        // 2. Conditional Missed Cards Alert Banner (left amber stripe)
        if (missedCount > 0) ...<Widget>[
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: colors.amberSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.amberBorder, width: 1.25),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onReviewMissedTap,
                child: IntrinsicHeight(
                  child: Row(
                    children: <Widget>[
                      Container(width: 5, color: colors.amber),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(13, 13, 14, 13),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.replay_rounded,
                                color: colors.amberText,
                                size: 22,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      strings.reviewMissedBannerTitle(
                                        missedCount,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(color: colors.amberText),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      strings.reviewMissedBannerSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colors.amberText.withValues(
                                              alpha: 0.88,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15,
                                color: colors.amberText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],

        const SizedBox(height: 18),

        // 3. Primary Play Card: Flashcards Mini-Jeu (Cobalt-tinted Bento surface)
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141D2E) : colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF253961) : colors.primaryBorder,
              width: 1.25,
            ),
            boxShadow: isDark
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: colors.shadowColor,
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.style_rounded,
                      color: colors.primaryText,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          strings.homeFlashcardsTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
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
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primaryText,
                      side: BorderSide(color: colors.primaryBorder, width: 1.25),
                    ),
                    icon: const Icon(Icons.grid_view_rounded, size: 17),
                    label: Text(strings.pickTopicButton),
                  );

                  if (constraints.maxWidth < 360) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        quickMixBtn,
                        const SizedBox(height: 9),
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

        const SizedBox(height: 14),

        // 4. Distinct Exam Ticket Card: 50-Question Official Belgian Exam
        Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border, width: 1.15),
            boxShadow: isDark
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: colors.shadowColor,
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Subtle red-accent header rule distinguishing official exam mode
              Container(height: 3, color: colors.red),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: colors.redSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.fact_check_rounded,
                            color: colors.redText,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            strings.homeExamTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Crisp spec pills eliminate orphaned words like "pts" on 360-390px screens.
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: const <Widget>[
                        _ExamSpecChip(
                          icon: Icons.quiz_outlined,
                          label: '50 Q',
                        ),
                        _ExamSpecChip(
                          icon: Icons.timer_outlined,
                          label: '15 s / Q',
                        ),
                        _ExamSpecChip(
                          icon: Icons.check_circle_outline_rounded,
                          label: '≥ 41 / 50',
                        ),
                        _ExamSpecChip(
                          icon: Icons.gavel_rounded,
                          label: 'FG −5',
                          isAlert: true,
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
                              size: 14,
                              color: lastExam.passed
                                  ? colors.green
                                  : colors.red,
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
                                  fontWeight: FontWeight.w600,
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
                        style: Theme.of(context).textTheme.bodySmall,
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
            ],
          ),
        ),
      ],
    );
  }
}

class _ExamSpecChip extends StatelessWidget {
  const _ExamSpecChip({
    required this.icon,
    required this.label,
    this.isAlert = false,
  });

  final IconData icon;
  final String label;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = isAlert ? colors.redSoft : colors.cardElevated;
    final fg = isAlert ? colors.redText : colors.inkMuted;
    final border = isAlert ? colors.redBorder : colors.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13.5, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
