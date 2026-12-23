import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Compact road-sign inspired pill indicating whether a rule applies across
/// all of Belgium or specifically to Brussels, Wallonia, or Flanders.
class RegionBadge extends StatelessWidget {
  const RegionBadge({super.key, required this.region, required this.strings});

  final RegionCode region;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(region);
    final label = strings.regionLabel(region);

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: style.border, width: 1.25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(style.icon, size: 15, color: style.iconColor),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: style.foreground,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static _RegionBadgeStyle _styleFor(RegionCode region) {
    return switch (region) {
      RegionCode.all => const _RegionBadgeStyle(
        background: AppTheme.belgianBlueSoft,
        border: Color(0xFFBFDBFE),
        foreground: AppTheme.belgianBlue,
        iconColor: AppTheme.belgianBlue,
        icon: Icons.public_rounded,
      ),
      RegionCode.brussels => const _RegionBadgeStyle(
        background: Color(0xFFEEF2FF),
        border: Color(0xFFC7D2FE),
        foreground: Color(0xFF3730A3),
        iconColor: Color(0xFF4338CA),
        icon: Icons.local_florist_rounded,
      ),
      RegionCode.wallonia => const _RegionBadgeStyle(
        background: Color(0xFFFEF2F2),
        border: Color(0xFFFECACA),
        foreground: Color(0xFFB91C1C),
        iconColor: Color(0xFFDC2626),
        icon: Icons.shield_rounded,
      ),
      RegionCode.flanders => const _RegionBadgeStyle(
        background: Color(0xFFFEF3C7),
        border: AppTheme.signalAmber,
        foreground: Color(0xFF1E293B),
        iconColor: Color(0xFFB45309),
        icon: Icons.emoji_flags_rounded,
      ),
    };
  }
}

class _RegionBadgeStyle {
  const _RegionBadgeStyle({
    required this.background,
    required this.border,
    required this.foreground,
    required this.iconColor,
    required this.icon,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final Color iconColor;
  final IconData icon;
}
