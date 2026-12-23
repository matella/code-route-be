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
        final isCupertino = PlatformAdaptive.isCupertino(context);

        return Scaffold(
          appBar: AppBar(
            centerTitle: isCupertino,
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
                            // Deck title header pill
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primarySoft,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: colors.primaryBorder,
                                  ),
                                ),
                                child: Text(
                                  deckTitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: colors.primaryText,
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
                                      width: 112,
                                      height: 112,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: <Widget>[
                                          SizedBox(
                                            width: 112,
                                            height: 112,
                                            child: CircularProgressIndicator(
                                              value: accuracyFraction,
                                              strokeWidth: 10,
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

                                    // Total XP & Max Combo stat tiles
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: _SummaryStatTile(
                                            icon: Icons.bolt_rounded,
                                            iconColor: colors.green,
                                            backgroundColor: colors.greenSoft,
                                            borderColor: colors.greenBorder,
                                            label: strings.xpEarnedLabel,
                                            value: '+$totalXpEarned XP',
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _SummaryStatTile(
                                            icon: Icons
                                                .local_fire_department_rounded,
                                            iconColor: colors.amber,
                                            backgroundColor: colors.amberSoft,
                                            borderColor: colors.amberBorder,
                                            label: strings.maxComboLabel,
                                            value:
                                                '$maxCombo (${strings.comboMultiplierBadge(FlashcardEngine.multiplierForStreak(maxCombo))})',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Round Completion Bonus Badge
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isPerfect
                                            ? colors.greenSoft
                                            : colors.primarySoft,
                                        borderRadius: BorderRadius.circular(12),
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
                                            size: 18,
                                            color: isPerfect
                                                ? colors.green
                                                : colors.primaryText,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              strings.roundCompletionBonusLabel(
                                                roundBonusXp,
                                              ),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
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
      tween: Tween<double>(begin: 0.92, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.amberSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.amber, width: 2.0),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colors.amber.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emoji_events_rounded,
                color: colors.amberText,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    strings.rankUpCelebration(nextTitle),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: colors.amberText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${strings.levelBadge(previousRank.level)} $prevTitle → '
                    '${strings.levelBadge(newRank.level)} $nextTitle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.amberText.withValues(alpha: 0.9),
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

class _SummaryStatTile extends StatelessWidget {
  const _SummaryStatTile({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 17, color: iconColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: colors.ink,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
