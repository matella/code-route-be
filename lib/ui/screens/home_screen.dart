import 'package:flutter/material.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../domain/readiness_calculator.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';
import '../widgets/rank_progress_card.dart';

/// Main Bento hub featuring a single-surface Belgian Cobalt rank hero
/// (horizontal on desktop), a conditional amber missed-drill banner, an
/// energetic Flashcards play card, and a distinct Exam Ticket card.
/// On wide desktop viewports (`>= 720px` content width), the Flashcards and
/// Exam cards sit side-by-side in an equal-height 2-column Bento row.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    this.onQuickMixTap,
    this.onPickTopicTap,
    this.onStartExamTap,
    this.onReviewMissedTap,
    this.onDrillWeakestTopicTap,
    this.onReviewDueTap,
  });

  final AppState appState;
  final VoidCallback? onQuickMixTap;
  final VoidCallback? onPickTopicTap;
  final VoidCallback? onStartExamTap;
  final VoidCallback? onReviewMissedTap;
  final VoidCallback? onDrillWeakestTopicTap;
  final VoidCallback? onReviewDueTap;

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
    final isCupertino = PlatformAdaptive.isCupertino(context);
    final progress = appState.progress;
    final readiness = appState.readiness;
    final missedCount = progress.missedQueue.length;
    final lastExam = _latestExam(progress.examHistory);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final hPad = isWide ? 28.0 : 16.0;
        final cardWidth = isWide
            ? (constraints.maxWidth - hPad * 2 - 16) / 2
            : constraints.maxWidth - hPad * 2;
        final stackFlashcardButtons = cardWidth < 360;

        final readinessCard = _ReadinessBentoCard(
          readiness: readiness,
          strings: strings,
          colors: colors,
          isDark: isDark,
          equalHeight: isWide,
        );

        final dailyGoalCard = _DailyGoalBentoCard(
          readiness: readiness,
          weakestTopic: readiness.weakestTopic,
          strings: strings,
          colors: colors,
          isDark: isDark,
          equalHeight: isWide,
          onDrillWeakestTopicTap: onDrillWeakestTopicTap,
        );

        final flashcardsCard = _FlashcardsPlayCard(
          strings: strings,
          colors: colors,
          isDark: isDark,
          stackButtons: stackFlashcardButtons,
          equalHeight: isWide,
          totalQuestions: appState.questions.length,
          onQuickMixTap: onQuickMixTap,
          onPickTopicTap: onPickTopicTap,
        );

        final examCard = _ExamTicketCard(
          strings: strings,
          colors: colors,
          isDark: isDark,
          lastExam: lastExam,
          equalHeight: isWide,
          onStartExamTap: onStartExamTap,
        );

        return ListView(
          physics: PlatformAdaptive.scrollPhysics(context),
          padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 28),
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
              _MissedAlertBanner(
                missedCount: missedCount,
                strings: strings,
                colors: colors,
                isCupertino: isCupertino,
                onTap: onReviewMissedTap,
              ),
            ],

            // 3. Conditional Spaced-Repetition Due Review Banner
            if (readiness.dueReviewCount > 0) ...<Widget>[
              const SizedBox(height: 12),
              _DueReviewBanner(
                dueCount: readiness.dueReviewCount,
                strings: strings,
                colors: colors,
                isCupertino: isCupertino,
                onTap: onReviewDueTap,
              ),
            ],

            SizedBox(height: isWide ? 18 : 14),

            // 4. Readiness + Daily Goal + Weakest Topic Bento Strip
            if (isWide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: readinessCard),
                    const SizedBox(width: 16),
                    Expanded(child: dailyGoalCard),
                  ],
                ),
              )
            else ...<Widget>[
              readinessCard,
              const SizedBox(height: 12),
              dailyGoalCard,
            ],

            SizedBox(height: isWide ? 20 : 16),

            // 5 & 6. Side-by-side 2-column Bento row on desktop, stacked on mobile
            if (isWide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: flashcardsCard),
                    const SizedBox(width: 16),
                    Expanded(child: examCard),
                  ],
                ),
              )
            else ...<Widget>[
              flashcardsCard,
              const SizedBox(height: 14),
              examCard,
            ],
          ],
        );
      },
    );
  }
}

class _MissedAlertBanner extends StatefulWidget {
  const _MissedAlertBanner({
    required this.missedCount,
    required this.strings,
    required this.colors,
    required this.isCupertino,
    required this.onTap,
  });

  final int missedCount;
  final AppStrings strings;
  final AppColors colors;
  final bool isCupertino;
  final VoidCallback? onTap;

  @override
  State<_MissedAlertBanner> createState() => _MissedAlertBannerState();
}

