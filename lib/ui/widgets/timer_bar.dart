import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 15-second per-question countdown bar with Belgian traffic-signal color shifts.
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
    final activeColor = colorForRemaining(remainingSeconds);
    final fraction = totalSeconds <= 0
        ? 0.0
        : (remainingSeconds / totalSeconds).clamp(0.0, 1.0).toDouble();
    final displaySeconds = remainingSeconds <= 0 ? 0 : remainingSeconds.ceil();

    return Row(
      children: <Widget>[
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 10,
              color: activeColor,
              backgroundColor: activeColor.withValues(alpha: 0.16),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: activeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: activeColor.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.timer_outlined, size: 15, color: activeColor),
              const SizedBox(width: 4),
              Text(
                '${displaySeconds}s',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
