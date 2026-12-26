import 'package:flutter/material.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../domain/readiness_calculator.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';
import '../widgets/rank_progress_card.dart';

/// Restrained Belgian Precision study dashboard:
/// 1. Architectural Driver Dossier header ([RankProgressCard])
/// 2. Conditional amber missed-card & cobalt due-review action banners
/// 3. Primary Study Split (Flashcards Studio + Official Mock Exam Dossier)
///    placed immediately above the fold on both mobile and desktop
/// 4. Analytical Telemetry Row (Readiness + Daily Goal & Weakest Topic)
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
        final stackFlashcardButtons = cardWidth < 340;

        final flashcardsCard = _FlashcardsPlayCard(
          strings: strings,
          colors: colors,
          stackButtons: stackFlashcardButtons,
          equalHeight: isWide,
          totalQuestions: appState.questions.length,
          onQuickMixTap: onQuickMixTap,
          onPickTopicTap: onPickTopicTap,
        );

        final examCard = _ExamTicketCard(
          strings: strings,
          colors: colors,
          lastExam: lastExam,
          equalHeight: isWide,
          onStartExamTap: onStartExamTap,
        );

        final readinessCard = _ReadinessBentoCard(
          readiness: readiness,
          strings: strings,
          colors: colors,
          equalHeight: isWide,
        );

        final dailyGoalCard = _DailyGoalBentoCard(
          readiness: readiness,
          weakestTopic: readiness.weakestTopic,
          strings: strings,
          colors: colors,
          equalHeight: isWide,
          onDrillWeakestTopicTap: onDrillWeakestTopicTap,
        );

        return ListView(
          physics: PlatformAdaptive.scrollPhysics(context),
          padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 28),
          children: <Widget>[
            // 1. Clean Driver Dossier Header
            RankProgressCard(
              progress: progress,
              strings: strings,
              totalQuestions: appState.questions.length,
            ),

            // 2. Conditional Missed & Due-Review Action Banners
            if (missedCount > 0) ...<Widget>[
              const SizedBox(height: 12),
              _ActionBanner(
                icon: Icons.replay_rounded,
                title: strings.reviewMissedBannerTitle(missedCount),
                subtitle: strings.reviewMissedBannerSubtitle,
                accentColor: colors.amber,
                surfaceColor: colors.amberSoft,
                borderColor: colors.amberBorder,
                textColor: colors.amberText,
                isCupertino: isCupertino,
                onTap: onReviewMissedTap,
              ),
            ],
            if (readiness.dueReviewCount > 0) ...<Widget>[
              const SizedBox(height: 10),
              _ActionBanner(
                icon: Icons.event_repeat_rounded,
                title: strings.dueReviewBannerTitle(readiness.dueReviewCount),
                subtitle: strings.dueReviewBannerSubtitle,
                accentColor: colors.primaryAccent,
                surfaceColor: colors.primarySoft,
                borderColor: colors.primaryBorder,
                textColor: colors.primaryText,
                isCupertino: isCupertino,
                onTap: onReviewDueTap,
              ),
            ],

            SizedBox(height: isWide ? 18 : 14),

            // 3. Primary Study Split — immediately above the fold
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
              const SizedBox(height: 12),
              examCard,
            ],

            SizedBox(height: isWide ? 16 : 12),

            // 4. Analytical Telemetry Row (Readiness + Daily Goal)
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
          ],
        );
      },
    );
  }
}

