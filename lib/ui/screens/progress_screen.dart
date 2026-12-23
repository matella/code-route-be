import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';
import '../widgets/locale_segmented_pill.dart';
import '../widgets/rank_progress_card.dart';

/// Displays rank ladder, Appearance selector (System/Light/Dark),
/// per-topic mastery across all 8 Belgian theory categories, past 50-question
/// exam history, active ruleset & Buy Me a Coffee card, and double-confirmed reset.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.appState,
    this.onLaunchSupportUrl,
  });

  final AppState appState;
  final VoidCallback? onLaunchSupportUrl;

  Future<void> _handleSupportTap() async {
    if (onLaunchSupportUrl != null) {
      onLaunchSupportUrl!();
      return;
    }
    try {
      await launchUrl(
        Uri.parse(AppStrings.supportUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Ignore platform or headless URL launcher errors.
    }
  }

  Future<void> _confirmAndResetProgress(BuildContext context) async {
    final strings = appState.strings;

    final firstConfirmed = await PlatformAdaptive.showConfirmDialog(
      context: context,
      title: strings.resetConfirmFirstTitle,
      message: strings.resetConfirmFirstMessage,
      cancelLabel: strings.cancelAction,
      confirmLabel: strings.resetConfirmFirstAction,
      isDestructive: false,
    );

    if (firstConfirmed != true || !context.mounted) {
      return;
    }

    final secondConfirmed = await PlatformAdaptive.showConfirmDialog(
      context: context,
      title: strings.resetConfirmSecondTitle,
      message: strings.resetConfirmSecondMessage,
      cancelLabel: strings.cancelAction,
      confirmLabel: strings.resetConfirmSecondAction,
      isDestructive: true,
    );

    if (secondConfirmed == true) {
      await appState.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.progressResetSnackBar)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final strings = appState.strings;
    final colors = AppColors.of(context);
    final progress = appState.progress;
    final currentRank = FlashcardEngine.rankForXp(progress.xp);

    final totalByTopic = <TopicId, int>{
      for (final topic in TopicId.values) topic: 0,
    };
    final masteredByTopic = <TopicId, int>{
      for (final topic in TopicId.values) topic: 0,
    };
    for (final question in appState.questions) {
      totalByTopic[question.topic] = (totalByTopic[question.topic] ?? 0) + 1;
      if (progress.masteredQuestionIds.contains(question.id)) {
        masteredByTopic[question.topic] =
            (masteredByTopic[question.topic] ?? 0) + 1;
      }
    }

    final sortedHistory = List<ExamSummary>.of(progress.examHistory)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    final rankCard = RankProgressCard(
      progress: progress,
      strings: strings,
      totalQuestions: appState.questions.length,
    );

    final appearanceCard = _AppearanceSelectorCard(
      themeMode: appState.themeMode,
      strings: strings,
      onSelect: appState.setThemeMode,
    );

    final rankLadderCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.emoji_events_rounded,
                  color: colors.amber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.rankLadderTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < FlashcardEngine.ranks.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 8),
              _RankLadderRow(
                rankLevel: FlashcardEngine.ranks[i].level,
                title: FlashcardEngine.ranks[i].title.of(strings.locale),
                minXp: FlashcardEngine.ranks[i].minXp,
                isCurrent: FlashcardEngine.ranks[i].level == currentRank.level,
                isUnlocked: progress.xp >= FlashcardEngine.ranks[i].minXp,
                strings: strings,
              ),
            ],
          ],
        ),
      ),
    );

    final topicMasteryCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.bar_chart_rounded,
                  color: colors.primaryText,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.topicMasteryTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < TopicId.values.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 14),
              _TopicMasteryRow(
                topic: TopicId.values[i],
                mastered: masteredByTopic[TopicId.values[i]] ?? 0,
                total: totalByTopic[TopicId.values[i]] ?? 0,
                strings: strings,
              ),
            ],
          ],
        ),
      ),
    );

    final examHistoryCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.history_edu_rounded,
                  color: colors.primaryText,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.examHistoryTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (sortedHistory.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  strings.examHistoryEmpty,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              for (var i = 0; i < sortedHistory.length; i++) ...<Widget>[
                if (i > 0) const Divider(height: 20),
                _ExamHistoryTile(
                  summary: sortedHistory[i],
                  strings: strings,
                ),
              ],
          ],
        ),
      ),
    );

    final aboutCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const AppBrandIcon(size: 32, borderRadius: 9),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.aboutSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.primaryBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.verified_outlined,
                    size: 15,
                    color: colors.primaryText,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      strings.rulesetBadgeLabel(
                        AppStrings.activeRulesetVersion,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              strings.legalBaselineNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            Text(
              strings.supportCardTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Text(
              strings.supportCardMessage,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _handleSupportTap,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFDD00),
                  foregroundColor: AppTheme.inkDark,
                ),
                icon: const Icon(Icons.coffee_rounded, size: 20),
                label: Text(strings.buyMeACoffeeButton),
              ),
            ),
          ],
        ),
      ),
    );

    final resetButton = SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmAndResetProgress(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.redText,
          side: BorderSide(color: colors.red, width: 1.5),
        ),
        icon: const Icon(Icons.delete_outline_rounded, size: 20),
        label: Text(strings.resetProgressButton),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final hPad = isWide ? 28.0 : 16.0;

        return ListView(
          physics: PlatformAdaptive.scrollPhysics(context),
          padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 32),
          children: <Widget>[
            rankCard,
            SizedBox(height: isWide ? 20 : 16),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 11,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        topicMasteryCard,
                        const SizedBox(height: 16),
                        examHistoryCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 9,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        appearanceCard,
                        const SizedBox(height: 16),
                        rankLadderCard,
                        const SizedBox(height: 16),
                        aboutCard,
                        const SizedBox(height: 16),
                        resetButton,
                      ],
                    ),
                  ),
                ],
              )
            else ...<Widget>[
              appearanceCard,
              const SizedBox(height: 16),
              rankLadderCard,
              const SizedBox(height: 16),
              topicMasteryCard,
              const SizedBox(height: 16),
              examHistoryCard,
              const SizedBox(height: 16),
              aboutCard,
              const SizedBox(height: 16),
              resetButton,
            ],
          ],
        );
      },
    );
  }
}

