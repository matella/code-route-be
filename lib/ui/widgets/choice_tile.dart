import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';

enum ChoiceTileState { idle, selected, correct, wrong, dimmed }

/// Accessible ≥56dp answer tile with tactile press-scale micro-interaction
/// (`21st.dev` feel) and calm `w500` reading typography (`typeui.sh`).
class ChoiceTile extends StatefulWidget {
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
  State<ChoiceTile> createState() => _ChoiceTileState();
}

class _ChoiceTileState extends State<ChoiceTile> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _setPressed(bool pressed) {
    if (_isPressed != pressed && mounted) {
      setState(() => _isPressed = pressed);
    }
  }

  void _setHovered(bool hovered) {
    if (_isHovered != hovered && mounted) {
      setState(() => _isHovered = hovered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final palette = _paletteFor(widget.state, colors);
    final isInteractive = widget.onTap != null;
    final isCupertino = PlatformAdaptive.isCupertino(context);
    final showHover =
        widget.state == ChoiceTileState.idle && isInteractive && _isHovered;
    final background = showHover
        ? Color.lerp(colors.card, colors.primarySoft, 0.35)!
        : palette.background;
    final borderColor = showHover ? colors.primaryBorder : palette.border;
    final stateSuffix = switch (widget.state) {
      ChoiceTileState.idle || ChoiceTileState.dimmed => '',
      ChoiceTileState.selected =>
        ' (${widget.strings?.choiceSemanticSelected ?? 'selected'})',
      ChoiceTileState.correct =>
        ' (${widget.strings?.choiceSemanticCorrect ?? 'correct'})',
      ChoiceTileState.wrong =>
        ' (${widget.strings?.choiceSemanticWrong ?? 'incorrect'})',
    };

    return Semantics(
      button: true,
      enabled: isInteractive,
      selected: widget.state == ChoiceTileState.selected,
      excludeSemantics: true,
      label: '${widget.letter}: ${widget.text}$stateSuffix',
      child: MouseRegion(
        cursor: isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: isInteractive ? (_) => _setHovered(true) : null,
        onExit: isInteractive ? (_) => _setHovered(false) : null,
        child: AnimatedScale(
          scale: (isInteractive && _isPressed) ? 0.985 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOutCubic,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: borderColor,
                    width: palette.borderWidth,
                  ),
                  boxShadow:
                      widget.state == ChoiceTileState.idle &&
                          Theme.of(context).brightness == Brightness.light
                      ? <BoxShadow>[
                          BoxShadow(
                            color: colors.shadowColor,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  splashFactory: isCupertino ? NoSplash.splashFactory : null,
                  onTap: widget.onTap,
                  onTapDown: isInteractive ? (_) => _setPressed(true) : null,
                  onTapUp: isInteractive ? (_) => _setPressed(false) : null,
                  onTapCancel: isInteractive ? () => _setPressed(false) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.badgeFill,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.badgeBorder,
                              width: 1.25,
                            ),
                          ),
                          child: Text(
                            widget.letter,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.badgeText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.text,
                            softWrap: true,
                            style: TextStyle(
                              fontSize: 14.5,
                              height: 1.42,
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
                            size: 22,
                          ),
                        ],
                      ],
                    ),
                  ),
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
        borderWidth: 1.15,
        badgeFill: colors.cardElevated,
        badgeBorder: colors.border,
        badgeText: colors.ink,
        textColor: colors.ink,
        textWeight: FontWeight.w500,
      ),
      ChoiceTileState.selected => _ChoicePalette(
        background: colors.primarySoft,
        border: colors.primaryAccent,
        borderWidth: 1.75,
        badgeFill: colors.primaryAccent,
        badgeBorder: colors.primaryAccent,
        badgeText: Colors.white,
        textColor: colors.ink,
        textWeight: FontWeight.w600,
      ),
      ChoiceTileState.correct => _ChoicePalette(
        background: colors.greenSoft,
        border: colors.green,
        borderWidth: 1.75,
        badgeFill: colors.green,
        badgeBorder: colors.green,
        badgeText: Colors.white,
        textColor: colors.greenText,
        textWeight: FontWeight.w600,
        trailingIcon: Icons.check_circle_rounded,
        trailingIconColor: colors.green,
      ),
      ChoiceTileState.wrong => _ChoicePalette(
        background: colors.redSoft,
        border: colors.red,
        borderWidth: 1.75,
        badgeFill: colors.red,
        badgeBorder: colors.red,
        badgeText: Colors.white,
        textColor: colors.redText,
        textWeight: FontWeight.w600,
        trailingIcon: Icons.cancel_rounded,
        trailingIconColor: colors.red,
      ),
      ChoiceTileState.dimmed => _ChoicePalette(
        background: colors.canvas,
        border: colors.border.withValues(alpha: 0.7),
        borderWidth: 1.0,
        badgeFill: colors.cardElevated.withValues(alpha: 0.6),
        badgeBorder: colors.border.withValues(alpha: 0.7),
        badgeText: colors.inkMuted.withValues(alpha: 0.6),
        textColor: colors.inkMuted.withValues(alpha: 0.75),
        textWeight: FontWeight.w400,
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
