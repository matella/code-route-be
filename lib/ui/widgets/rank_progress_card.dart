import 'package:flutter/material.dart';

import '../../data/models/user_progress.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Single-surface Belgian Cobalt hero banner displaying player rank, tabular XP,
/// clean progress bar, and an integrated 2-column Bento metric bar (no double-nested box).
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.signalAmber,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        strings.levelBadge(currentRank.level),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          color: AppTheme.inkDark,
        ),
      ),
    );

    final xpPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.bolt_rounded,
            size: 15,
            color: AppTheme.signalAmber,
          ),
          const SizedBox(width: 3),
          Text(
            strings.xpAmount(progress.xp),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    final progressBar = ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: rankFraction,
        minHeight: 7,
        color: AppTheme.signalAmber,
        backgroundColor: Colors.white.withValues(alpha: 0.18),
      ),
    );

    final metricBar = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _BentoMetric(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFFB923C),
              label: strings.streakDays(progress.dailyStreak),
            ),
          ),
          Container(
            width: 1,
            height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: Colors.white.withValues(alpha: 0.18),
          ),
          Expanded(
            child: _BentoMetric(
              icon: Icons.verified_rounded,
              iconColor: const Color(0xFF4ADE80),
              label: strings.masteryPercent(masteryPercent),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[Color(0xFF1A3A73), Color(0xFF112244)]
              : const <Color>[Color(0xFF0A5CC0), Color(0xFF003B82)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? const Color(0xFF2B5298)
              : const Color(0xFF1E6CCF).withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (isDark ? Colors.black : AppTheme.belgianBlue).withValues(
              alpha: isDark ? 0.42 : 0.20,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 640) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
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
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                nextRankCaption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.80),
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          currentRank.title.of(strings.locale),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 14),
                        progressBar,
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        xpPill,
                        const SizedBox(height: 14),
                        metricBar,
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  levelBadge,
                  const Spacer(),
                  xpPill,
                ],
              ),
              const SizedBox(height: 12),
              Text(
                currentRank.title.of(strings.locale),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nextRankCaption,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.78),
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              progressBar,
              const SizedBox(height: 14),
              metricBar,
            ],
          );
        },
      ),
    );
  }
}

class _BentoMetric extends StatelessWidget {
  const _BentoMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
