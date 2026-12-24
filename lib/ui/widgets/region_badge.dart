import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Refined editorial tag indicating whether a rule applies across all of
/// Belgium or specifically to Brussels, Wallonia, or Flanders.
///
/// Deliberately avoids `Flexible` so it works safely inside unconstrained
/// `Row` / `IntrinsicWidth` / horizontal scroll containers.
class RegionBadge extends StatelessWidget {
  const RegionBadge({super.key, required this.region, required this.strings});

  final RegionCode region;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _styleFor(region, isDark: isDark);
    final label = strings.regionLabel(region);

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: style.border, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(style.icon, size: 13, color: style.iconColor),
            const SizedBox(width: 4.5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: style.foreground,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static _RegionBadgeStyle _styleFor(
    RegionCode region, {
    required bool isDark,
  }) {
    if (isDark) {
      return switch (region) {
        RegionCode.all => const _RegionBadgeStyle(
          background: Color(0xFF132038),
          border: Color(0xFF233E6E),
          foreground: Color(0xFF93C5FD),
          iconColor: Color(0xFF60A5FA),
          icon: Icons.public_rounded,
        ),
        RegionCode.brussels => const _RegionBadgeStyle(
          background: Color(0xFF1B1C3A),
          border: Color(0xFF33367A),
          foreground: Color(0xFFC7D2FE),
          iconColor: Color(0xFF818CF8),
          icon: Icons.local_florist_rounded,
        ),
        RegionCode.wallonia => const _RegionBadgeStyle(
          background: Color(0xFF311417),
          border: Color(0xFF6E242B),
          foreground: Color(0xFFFCA5A5),
          iconColor: Color(0xFFF87171),
          icon: Icons.shield_rounded,
        ),
        RegionCode.flanders => const _RegionBadgeStyle(
          background: Color(0xFF2B1C08),
          border: Color(0xFF7A4B0A),
          foreground: Color(0xFFFDE68A),
          iconColor: Color(0xFFFBBF24),
          icon: Icons.emoji_flags_rounded,
        ),
      };
    }

    return switch (region) {
      RegionCode.all => const _RegionBadgeStyle(
        background: AppTheme.belgianBlueSoft,
        border: Color(0xFFC2D6F2),
        foreground: Color(0xFF00489E),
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
        background: Color(0xFFFEF1F2),
        border: Color(0xFFFECDD3),
        foreground: Color(0xFFB91C1C),
        iconColor: Color(0xFFDC2626),
        icon: Icons.shield_rounded,
      ),
      RegionCode.flanders => const _RegionBadgeStyle(
        background: Color(0xFFFEF7E6),
        border: Color(0xFFFDE68A),
        foreground: Color(0xFF92400E),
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