class _MissedAlertBannerState extends State<_MissedAlertBanner> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: colors.amberSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered ? colors.amber : colors.amberBorder,
            width: 1.25,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            splashFactory: widget.isCupertino ? NoSplash.splashFactory : null,
            onTap: widget.onTap,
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
                                  widget.strings.reviewMissedBannerTitle(
                                    widget.missedCount,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(color: colors.amberText),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.strings.reviewMissedBannerSubtitle,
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
    );
  }
}

class _FlashcardsPlayCard extends StatefulWidget {
  const _FlashcardsPlayCard({
    required this.strings,
    required this.colors,
    required this.isDark,
    required this.stackButtons,
    required this.equalHeight,
    required this.totalQuestions,
    required this.onQuickMixTap,
    required this.onPickTopicTap,
  });

  final AppStrings strings;
  final AppColors colors;
  final bool isDark;
  final bool stackButtons;
  final bool equalHeight;
  final int totalQuestions;
  final VoidCallback? onQuickMixTap;
  final VoidCallback? onPickTopicTap;

  @override
  State<_FlashcardsPlayCard> createState() => _FlashcardsPlayCardState();
}

class _FlashcardsPlayCardState extends State<_FlashcardsPlayCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final quickMixBtn = FilledButton.icon(
      onPressed: widget.onQuickMixTap,
      icon: const Icon(Icons.flash_on_rounded, size: 18),
      label: Text(widget.strings.playQuickMixButton),
    );
    final pickTopicBtn = OutlinedButton.icon(
      onPressed: widget.onPickTopicTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primaryText,
        side: BorderSide(color: colors.primaryBorder, width: 1.25),
      ),
      icon: const Icon(Icons.grid_view_rounded, size: 17),
      label: Text(widget.strings.pickTopicButton),
    );

    final baseBorder = widget.isDark
        ? const Color(0xFF253961)
        : colors.primaryBorder;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF141D2E) : colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? colors.primaryAccent : baseBorder,
            width: 1.25,
          ),
          boxShadow: widget.isDark
              ? null
              : <BoxShadow>[
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: _isHovered ? 18 : 14,
                    offset: Offset(0, _isHovered ? 6 : 4),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: widget.equalHeight
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.style_rounded,
                    color: colors.primaryText,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.strings.homeFlashcardsTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.strings.homeFlashcardsSubtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                _ExamSpecChip(
                  icon: Icons.quiz_outlined,
                  label: '${widget.totalQuestions} Q',
                ),
                _ExamSpecChip(
                  icon: Icons.grid_view_rounded,
                  label: widget.strings.flashcardsTopicsChip,
                ),
                const _ExamSpecChip(
                  icon: Icons.bolt_rounded,
                  label: 'XP ×3',
                ),
                const _ExamSpecChip(
                  icon: Icons.public_rounded,
                  label: 'FR / NL / DE',
                ),
              ],
            ),
            if (widget.equalHeight) const Spacer(),
            const SizedBox(height: 18),
            if (widget.stackButtons)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  quickMixBtn,
                  const SizedBox(height: 9),
                  pickTopicBtn,
                ],
              )
            else
              Row(
                children: <Widget>[
                  Expanded(child: quickMixBtn),
                  const SizedBox(width: 10),
                  Expanded(child: pickTopicBtn),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ExamTicketCard extends StatefulWidget {
  const _ExamTicketCard({
    required this.strings,
    required this.colors,
    required this.isDark,
    required this.lastExam,
    required this.equalHeight,
    required this.onStartExamTap,
  });

  final AppStrings strings;
  final AppColors colors;
  final bool isDark;
  final ExamSummary? lastExam;
  final bool equalHeight;
  final VoidCallback? onStartExamTap;

  @override
  State<_ExamTicketCard> createState() => _ExamTicketCardState();
}

class _ExamTicketCardState extends State<_ExamTicketCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final lastExam = widget.lastExam;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: widget.equalHeight
            ? MainAxisSize.max
            : MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.redSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fact_check_rounded,
                  color: colors.redText,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.strings.homeExamTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                color: lastExam.passed ? colors.greenSoft : colors.redSoft,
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
                    color: lastExam.passed ? colors.green : colors.red,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      widget.strings.lastExamSummary(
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
              widget.strings.noExamYet,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (widget.equalHeight) const Spacer(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onStartExamTap,
              style: FilledButton.styleFrom(
                backgroundColor: colors.examCtaBg,
                foregroundColor: colors.examCtaFg,
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: Text(widget.strings.startExamButton),
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? colors.redBorder : colors.border,
            width: 1.15,
          ),
          boxShadow: widget.isDark
              ? null
              : <BoxShadow>[
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: _isHovered ? 16 : 12,
                    offset: Offset(0, _isHovered ? 5 : 3),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: widget.equalHeight
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: <Widget>[
            Container(height: 3, color: colors.red),
            if (widget.equalHeight) Expanded(child: content) else content,
          ],
        ),
      ),
    );
  }
}

