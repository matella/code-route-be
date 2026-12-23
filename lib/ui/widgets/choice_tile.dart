import 'package:flutter/material.dart';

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
  });

  final String letter;
  final String text;
  final ChoiceTileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(state);
    final semanticHint = switch (state) {
      ChoiceTileState.idle => '',
      ChoiceTileState.selected => ' (selected)',
      ChoiceTileState.correct => ' (correct)',
      ChoiceTileState.wrong => ' (incorrect)',
      ChoiceTileState.dimmed => '',
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: state == ChoiceTileState.selected,
      label: '$letter: $text$semanticHint',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56.0),
        child: Material(
          color: palette.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.border, width: palette.borderWidth),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
    );
  }

  static _ChoicePalette _paletteFor(ChoiceTileState state) {
    return switch (state) {
      ChoiceTileState.idle => const _ChoicePalette(
        background: Colors.white,
        border: AppTheme.cardBorder,
        borderWidth: 1.5,
        badgeFill: AppTheme.belgianBlueSoft,
        badgeBorder: Color(0xFFBFDBFE),
        badgeText: AppTheme.belgianBlue,
        textColor: AppTheme.inkDark,
        textWeight: FontWeight.w600,
      ),
      ChoiceTileState.selected => const _ChoicePalette(
        background: AppTheme.belgianBlueSoft,
        border: AppTheme.belgianBlue,
        borderWidth: 2.0,
        badgeFill: AppTheme.belgianBlue,
        badgeBorder: AppTheme.belgianBlue,
        badgeText: Colors.white,
        textColor: AppTheme.inkDark,
        textWeight: FontWeight.w700,
      ),
      ChoiceTileState.correct => const _ChoicePalette(
        background: AppTheme.safeGreenSoft,
        border: AppTheme.safeGreen,
        borderWidth: 2.0,
        badgeFill: AppTheme.safeGreen,
        badgeBorder: AppTheme.safeGreen,
        badgeText: Colors.white,
        textColor: Color(0xFF14532D),
        textWeight: FontWeight.w700,
        trailingIcon: Icons.check_circle,
        trailingIconColor: AppTheme.safeGreen,
      ),
      ChoiceTileState.wrong => const _ChoicePalette(
        background: AppTheme.dangerRedSoft,
        border: AppTheme.dangerRed,
        borderWidth: 2.0,
        badgeFill: AppTheme.dangerRed,
        badgeBorder: AppTheme.dangerRed,
        badgeText: Colors.white,
        textColor: Color(0xFF7F1D1D),
        textWeight: FontWeight.w700,
        trailingIcon: Icons.cancel,
        trailingIconColor: AppTheme.dangerRed,
      ),
      ChoiceTileState.dimmed => const _ChoicePalette(
        background: Color(0xFFF8FAFC),
        border: AppTheme.cardBorder,
        borderWidth: 1.0,
        badgeFill: Color(0xFFF1F5F9),
        badgeBorder: AppTheme.cardBorder,
        badgeText: Color(0xFF94A3B8),
        textColor: Color(0xFF64748B),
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
