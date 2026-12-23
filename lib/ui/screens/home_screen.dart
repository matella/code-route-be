import 'package:flutter/material.dart';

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

  Widget _buildContent(BuildContext context) {
    final strings = appState.strings;
    final progress = appState.progress;
    final missedCount = progress.missedQueue.length;
    final lastExam = progress.examHistory.isNotEmpty
        ? progress.examHistory.first
        : null;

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
                color: AppTheme.inkMuted,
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
                        color: AppTheme.belgianBlueSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Icon(
                        Icons.style_rounded,
                        color: AppTheme.belgianBlue,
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
                        color: AppTheme.dangerRedSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: const Icon(
                        Icons.fact_check_rounded,
                        color: AppTheme.dangerRed,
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
                          ? AppTheme.safeGreenSoft
                          : AppTheme.dangerRedSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: lastExam.passed
                            ? const Color(0xFFBBF7D0)
                            : const Color(0xFFFECACA),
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
                          color: lastExam.passed
                              ? AppTheme.safeGreen
                              : AppTheme.dangerRed,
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
                                  ? const Color(0xFF15803D)
                                  : AppTheme.dangerRed,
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
                      backgroundColor: AppTheme.inkDark,
                      foregroundColor: Colors.white,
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
            color: AppTheme.signalAmberSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppTheme.signalAmber, width: 2.0),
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
                        color: AppTheme.signalAmber.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.replay_rounded,
                        color: Color(0xFFB45309),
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
                                  color: const Color(0xFF78350F),
                                  fontSize: 15,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.reviewMissedBannerSubtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: const Color(0xFF92400E)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Color(0xFFB45309),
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