class _ActionBanner extends StatefulWidget {
  const _ActionBanner({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.surfaceColor,
    required this.borderColor,
    required this.textColor,
    required this.isCupertino,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color surfaceColor;
  final Color borderColor;
  final Color textColor;
  final bool isCupertino;
  final VoidCallback? onTap;

  @override
  State<_ActionBanner> createState() => _ActionBannerState();
}

class _ActionBannerState extends State<_ActionBanner> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: widget.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered ? widget.accentColor : widget.borderColor,
            width: 1.0,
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
                  Container(width: 3, color: widget.accentColor),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                      child: Row(
                        children: <Widget>[
                          Icon(widget.icon, color: widget.textColor, size: 19),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  widget.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(color: widget.textColor),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  widget.subtitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: widget.textColor.withValues(
                                          alpha: 0.86,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: widget.textColor,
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
    required this.stackButtons,
    required this.equalHeight,
    required this.totalQuestions,
    required this.onQuickMixTap,
    required this.onPickTopicTap,
  });

  final AppStrings strings;
  final AppColors colors;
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
      icon: const Icon(Icons.flash_on_rounded, size: 17),
      label: Text(widget.strings.playQuickMixButton),
    );
    final pickTopicBtn = OutlinedButton.icon(
      onPressed: widget.onPickTopicTap,
      icon: const Icon(Icons.grid_view_rounded, size: 16),
      label: Text(widget.strings.pickTopicButton),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered ? colors.primaryBorder : colors.border,
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: widget.equalHeight
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.strings.homeFlashcardsTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.style_outlined,
                  color: colors.primaryText,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              widget.strings.homeFlashcardsSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.totalQuestions} Q  ·  '
              '${widget.strings.flashcardsTopicsChip}  ·  XP ×3',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.inkMuted,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            if (widget.equalHeight) const Spacer(),
            const SizedBox(height: 18),
            if (widget.stackButtons)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  quickMixBtn,
                  const SizedBox(height: 8),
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
    required this.lastExam,
    required this.equalHeight,
    required this.onStartExamTap,
  });

  final AppStrings strings;
  final AppColors colors;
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

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered ? colors.primaryBorder : colors.border,
            width: 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: widget.equalHeight
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: <Widget>[
            Container(height: 3.5, color: colors.examCtaBg),
            Flexible(
              fit: widget.equalHeight ? FlexFit.tight : FlexFit.loose,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: widget.equalHeight
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.strings.homeExamTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.fact_check_outlined,
                  color: colors.inkMuted,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (lastExam != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: lastExam.passed ? colors.greenSoft : colors.redSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: lastExam.passed
                        ? colors.greenBorder
                        : colors.redBorder,
                    width: 1,
                  ),
                ),
                child: Text(
                  widget.strings.lastExamSummary(
                    lastExam.score,
                    lastExam.passed,
                  ),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: lastExam.passed ? colors.greenText : colors.redText,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              )
            else
              Text(
                widget.strings.noExamYet,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              decoration: BoxDecoration(
                color: colors.cardElevated,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _SpecCell(value: '50 Q', color: colors.ink),
                  ),
                  _specDivider(colors),
                  Expanded(
                    child: _SpecCell(value: '15 s / Q', color: colors.ink),
                  ),
                  _specDivider(colors),
                  Expanded(
                    flex: 2,
                    child: _SpecCell(
                      value: '≥ 41/50 · FG −5',
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.equalHeight) const Spacer(),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.onStartExamTap,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.examCtaBg,
                  foregroundColor: colors.examCtaFg,
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 19),
                label: Text(widget.strings.startExamButton),
              ),
            ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specDivider(AppColors colors) {
    return Container(
      width: 1,
      height: 14,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: colors.border,
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({required this.value, required this.color});

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}

class _ReadinessBentoCard extends StatelessWidget {
  const _ReadinessBentoCard({
    required this.readiness,
    required this.strings,
    required this.colors,
    required this.equalHeight,
  });

  final ExamReadiness readiness;
  final AppStrings strings;
  final AppColors colors;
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: equalHeight ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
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
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeBorder, width: 1),
                ),
                child: Text(
                  readiness.isReady
                      ? strings.readinessReadyBadge
                      : strings.readinessInProgressBadge,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '$scorePct%',
                style: TextStyle(
                  fontSize: 26,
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
                      minHeight: 6,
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
    required this.equalHeight,
    required this.onDrillWeakestTopicTap,
  });

  final ExamReadiness readiness;
  final TopicId? weakestTopic;
  final AppStrings strings;
  final AppColors colors;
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: equalHeight ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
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
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.greenSoft,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.greenBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: colors.greenText,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        strings.dailyGoalReached,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: colors.greenText,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                strings.dailyGoalProgress(done, readiness.dailyGoalTarget),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -0.5,
                  color: reached ? colors.greenText : colors.ink,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 6,
                      color: reached ? colors.green : colors.primaryAccent,
                      backgroundColor: colors.progressTrack,
                    ),
                  ),
                ),
              ),
            ],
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
                    vertical: 7,
                  ),
                  foregroundColor: colors.ink,
                  side: BorderSide(color: colors.border, width: 1.0),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: Icon(
                  Icons.my_location_rounded,
                  size: 14,
                  color: colors.primaryText,
                ),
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
