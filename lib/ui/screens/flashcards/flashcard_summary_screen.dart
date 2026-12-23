import 'package:flutter/material.dart';

import '../../../data/models/question.dart';
import '../../../data/models/user_progress.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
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
      final route = MaterialPageRoute<void>(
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
        final accuracyFraction = totalCards <= 0
            ? 0.0
            : (correctCount / totalCards).clamp(0.0, 1.0);
        final accuracyPercent = (accuracyFraction * 100).round();
        final isPerfect = totalCards > 0 && correctCount == totalCards;
        final totalXpEarned = xpEarned + roundBonusXp;
        final didRankUp = newRank.level > previousRank.level;

        final Color ringColor = isPerfect
            ? AppTheme.safeGreen
            : (accuracyPercent >= 70
                  ? AppTheme.belgianBlue
                  : AppTheme.signalAmber);

        return Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppTheme.cardBorder),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: strings.backToDecksButton,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text(
              strings.roundSummaryTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.inkDark,
              ),
            ),
            actions: <Widget>[
              _CompactLocalePill(
                currentLocale: appState.locale,
                onSelect: appState.setLocale,
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      fit: FlexFit.loose,
                      child: SingleChildScrollView(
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
                                  color: AppTheme.belgianBlueSoft,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Text(
                                  deckTitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.belgianBlue,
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
                                              backgroundColor: const Color(
                                                0xFFE2E8F0,
                                              ),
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
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                strings.cardCounter(
                                                  correctCount,
                                                  totalCards,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.inkMuted,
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
                                          color: AppTheme.safeGreenSoft,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF86EFAC),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            const Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 16,
                                              color: AppTheme.safeGreen,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                strings.perfectRoundBadge,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF15803D),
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
                                            iconColor: AppTheme.safeGreen,
                                            backgroundColor:
                                                AppTheme.safeGreenSoft,
                                            borderColor: const Color(
                                              0xFFBBF7D0,
                                            ),
                                            label: strings.xpEarnedLabel,
                                            value: '+$totalXpEarned XP',
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _SummaryStatTile(
                                            icon: Icons
                                                .local_fire_department_rounded,
                                            iconColor: const Color(0xFFD97706),
                                            backgroundColor:
                                                AppTheme.signalAmberSoft,
                                            borderColor: const Color(
                                              0xFFFDE68A,
                                            ),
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
                                            ? AppTheme.safeGreenSoft
                                            : AppTheme.belgianBlueSoft,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isPerfect
                                              ? const Color(0xFFBBF7D0)
                                              : const Color(0xFFBFDBFE),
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
                                                ? AppTheme.safeGreen
                                                : AppTheme.belgianBlue,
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
                                                    ? const Color(0xFF15803D)
                                                    : AppTheme.belgianBlue,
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
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: AppTheme.cardBorder, width: 1),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (missedInRound.isNotEmpty) ...<Widget>[
                            FilledButton.icon(
                              onPressed: () => _launchMissedInRound(context),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFD97706),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.replay_rounded, size: 20),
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
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                              label: Text(strings.playAgainButton),
                            ),
                            const SizedBox(height: 8),
                          ],
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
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
          color: AppTheme.signalAmberSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.signalAmber, width: 2.0),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppTheme.signalAmber.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFFB45309),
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
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF78350F),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${strings.levelBadge(previousRank.level)} $prevTitle → '
                    '${strings.levelBadge(newRank.level)} $nextTitle',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF92400E),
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
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkMuted,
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
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppTheme.inkDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactLocalePill extends StatelessWidget {
  const _CompactLocalePill({
    required this.currentLocale,
    required this.onSelect,
  });

  final AppLocale currentLocale;
  final ValueChanged<AppLocale> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _LocaleSegment(
            code: 'FR',
            selected: currentLocale == AppLocale.fr,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _LocaleSegment(
            code: 'NL',
            selected: currentLocale == AppLocale.nl,
            onTap: () => onSelect(AppLocale.nl),
          ),
        ],
      ),
    );
  }
}

class _LocaleSegment extends StatelessWidget {
  const _LocaleSegment({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.belgianBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
