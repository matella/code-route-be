import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/rank_progress_card.dart';

/// Displays rank ladder, per-topic mastery across all 8 Belgian theory categories,
/// past 50-question exam history, active ruleset & Buy Me a Coffee card,
/// and double-confirmed progress reset.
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

    final firstConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.resetConfirmFirstTitle),
        content: Text(strings.resetConfirmFirstMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.resetConfirmFirstAction),
          ),
        ],
      ),
    );

    if (firstConfirmed != true || !context.mounted) {
      return;
    }

    final secondConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.resetConfirmSecondTitle),
        content: Text(strings.resetConfirmSecondMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.resetConfirmSecondAction),
          ),
        ],
      ),
    );

    if (secondConfirmed == true) {
      await appState.resetProgress();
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        // 1. RankProgressCard + 6-Tier Rank Ladder
        RankProgressCard(
          progress: progress,
          strings: strings,
          totalQuestions: appState.questions.length,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: AppTheme.signalAmber,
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
                for (
                  var i = 0;
                  i < FlashcardEngine.ranks.length;
                  i++
                ) ...<Widget>[
                  if (i > 0) const SizedBox(height: 8),
                  _RankLadderRow(
                    rankLevel: FlashcardEngine.ranks[i].level,
                    title: FlashcardEngine.ranks[i].title.of(strings.locale),
                    minXp: FlashcardEngine.ranks[i].minXp,
                    isCurrent:
                        FlashcardEngine.ranks[i].level == currentRank.level,
                    isUnlocked: progress.xp >= FlashcardEngine.ranks[i].minXp,
                    strings: strings,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Per-Topic Mastery across all 8 TopicId.values
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.bar_chart_rounded,
                      color: AppTheme.belgianBlue,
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
        ),
        const SizedBox(height: 16),

        // 3. Past 50-question Exam History
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.history_edu_rounded,
                      color: AppTheme.belgianBlue,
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
                      color: AppTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.cardBorder),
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
        ),
        const SizedBox(height: 16),

        // 4. About & Support Card (Active ruleset version + Buy Me a Coffee)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.gavel_rounded,
                      color: AppTheme.belgianBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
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
                    color: AppTheme.belgianBlueSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.verified_outlined,
                        size: 15,
                        color: AppTheme.belgianBlue,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          strings.rulesetBadgeLabel(
                            AppStrings.activeRulesetVersion,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.belgianBlue,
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
        ),
        const SizedBox(height: 16),

        // 5. Reset Progress behind double confirmation
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _confirmAndResetProgress(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.dangerRed,
              side: const BorderSide(color: AppTheme.dangerRed, width: 1.5),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            label: Text(strings.resetProgressButton),
          ),
        ),
      ],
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
    final bgColor = isCurrent
        ? AppTheme.belgianBlueSoft
        : (isUnlocked ? AppTheme.safeGreenSoft : AppTheme.surfaceBg);
    final borderColor = isCurrent
        ? AppTheme.belgianBlue
        : (isUnlocked ? const Color(0xFFBBF7D0) : AppTheme.cardBorder);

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
                ? AppTheme.belgianBlue
                : (isUnlocked ? AppTheme.safeGreen : const Color(0xFF94A3B8)),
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
                        color: isCurrent
                            ? AppTheme.belgianBlue
                            : AppTheme.inkMuted,
                      ),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isCurrent
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isUnlocked
                            ? AppTheme.inkDark
                            : AppTheme.inkMuted,
                      ),
                    ),
                  ],
                ),
                if (isCurrent)
                  Text(
                    strings.currentRankBadge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.belgianBlue,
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
              color: isCurrent ? AppTheme.belgianBlue : AppTheme.inkMuted,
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
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$mastered / $total',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.inkMuted,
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
                ? AppTheme.safeGreen
                : AppTheme.belgianBlue,
            backgroundColor: const Color(0xFFE2E8F0),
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
    final statusColor = summary.passed
        ? AppTheme.safeGreen
        : AppTheme.dangerRed;
    final statusBg = summary.passed
        ? AppTheme.safeGreenSoft
        : AppTheme.dangerRedSoft;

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
