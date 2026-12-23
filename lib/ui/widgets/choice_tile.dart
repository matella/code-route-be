import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';

enum ChoiceTileState { idle, selected, correct, wrong, dimmed }

/// Accessible ≥56dp answer tile used across Flashcards and the 50-question Exam.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    this.strings,
  });

  final String letter;
  final String text;
  final ChoiceTileState state;
  final VoidCallback? onTap;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final palette = _paletteFor(state, colors);
    final stateSuffix = switch (state) {
      ChoiceTileState.idle || ChoiceTileState.dimmed => '',
      ChoiceTileState.selected =>
        ' (${strings?.choiceSemanticSelected ?? 'selected'})',
      ChoiceTileState.correct =>
        ' (${strings?.choiceSemanticCorrect ?? 'correct'})',
      ChoiceTileState.wrong =>
        ' (${strings?.choiceSemanticWrong ?? 'incorrect'})',
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: state == ChoiceTileState.selected,
      excludeSemantics: true,
      label: '$letter: $text$stateSuffix',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56.0),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: palette.border,
                width: palette.borderWidth,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.badgeFill,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: palette.badgeBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        letter,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: palette.badgeText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: palette.textWeight,
                          color: palette.textColor,
                        ),
                      ),
                    ),
                    if (palette.trailingIcon != null) ...<Widget>[
                      const SizedBox(width: 10),
                      Icon(
                        palette.trailingIcon,
                        color: palette.trailingIconColor,
                        size: 24,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static _ChoicePalette _paletteFor(ChoiceTileState state, AppColors colors) {
    return switch (state) {
      ChoiceTileState.idle => _ChoicePalette(
        background: colors.card,
        border: colors.border,
        borderWidth: 1.5,
        badgeFill: colors.primarySoft,
        badgeBorder: colors.primaryBorder,
        badgeText: colors.primaryText,
        textColor: colors.ink,
        textWeight: FontWeight.w600,
      ),
      ChoiceTileState.selected => _ChoicePalette(
        background: colors.primarySoft,
        border: colors.primaryAccent,
        borderWidth: 2.0,
        badgeFill: colors.primaryAccent,
        badgeBorder: colors.primaryAccent,
        badgeText: Colors.white,
        textColor: colors.ink,
        textWeight: FontWeight.w700,
      ),
      ChoiceTileState.correct => _ChoicePalette(
        background: colors.greenSoft,
        border: colors.green,
        borderWidth: 2.0,
        badgeFill: colors.green,
        badgeBorder: colors.green,
        badgeText: Colors.white,
        textColor: colors.greenText,
        textWeight: FontWeight.w700,
        trailingIcon: Icons.check_circle,
        trailingIconColor: colors.green,
      ),
      ChoiceTileState.wrong => _ChoicePalette(
        background: colors.redSoft,
        border: colors.red,
        borderWidth: 2.0,
        badgeFill: colors.red,
        badgeBorder: colors.red,
        badgeText: Colors.white,
        textColor: colors.redText,
        textWeight: FontWeight.w700,
        trailingIcon: Icons.cancel,
        trailingIconColor: colors.red,
      ),
      ChoiceTileState.dimmed => _ChoicePalette(
        background: colors.canvas,
        border: colors.border,
        borderWidth: 1.0,
        badgeFill: colors.cardElevated,
        badgeBorder: colors.border,
        badgeText: colors.inkMuted.withValues(alpha: 0.7),
        textColor: colors.inkMuted.withValues(alpha: 0.8),
        textWeight: FontWeight.w500,
      ),
    };
  }
}

class _ChoicePalette {
  const _ChoicePalette({
    required this.background,
    required this.border,
    required this.borderWidth,
    required this.badgeFill,
    required this.badgeBorder,
    required this.badgeText,
    required this.textColor,
    required this.textWeight,
    this.trailingIcon,
    this.trailingIconColor,
  });

  final Color background;
  final Color border;
  final double borderWidth;
  final Color badgeFill;
  final Color badgeBorder;
  final Color badgeText;
  final Color textColor;
  final FontWeight textWeight;
  final IconData? trailingIcon;
  final Color? trailingIconColor;
}
