import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 15-second per-question countdown bar with Belgian traffic-signal color shifts
/// and a subtle urgency pulse in the final 3 seconds.
class TimerBar extends StatelessWidget {
  const TimerBar({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  final num remainingSeconds;
  final num totalSeconds;

  static Color colorForRemaining(num remainingSeconds) {
    if (remainingSeconds > 5) {
      return AppTheme.belgianBlue;
    }
    if (remainingSeconds > 3) {
      return AppTheme.signalAmber;
    }
    return AppTheme.dangerRed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rawColor = colorForRemaining(remainingSeconds);
    final activeColor = isDark && remainingSeconds > 5
        ? AppColors.dark.primaryAccent
        : rawColor;
    final fraction = totalSeconds <= 0
        ? 0.0
        : (remainingSeconds / totalSeconds).clamp(0.0, 1.0).toDouble();
    final displaySeconds = remainingSeconds <= 0 ? 0 : remainingSeconds.ceil();
    final isUrgent = displaySeconds >= 1 && displaySeconds <= 3;

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: isDark ? 0.18 : 0.09),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: activeColor.withValues(alpha: isDark ? 0.45 : 0.28),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.timer_outlined, size: 13.5, color: activeColor),
          const SizedBox(width: 4),
          Text(
            '${displaySeconds}s',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: activeColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    final animatedBadge = isUrgent
        ? TweenAnimationBuilder<double>(
            key: ValueKey<int>(displaySeconds),
            tween: Tween<double>(begin: 1.08, end: 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: badge,
          )
        : badge;

    return Row(
      children: <Widget>[
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              color: activeColor,
              backgroundColor: activeColor.withValues(
                alpha: isDark ? 0.22 : 0.14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        animatedBadge,
      ],
    );
  }
}
