import 'package:flutter/material.dart';

import '../../../data/models/user_progress.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import '../../widgets/locale_segmented_pill.dart';
import 'flashcard_play_screen.dart';

/// End-of-round arcade summary displaying accuracy ring, XP + round bonus,
/// best combo, conditional rank-up celebration, and instant missed-cards drill.
class FlashcardSummaryScreen extends StatelessWidget {
  const FlashcardSummaryScreen({
    super.key,
    required this.deckTitle,
    required this.totalCards,
    required this.correctCount,
    required this.maxCombo,
    required this.xpEarned,
    required this.roundBonusXp,
    required this.previousRank,
    required this.newRank,
    required this.missedInRound,
    required this.appState,
    this.onPlayAgain,
  });

  final String deckTitle;
  final int totalCards;
  final int correctCount;
  final int maxCombo;
  final int xpEarned;
  final int roundBonusXp;
  final PlayerRank previousRank;
  final PlayerRank newRank;
  final List<ExamQuestionItem> missedInRound;
  final AppState appState;
  final VoidCallback? onPlayAgain;

  void _launchMissedInRound(BuildContext context) {
    if (missedInRound.isEmpty) {
      return;
    }
    final missedQuestions = missedInRound
        .map((item) => item.question)
        .toList(growable: false);
    final navigator = Navigator.of(context);

    void openDrill({required bool replace}) {
      if (!navigator.mounted) {
        return;
      }
      final drillDeck = FlashcardEngine.buildFlashcardDeck(
        pool: missedQuestions,
        progress: appState.progress,
      );
      if (drillDeck.isEmpty) {
        return;
      }
      final route = PlatformAdaptive.adaptivePageRoute<void>(
        context: navigator.context,
        builder: (_) => FlashcardPlayScreen(
          deck: drillDeck,
          deckTitle: appState.strings.missedDeckTitle(drillDeck.length),
          appState: appState,
          onReplay: () => openDrill(replace: true),
        ),
      );
      if (replace) {
        navigator.pushReplacement(route);
      } else {
        navigator.push(route);
      }
    }

    openDrill(replace: true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final strings = appState.strings;
        final colors = AppColors.of(context);
        final accuracyFraction = totalCards <= 0
            ? 0.0
            : (correctCount / totalCards).clamp(0.0, 1.0);
        final accuracyPercent = (accuracyFraction * 100).round();
        final isPerfect = totalCards > 0 && correctCount == totalCards;
        final totalXpEarned = xpEarned + roundBonusXp;
        final didRankUp = newRank.level > previousRank.level;

        final Color ringColor = isPerfect
            ? colors.green
            : (accuracyPercent >= 70 ? colors.primaryAccent : colors.amber);

        final windowWidth = MediaQuery.sizeOf(context).width;
        final isWide = windowWidth >= 840;
        final contentWidth =
            isWide ? AppTheme.maxStudyWidth : AppTheme.maxContentWidth;

        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            bottom: const BelgianTricolorBar(height: 3),
            leading: IconButton(
              icon: Icon(PlatformAdaptive.backIcon(context)),
              tooltip: strings.backToDecksButton,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text(
              strings.roundSummaryTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colors.ink,
              ),
            ),
            actions: <Widget>[
              LocaleSegmentedPill(
                currentLocale: appState.locale,
                onSelect: appState.setLocale,
                compact: true,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      fit: FlexFit.loose,
                      child: SingleChildScrollView(
                        physics: PlatformAdaptive.scrollPhysics(context),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Deck title header tag
                            Center(
                              child: Container(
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
                                  deckTitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: colors.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Rank-Up Celebration Banner
                            if (didRankUp) ...<Widget>[
                              _RankUpBanner(
                                previousRank: previousRank,
                                newRank: newRank,
                                strings: strings,
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Accuracy Hero Card
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: <Widget>[
                                    SizedBox(
                                      width: 108,
                                      height: 108,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: <Widget>[
                                          SizedBox(
                                            width: 108,
                                            height: 108,
                                            child: CircularProgressIndicator(
                                              value: accuracyFraction,
                                              strokeWidth: 7,
                                              strokeCap: StrokeCap.round,
                                              backgroundColor:
                                                  colors.progressTrack,
                                              color: ringColor,
                                            ),
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Text(
                                                '$accuracyPercent%',
                                                style: TextStyle(
                                                  fontSize: 25,
                                                  fontWeight: FontWeight.w900,
                                                  color: ringColor,
                                                  height: 1.05,
                                                  fontFeatures:
                                                      const <FontFeature>[
                                                        FontFeature
                                                            .tabularFigures(),
                                                      ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                strings.cardCounter(
                                                  correctCount,
                                                  totalCards,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: colors.inkMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      strings.accuracyLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    if (isPerfect) ...<Widget>[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.greenSoft,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: colors.greenBorder,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 16,
                                              color: colors.green,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                strings.perfectRoundBadge,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: colors.greenText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),

                                    // Total XP & Max Combo hairline-divided strip
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.cardElevated,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: colors.border,
                                        ),
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: _SummaryStatCell(
                                              icon: Icons.bolt_rounded,
                                              iconColor: colors.greenText,
                                              label: strings.xpEarnedLabel,
                                              value: '+$totalXpEarned XP',
                                            ),
                                          ),
                                          Container(
                                            width: 1,
                                            height: 36,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            color: colors.border,
                                          ),
                                          Expanded(
                                            child: _SummaryStatCell(
                                              icon: Icons
                                                  .local_fire_department_rounded,
                                              iconColor: colors.amberText,
                                              label: strings.maxComboLabel,
                                              value:
                                                  '$maxCombo (${strings.comboMultiplierBadge(FlashcardEngine.multiplierForStreak(maxCombo))})',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Round Completion Bonus Badge
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isPerfect
                                            ? colors.greenSoft
                                            : colors.primarySoft,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isPerfect
                                              ? colors.greenBorder
                                              : colors.primaryBorder,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          Icon(
                                            isPerfect
                                                ? Icons.stars_rounded
                                                : Icons.verified_rounded,
                                            size: 16,
                                            color: isPerfect
                                                ? colors.greenText
                                                : colors.primaryText,
                                          ),
                                          const SizedBox(width: 7),
                                          Flexible(
                                            child: Text(
                                              strings.roundCompletionBonusLabel(
                                                roundBonusXp,
                                              ),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: isPerfect
                                                    ? colors.greenText
                                                    : colors.primaryText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Pinned Action Buttons Footer
                    Container(
                      width: double.infinity,
                      margin: isWide
                          ? const EdgeInsets.fromLTRB(16, 0, 16, 14)
                          : EdgeInsets.zero,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: isWide
                            ? BorderRadius.circular(16)
                            : BorderRadius.zero,
                        border: isWide
                            ? Border.all(color: colors.border, width: 1)
                            : Border(
                                top: BorderSide(color: colors.border, width: 1),
                              ),
                      ),
                      child: isWide
                          ? Row(
                              children: <Widget>[
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context).maybePop(),
                                    icon: Icon(
                                      PlatformAdaptive.backIcon(context),
                                      size: 19,
                                    ),
                                    label: Text(strings.backToDecksButton),
                                  ),
                                ),
                                if (onPlayAgain != null) ...<Widget>[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: onPlayAgain,
                                      icon: const Icon(
                                        Icons.refresh_rounded,
                                        size: 20,
                                      ),
                                      label: Text(strings.playAgainButton),
                                    ),
                                  ),
                                ],
                                if (missedInRound.isNotEmpty) ...<Widget>[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          _launchMissedInRound(context),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFD97706),
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(
                                        Icons.replay_rounded,
                                        size: 20,
                                      ),
                                      label: Text(
                                        strings.drillMissedCardsButton(
                                          missedInRound.length,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (missedInRound.isNotEmpty) ...<Widget>[
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _launchMissedInRound(context),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFFD97706),
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(
                                      Icons.replay_rounded,
                                      size: 20,
                                    ),
                                    label: Text(
                                      strings.drillMissedCardsButton(
                                        missedInRound.length,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (onPlayAgain != null) ...<Widget>[
                                  FilledButton.icon(
                                    onPressed: onPlayAgain,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 20,
                                    ),
                                    label: Text(strings.playAgainButton),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  icon: Icon(
                                    PlatformAdaptive.backIcon(context),
                                    size: 19,
                                  ),
                                  label: Text(strings.backToDecksButton),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RankUpBanner extends StatelessWidget {
  const _RankUpBanner({
    required this.previousRank,
    required this.newRank,
    required this.strings,
  });

  final PlayerRank previousRank;
  final PlayerRank newRank;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final prevTitle = previousRank.title.of(strings.locale);
    final nextTitle = newRank.title.of(strings.locale);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: 1.0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        decoration: BoxDecoration(
          color: colors.amberSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.amberBorder, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            children: <Widget>[
              Container(width: 3.5, color: colors.amber),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.emoji_events_rounded,
                        color: colors.amberText,
                        size: 22,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              strings.rankUpCelebration(nextTitle),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.amberText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${strings.levelBadge(previousRank.level)} $prevTitle → '
                              '${strings.levelBadge(newRank.level)} $nextTitle',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.amberText.withValues(alpha: 0.88),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _SummaryStatCell extends StatelessWidget {
  const _SummaryStatCell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: colors.inkMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: colors.ink,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
