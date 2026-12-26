import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/exam_models.dart';
import '../../data/models/question.dart';
import '../../domain/flashcard_engine.dart';
import '../../domain/readiness_calculator.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';
import '../widgets/locale_segmented_pill.dart';
import '../widgets/rank_progress_card.dart';

/// Compile-time flag stripping external tip/donation links in store builds.
const bool kStoreRelease = bool.fromEnvironment(
  'STORE_RELEASE',
  defaultValue: false,
);

/// Displays rank ladder, Exam Readiness, Daily Goal selector, Appearance
/// selector (System/Light/Dark), per-topic mastery across all 8 Belgian theory
/// categories, past 50-question exam history, active ruleset & Privacy Policy
/// (plus Buy Me a Coffee outside store builds), and double-confirmed reset.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.appState,
    this.onLaunchSupportUrl,
    this.showExternalSupport,
    this.onLaunchPrivacyUrl,
    this.onLaunchSourceUrl,
  });

  final AppState appState;
  final VoidCallback? onLaunchSupportUrl;
  final bool? showExternalSupport;
  final VoidCallback? onLaunchPrivacyUrl;
  final ValueChanged<Uri>? onLaunchSourceUrl;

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

  Future<void> _handlePrivacyTap() async {
    if (onLaunchPrivacyUrl != null) {
      onLaunchPrivacyUrl!();
      return;
    }
    try {
      await launchUrl(
        Uri.parse(AppStrings.privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Ignore platform or headless URL launcher errors.
    }
  }

  Future<void> _handleSourceTap(Uri uri) async {
    if (onLaunchSourceUrl != null) {
      onLaunchSourceUrl!(uri);
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
    final readiness = appState.readiness;
    final currentRank = FlashcardEngine.rankForXp(progress.xp);
    final shouldShowExternalSupport = showExternalSupport ?? !kStoreRelease;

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

    final readinessCard = _ExamReadinessCard(
      readiness: readiness,
      recentExams: sortedHistory.take(3).toList(growable: false),
      strings: strings,
    );

    final dailyGoalCard = _DailyGoalSelectorCard(
      readiness: readiness,
      strings: strings,
      onSelect: appState.setDailyGoalTarget,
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
                Expanded(
                  child: Text(
                    strings.rankLadderTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < FlashcardEngine.ranks.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: colors.border),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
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
                        Icons.offline_pin_rounded,
                        size: 15,
                        color: colors.greenText,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        strings.offlineReadyBadge,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: colors.greenText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.cardElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.tag_rounded,
                        size: 14,
                        color: colors.inkMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        strings.appVersionBadgeLabel(
                          AppStrings.appVersionLabel,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.inkMuted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              strings.legalBaselineNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            _OfficialSourcesSection(
              strings: strings,
              onLaunchSource: _handleSourceTap,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _handlePrivacyTap,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  foregroundColor: colors.primaryText,
                  side: BorderSide(color: colors.primaryBorder, width: 1.25),
                ),
                icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                label: Text(strings.privacyPolicyButton),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            if (shouldShowExternalSupport) ...<Widget>[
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
            ] else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.code_rounded,
                      size: 18,
                      color: colors.primaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.storeOpenSourceNote,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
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
                        readinessCard,
                        const SizedBox(height: 16),
                        dailyGoalCard,
                        const SizedBox(height: 16),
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
              readinessCard,
              const SizedBox(height: 16),
              dailyGoalCard,
              const SizedBox(height: 16),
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

class _OfficialSourcesSection extends StatelessWidget {
  const _OfficialSourcesSection({
    required this.strings,
    required this.onLaunchSource,
  });

  final AppStrings strings;
  final ValueChanged<Uri> onLaunchSource;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final sources = <(String, String)>[
      (strings.officialSourceJustelTitle, AppStrings.officialSourceJustelUrl),
      (strings.officialSourceSpfTitle, AppStrings.officialSourceSpfUrl),
      (
        strings.officialSourceBrusselsTitle,
        AppStrings.officialSourceBrusselsUrl,
      ),
      (
        strings.officialSourceFlandersTitle,
        AppStrings.officialSourceFlandersUrl,
      ),
      (
        strings.officialSourceWalloniaTitle,
        AppStrings.officialSourceWalloniaUrl,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.account_balance_outlined,
                size: 17,
                color: colors.primaryText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.officialSourcesTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            strings.officialSourcesDisclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < sources.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: colors.border),
            _OfficialSourceTile(
              title: sources[i].$1,
              url: sources[i].$2,
              onTap: onLaunchSource,
            ),
          ],
        ],
      ),
    );
  }
}

class _OfficialSourceTile extends StatelessWidget {
  const _OfficialSourceTile({
    required this.title,
    required this.url,
    required this.onTap,
  });

  final String title;
  final String url;
  final ValueChanged<Uri> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final uri = Uri.parse(url);

    return Semantics(
      link: true,
      button: true,
      label: '$title (${uri.host})',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onTap(uri),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.public_rounded,
                    size: 16,
                    color: colors.primaryText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          uri.host,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: colors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 15,
                    color: colors.inkMuted,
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

class _ExamReadinessCard extends StatelessWidget {
  const _ExamReadinessCard({
    required this.readiness,
    required this.recentExams,
    required this.strings,
  });

  final ExamReadiness readiness;
  final List<ExamSummary> recentExams;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final scorePct = (readiness.score * 100).round();
    final masteryPct = (readiness.overallMastery * 100).round();
    final accentColor = readiness.isReady ? colors.green : colors.primaryAccent;
    final badgeBg = readiness.isReady ? colors.greenSoft : colors.amberSoft;
    final badgeBorder = readiness.isReady
        ? colors.greenBorder
        : colors.amberBorder;
    final badgeFg = readiness.isReady ? colors.greenText : colors.amberText;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.readinessTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: badgeBorder),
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
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 68,
                        height: 68,
                        child: CircularProgressIndicator(
                          value: readiness.score,
                          strokeWidth: 7,
                          color: accentColor,
                          backgroundColor: colors.progressTrack,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Text(
                        '$scorePct%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.ink,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        strings.readinessSummary(
                          readiness.recentPasses,
                          readiness.recentTotal,
                          masteryPct,
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (var i = 0; i < 3; i++)
                            _RecentExamChip(
                              summary: i < recentExams.length
                                  ? recentExams[i]
                                  : null,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (readiness.weakestTopic != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.my_location_rounded,
                      size: 15,
                      color: colors.amberText,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${strings.topicTitle(readiness.weakestTopic!)} '
                        '(${(readiness.weakestTopicMastery * 100).round()}%)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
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
          ],
        ),
      ),
    );
  }
}

class _RecentExamChip extends StatelessWidget {
  const _RecentExamChip({required this.summary});

  final ExamSummary? summary;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final entry = summary;
    if (entry == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: colors.canvas,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          '—/50',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: colors.inkMuted,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      );
    }

    final bg = entry.passed ? colors.greenSoft : colors.redSoft;
    final border = entry.passed ? colors.greenBorder : colors.redBorder;
    final fg = entry.passed ? colors.greenText : colors.redText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            entry.passed ? Icons.check_rounded : Icons.close_rounded,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 3),
          Text(
            '${entry.score}/50',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: fg,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyGoalSelectorCard extends StatelessWidget {
  const _DailyGoalSelectorCard({
    required this.readiness,
    required this.strings,
    required this.onSelect,
  });

  static const List<int> _targets = <int>[10, 15, 20, 30];

  final ExamReadiness readiness;
  final AppStrings strings;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final reached = readiness.dailyCardsToday >= readiness.dailyGoalTarget;
    final target = readiness.dailyGoalTarget <= 0
        ? 1
        : readiness.dailyGoalTarget;
    final fraction = (readiness.dailyCardsToday / target).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.dailyGoalTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (reached)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.greenSoft,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colors.greenBorder),
                    ),
                    child: Text(
                      strings.dailyGoalReached,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: colors.greenText,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              strings.dailyGoalProgress(
                readiness.dailyCardsToday,
                readiness.dailyGoalTarget,
              ),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: reached ? colors.greenText : colors.ink,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 7,
                color: reached ? colors.green : colors.primaryAccent,
                backgroundColor: colors.progressTrack,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.cardElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: <Widget>[
                  for (var i = 0; i < _targets.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: _GoalTargetButton(
                        value: _targets[i],
                        selected: readiness.dailyGoalTarget == _targets[i],
                        onTap: () => onSelect(_targets[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalTargetButton extends StatelessWidget {
  const _GoalTargetButton({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final int value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: selected ? colors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected ? colors.border : Colors.transparent,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7.5),
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? colors.ink : colors.inkMuted,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: colors.cardElevated,
                  borderRadius: BorderRadius.circular(10),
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
                    const SizedBox(width: 3),
                    Expanded(
                      child: _ThemeOptionButton(
                        icon: Icons.light_mode_rounded,
                        label: strings.themeLight,
                        selected: themeMode == ThemeMode.light,
                        onTap: () => onSelect(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: 3),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: selected ? colors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected ? colors.border : Colors.transparent,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? colors.primaryText : colors.inkMuted,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? colors.ink : colors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrent ? colors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isCurrent
                ? Icons.stars_rounded
                : (isUnlocked
                      ? Icons.check_circle_rounded
                      : Icons.lock_outline_rounded),
            size: 18,
            color: isCurrent
                ? colors.primaryText
                : (isUnlocked ? colors.greenText : colors.inkMuted),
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
                        fontWeight: FontWeight.w700,
                        color: isCurrent ? colors.primaryText : colors.inkMuted,
                      ),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isCurrent
                            ? FontWeight.w700
                            : FontWeight.w500,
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
                      fontWeight: FontWeight.w600,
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
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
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
            minHeight: 6,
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
