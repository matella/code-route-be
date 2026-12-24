import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';

/// Shared taut architectural `FR | NL | DE` segmented toggle used across the
/// app shell, flashcards gameplay/summary, and exam gameplay/review headers.
class LocaleSegmentedPill extends StatelessWidget {
  const LocaleSegmentedPill({
    super.key,
    required this.currentLocale,
    required this.onSelect,
    this.compact = false,
  });

  final AppLocale currentLocale;
  final ValueChanged<AppLocale> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    if (PlatformAdaptive.isCupertino(context) && !compact) {
      return CupertinoSlidingSegmentedControl<AppLocale>(
        groupValue: currentLocale,
        backgroundColor: colors.cardElevated,
        thumbColor: colors.card,
        padding: const EdgeInsets.all(2.5),
        onValueChanged: (value) {
          if (value != null && value != currentLocale) {
            onSelect(value);
          }
        },
        children: <AppLocale, Widget>{
          AppLocale.fr: _buildCupertinoSegment('FR', AppLocale.fr, colors),
          AppLocale.nl: _buildCupertinoSegment('NL', AppLocale.nl, colors),
          AppLocale.de: _buildCupertinoSegment('DE', AppLocale.de, colors),
        },
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.cardElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _LocaleSegmentOption(
            code: 'FR',
            isSelected: currentLocale == AppLocale.fr,
            compact: compact,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _LocaleSegmentOption(
            code: 'NL',
            isSelected: currentLocale == AppLocale.nl,
            compact: compact,
            onTap: () => onSelect(AppLocale.nl),
          ),
          _LocaleSegmentOption(
            code: 'DE',
            isSelected: currentLocale == AppLocale.de,
            compact: compact,
            onTap: () => onSelect(AppLocale.de),
          ),
        ],
      ),
    );
  }

  Widget _buildCupertinoSegment(
    String code,
    AppLocale locale,
    AppColors colors,
  ) {
    final isSelected = currentLocale == locale;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4.5 : 9,
        vertical: compact ? 2 : 4,
      ),
      child: Text(
        code,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: compact ? 10.5 : 12.0,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? colors.ink : colors.inkMuted,
        ),
      ),
    );
  }
}

class _LocaleSegmentOption extends StatelessWidget {
  const _LocaleSegmentOption({
    required this.code,
    required this.isSelected,
    required this.compact,
    required this.onTap,
  });

  final String code;
  final bool isSelected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected ? colors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? colors.border : Colors.transparent,
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 6.0 : 9.0,
                vertical: compact ? 3.5 : 5.0,
              ),
              child: Text(
                code,
                style: TextStyle(
                  fontSize: compact ? 10.5 : 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: 0.2,
                  color: isSelected ? colors.ink : colors.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Razor-sharp 1px structural hairline divider beneath app bars, replacing the
/// loud full-width flag stripe. Subtle Belgian identity lives in
/// [BelgianTricolorMark].
class BelgianTricolorBar extends StatelessWidget implements PreferredSizeWidget {
  const BelgianTricolorBar({super.key, this.height = 1.0});

  final double height;

  @override
  Size get preferredSize => const Size.fromHeight(1.0);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SizedBox(
      height: 1.0,
      width: double.infinity,
      child: ColoredBox(color: colors.border),
    );
  }
}

/// Restrained `18×4px` Belgian tricolor micro-emblem used sparingly next to
/// brand headings instead of full-width rainbow bars.
class BelgianTricolorMark extends StatelessWidget {
  const BelgianTricolorMark({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _segment(isDark ? const Color(0xFF475569) : const Color(0xFF0F172A)),
        const SizedBox(width: 1.5),
        _segment(const Color(0xFFEAB308)),
        const SizedBox(width: 1.5),
        _segment(const Color(0xFFDC2626)),
      ],
    );
  }

  Widget _segment(Color color) {
    return Container(
      width: 5,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }
}

/// Displays the bundled CodeRoute BE launcher icon cleanly with rounded corners
/// and a graceful fallback if the image fails to load in minimal test bundles.
class AppBrandIcon extends StatelessWidget {
  const AppBrandIcon({super.key, required this.size, this.borderRadius});

  final double size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? size * 0.24);
    final colors = AppColors.of(context);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          'assets/icons/app_icon_1024.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.belgianBlue,
              borderRadius: radius,
              border: Border.all(color: colors.border),
            ),
            child: Text(
              'B',
              style: TextStyle(
                fontSize: size * 0.54,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
