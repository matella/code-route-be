import 'package:flutter/material.dart';

import '../../data/models/user_progress.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'locale_segmented_pill.dart';

/// Clean architectural Driver Dossier header displaying level badge, rank title,
/// thin cobalt progress bar, and a hairline-divided 3-stat telemetry strip
/// (`XP | Streak | Mastery`). Zero heavy gradients or drop shadows.
class RankProgressCard extends StatelessWidget {
  const RankProgressCard({
    super.key,
    required this.progress,
    required this.strings,
    required this.totalQuestions,
  });

  final UserProgress progress;
  final AppStrings strings;
  final int totalQuestions;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final currentRank = FlashcardEngine.rankForXp(progress.xp);
    final nextRank = FlashcardEngine.nextRankForXp(progress.xp);

    final double rankFraction;
    final String nextRankCaption;
    if (nextRank == null) {
      rankFraction = 1.0;
      nextRankCaption = strings.maxRankReached;
    } else {
      final span = nextRank.minXp - currentRank.minXp;
      rankFraction = span <= 0
          ? 1.0
          : ((progress.xp - currentRank.minXp) / span).clamp(0.0, 1.0);
      nextRankCaption = strings.xpToNextRank(nextRank.minXp - progress.xp);
    }

    final safeMastered = totalQuestions <= 0
        ? 0
        : progress.masteredQuestionIds.length.clamp(0, totalQuestions);
    final masteryPercent = totalQuestions <= 0
        ? 0
        : ((safeMastered * 100) / totalQuestions).round();

    final levelBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colors.primaryBorder, width: 1),
      ),
      child: Text(
        strings.levelBadge(currentRank.level),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.25,
          color: colors.primaryText,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );

    final progressBar = ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: rankFraction,
        minHeight: 5,
        color: colors.primaryAccent,
        backgroundColor: colors.progressTrack,
      ),
    );

    final telemetryStrip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: colors.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: _TelemetryMetric(
              icon: Icons.bolt_rounded,
              iconColor: colors.primaryText,
              label: strings.xpAmount(progress.xp),
              textColor: colors.ink,
            ),
          ),
          _verticalDivider(colors),
          Expanded(
            flex: 4,
            child: _TelemetryMetric(
              icon: Icons.local_fire_department_rounded,
              iconColor: colors.amberText,
              label: strings.streakDays(progress.dailyStreak),
              textColor: colors.ink,
            ),
          ),
          _verticalDivider(colors),
          Expanded(
            flex: 5,
            child: _TelemetryMetric(
              icon: Icons.verified_rounded,
              iconColor: colors.greenText,
              label: strings.masteryPercent(masteryPercent),
              textColor: colors.ink,
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(height: 3, color: colors.primaryAccent),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 640) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                levelBadge,
                                const SizedBox(width: 8),
                                const BelgianTricolorMark(),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    nextRankCaption,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: colors.inkMuted,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentRank.title.of(strings.locale),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.55,
                                color: colors.ink,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 11),
                            progressBar,
                          ],
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 5,
                        child: telemetryStrip,
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        levelBadge,
                        const SizedBox(width: 8),
                        const BelgianTricolorMark(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentRank.title.of(strings.locale),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.45,
                        color: colors.ink,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      nextRankCaption,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: colors.inkMuted,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    progressBar,
                    const SizedBox(height: 12),
                    telemetryStrip,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider(AppColors colors) {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: colors.border,
    );
  }
}

class _TelemetryMetric extends StatelessWidget {
  const _TelemetryMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13.5, color: iconColor),
          const SizedBox(width: 3.5),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