class _AppearanceSelectorCard extends StatelessWidget {
  const _AppearanceSelectorCard({
    required this.themeMode,
    required this.strings,
    required this.onSelect,
  });

  final ThemeMode themeMode;
  final AppStrings strings;
  final ValueChanged<ThemeMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.palette_outlined,
                  color: colors.primaryText,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.appearanceSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (PlatformAdaptive.isCupertino(context))
              SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<ThemeMode>(
                  groupValue: themeMode,
                  backgroundColor: colors.cardElevated,
                  thumbColor: colors.card,
                  onValueChanged: (value) {
                    if (value != null) {
                      onSelect(value);
                    }
                  },
                  children: <ThemeMode, Widget>{
                    ThemeMode.system: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        strings.themeSystem,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: themeMode == ThemeMode.system
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: themeMode == ThemeMode.system
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                    ThemeMode.light: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        strings.themeLight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: themeMode == ThemeMode.light
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: themeMode == ThemeMode.light
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                    ThemeMode.dark: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        strings.themeDark,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: themeMode == ThemeMode.dark
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: themeMode == ThemeMode.dark
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                  },
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _ThemeOptionButton(
                        icon: Icons.brightness_auto_rounded,
                        label: strings.themeSystem,
                        selected: themeMode == ThemeMode.system,
                        onTap: () => onSelect(ThemeMode.system),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _ThemeOptionButton(
                        icon: Icons.light_mode_rounded,
                        label: strings.themeLight,
                        selected: themeMode == ThemeMode.light,
                        onTap: () => onSelect(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _ThemeOptionButton(
                        icon: Icons.dark_mode_rounded,
                        label: strings.themeDark,
                        selected: themeMode == ThemeMode.dark,
                        onTap: () => onSelect(ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: selected ? colors.primaryAccent : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : colors.inkMuted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : colors.inkMuted,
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

class _RankLadderRow extends StatelessWidget {
  const _RankLadderRow({
    required this.rankLevel,
    required this.title,
    required this.minXp,
    required this.isCurrent,
    required this.isUnlocked,
    required this.strings,
  });

  final int rankLevel;
  final String title;
  final int minXp;
  final bool isCurrent;
  final bool isUnlocked;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bgColor = isCurrent
        ? colors.primarySoft
        : (isUnlocked ? colors.greenSoft : colors.canvas);
    final borderColor = isCurrent
        ? colors.primaryAccent
        : (isUnlocked ? colors.greenBorder : colors.border);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isCurrent ? 1.75 : 1.0),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isCurrent
                ? Icons.stars_rounded
                : (isUnlocked
                      ? Icons.check_circle_rounded
                      : Icons.lock_outline_rounded),
            size: 20,
            color: isCurrent
                ? colors.primaryText
                : (isUnlocked ? colors.green : colors.inkMuted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      strings.levelBadge(rankLevel),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isCurrent ? colors.primaryText : colors.inkMuted,
                      ),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isCurrent
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isUnlocked ? colors.ink : colors.inkMuted,
                      ),
                    ),
                  ],
                ),
                if (isCurrent)
                  Text(
                    strings.currentRankBadge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            strings.xpAmount(minXp),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isCurrent ? colors.primaryText : colors.inkMuted,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicMasteryRow extends StatelessWidget {
  const _TopicMasteryRow({
    required this.topic,
    required this.mastered,
    required this.total,
    required this.strings,
  });

  final TopicId topic;
  final int mastered;
  final int total;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fraction = total <= 0 ? 0.0 : (mastered / total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                strings.topicTitle(topic),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$mastered / $total',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            color: fraction >= 1.0 && total > 0
                ? colors.green
                : colors.primaryAccent,
            backgroundColor: colors.progressTrack,
          ),
        ),
      ],
    );
  }
}

class _ExamHistoryTile extends StatelessWidget {
  const _ExamHistoryTile({required this.summary, required this.strings});

  final ExamSummary summary;
  final AppStrings strings;

  static String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString().padLeft(4, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final statusColor = summary.passed ? colors.greenText : colors.redText;
    final statusBg = summary.passed ? colors.greenSoft : colors.redSoft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '${summary.score}/50',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    summary.passed
                        ? strings.examPassedBadge
                        : strings.examFailedBadge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              _formatTimestamp(summary.completedAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          strings.examHistoryRowSubtitle(
            summary.majorInfractionCount,
            summary.standardMistakeCount,
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
