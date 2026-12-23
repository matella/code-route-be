import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';

/// Shared theme-aware `FR | NL` segmented toggle used across the app shell,
/// flashcards gameplay/summary, and exam gameplay/review headers.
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
    if (PlatformAdaptive.isCupertino(context)) {
      return CupertinoSlidingSegmentedControl<AppLocale>(
        groupValue: currentLocale,
        backgroundColor: colors.cardElevated,
        thumbColor: colors.card,
        padding: EdgeInsets.all(compact ? 2 : 2.5),
        onValueChanged: (value) {
          if (value != null && value != currentLocale) {
            onSelect(value);
          }
        },
        children: <AppLocale, Widget>{
          AppLocale.fr: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 6 : 10,
              vertical: compact ? 2 : 4,
            ),
            child: Text(
              'FR',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: currentLocale == AppLocale.fr
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: currentLocale == AppLocale.fr
                    ? colors.ink
                    : colors.inkMuted,
              ),
            ),
          ),
          AppLocale.nl: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 6 : 10,
              vertical: compact ? 2 : 4,
            ),
            child: Text(
              'NL',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: currentLocale == AppLocale.nl
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: currentLocale == AppLocale.nl
                    ? colors.ink
                    : colors.inkMuted,
              ),
            ),
          ),
        },
      );
    }

    return Container(
      padding: EdgeInsets.all(compact ? 2.5 : 3),
      decoration: BoxDecoration(
        color: colors.cardElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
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
        ],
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
          color: isSelected ? colors.primaryAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 10,
                vertical: compact ? 3.5 : 5,
              ),
              child: Text(
                code,
                style: TextStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  color: isSelected ? Colors.white : colors.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Crisp 3px Belgian tricolor accent bar (black / yellow / red) used as a
/// subtle brand divider underneath the top bar.
class BelgianTricolorBar extends StatelessWidget implements PreferredSizeWidget {
  const BelgianTricolorBar({super.key, this.height = 3.0});

  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: ColoredBox(color: Color(0xFF14151A))),
          Expanded(child: ColoredBox(color: Color(0xFFFACC15))),
          Expanded(child: ColoredBox(color: Color(0xFFD92B2B))),
        ],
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
