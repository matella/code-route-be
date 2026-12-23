import 'package:flutter/material.dart';

import '../../data/models/user_progress.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Belgian highway-sign hero card displaying player rank, XP progress,
/// daily study streak, and overall question-bank mastery.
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

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[Color(0xFF1D4ED8), Color(0xFF0F2B5B)]
              : const <Color>[AppTheme.belgianBlue, AppTheme.belgianBlueDeep],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (isDark ? Colors.black : AppTheme.belgianBlue).withValues(
              alpha: isDark ? 0.36 : 0.22,
            ),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.26),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.signalAmber,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    strings.levelBadge(currentRank.level),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.inkDark,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        currentRank.title.of(strings.locale),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextRankCaption,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.86),
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: AppTheme.signalAmber,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        strings.xpAmount(progress.xp),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rankFraction,
                minHeight: 9,
                color: AppTheme.signalAmber,
                backgroundColor: Colors.white.withValues(alpha: 0.20),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _StatChip(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFFB923C),
                  label: strings.streakDays(progress.dailyStreak),
                ),
                _StatChip(
                  icon: Icons.verified_rounded,
                  iconColor: const Color(0xFF4ADE80),
                  label: strings.masteryPercent(masteryPercent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