class _DueReviewBanner extends StatefulWidget {
  const _DueReviewBanner({
    required this.dueCount,
    required this.strings,
    required this.colors,
    required this.isCupertino,
    required this.onTap,
  });

  final int dueCount;
  final AppStrings strings;
  final AppColors colors;
  final bool isCupertino;
  final VoidCallback? onTap;

  @override
  State<_DueReviewBanner> createState() => _DueReviewBannerState();
}

class _DueReviewBannerState extends State<_DueReviewBanner> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: colors.primarySoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered ? colors.primaryAccent : colors.primaryBorder,
            width: 1.25,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            splashFactory: widget.isCupertino ? NoSplash.splashFactory : null,
            onTap: widget.onTap,
            child: IntrinsicHeight(
              child: Row(
                children: <Widget>[
                  Container(width: 5, color: colors.primaryAccent),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(13, 12, 14, 12),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.event_repeat_rounded,
                            color: colors.primaryText,
                            size: 21,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  widget.strings.dueReviewBannerTitle(
                                    widget.dueCount,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(color: colors.primaryText),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.strings.dueReviewBannerSubtitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: colors.primaryText.withValues(
                                          alpha: 0.86,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: colors.primaryText,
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
    );
  }
}

class _ReadinessBentoCard extends StatelessWidget {
  const _ReadinessBentoCard({
    required this.readiness,
    required this.strings,
    required this.colors,
    required this.isDark,
    required this.equalHeight,
  });

  final ExamReadiness readiness;
  final AppStrings strings;
  final AppColors colors;
  final bool isDark;
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    final scorePct = (readiness.score * 100).round();
    final masteryPct = (readiness.overallMastery * 100).round();
    final badgeBg = readiness.isReady ? colors.greenSoft : colors.amberSoft;
    final badgeBorder = readiness.isReady
        ? colors.greenBorder
        : colors.amberBorder;
    final badgeFg = readiness.isReady ? colors.greenText : colors.amberText;
    final barColor = readiness.isReady ? colors.green : colors.primaryAccent;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border, width: 1.15),
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: colors.shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: equalHeight ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: colors.primaryText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.readinessTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  readiness.isReady
                      ? strings.readinessReadyBadge
                      : strings.readinessInProgressBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '$scorePct%',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -0.6,
                  color: readiness.isReady ? colors.greenText : colors.ink,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: readiness.score,
                      minHeight: 8,
                      color: barColor,
                      backgroundColor: colors.progressTrack,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (equalHeight) const Spacer(),
          const SizedBox(height: 10),
          Text(
            strings.readinessSummary(
              readiness.recentPasses,
              readiness.recentTotal,
              masteryPct,
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _DailyGoalBentoCard extends StatelessWidget {
  const _DailyGoalBentoCard({
    required this.readiness,
    required this.weakestTopic,
    required this.strings,
    required this.colors,
    required this.isDark,
    required this.equalHeight,
    required this.onDrillWeakestTopicTap,
  });

  final ExamReadiness readiness;
  final TopicId? weakestTopic;
  final AppStrings strings;
  final AppColors colors;
  final bool isDark;
  final bool equalHeight;
  final VoidCallback? onDrillWeakestTopicTap;

  @override
  Widget build(BuildContext context) {
    final target = readiness.dailyGoalTarget <= 0
        ? 1
        : readiness.dailyGoalTarget;
    final done = readiness.dailyCardsToday;
    final reached = done >= readiness.dailyGoalTarget;
    final fraction = (done / target).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border, width: 1.15),
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: colors.shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: equalHeight ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                reached ? Icons.task_alt_rounded : Icons.flag_rounded,
                size: 18,
                color: reached ? colors.green : colors.primaryText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.dailyGoalTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              if (reached)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.greenSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.greenBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: colors.greenText,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        strings.dailyGoalReached,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: colors.greenText,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            strings.dailyGoalProgress(done, readiness.dailyGoalTarget),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: reached ? colors.greenText : colors.ink,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              color: reached ? colors.green : colors.primaryAccent,
              backgroundColor: colors.progressTrack,
            ),
          ),
          if (weakestTopic != null) ...<Widget>[
            if (equalHeight) const Spacer(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onDrillWeakestTopicTap,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  foregroundColor: colors.primaryText,
                  side: BorderSide(color: colors.primaryBorder, width: 1.15),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.my_location_rounded, size: 15),
                label: Text(
                  strings.drillWeakestTopicButton(
                    strings.topicTitle(weakestTopic!),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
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
