import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/models/question.dart';
import '../../l10n/app_strings.dart';

/// Offline-first renderer for Belgian road signs, multi-sign assemblies
/// (`signGroup`), and top-down traffic/agent diagrams.
class RoadSignView extends StatelessWidget {
  const RoadSignView({
    super.key,
    required this.visual,
    required this.locale,
    this.height = 140,
  });

  final VisualRef visual;
  final AppLocale locale;
  final double height;

  /// Maps a [VisualType] and reference identifier (e.g. `B5`, `prio_right_equal`)
  /// to its bundled local SVG asset path.
  static String assetPathFor(VisualType type, String ref) {
    final trimmed = ref.trim();
    final cleanRef = trimmed.toLowerCase().endsWith('.svg')
        ? trimmed.substring(0, trimmed.length - 4)
        : trimmed;
    return switch (type) {
      VisualType.diagram => 'assets/diagrams/$cleanRef.svg',
      VisualType.sign || VisualType.signGroup => 'assets/signs/$cleanRef.svg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(locale);
    final rawCaption = visual.caption?.of(locale).trim();
    final hasCaption = rawCaption != null && rawCaption.isNotEmpty;

    final refsSummary = visual.refs.join(' + ');
    final semanticsLabel = hasCaption
        ? '${strings.visualFallbackLabel} ($refsSummary) : $rawCaption'
        : '${strings.visualFallbackLabel} ($refsSummary)';

    final Widget visualContent = _buildVisualContent(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          container: true,
          image: true,
          label: semanticsLabel,
          excludeSemantics: true,
          child: visualContent,
        ),
        if (hasCaption) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            rawCaption,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVisualContent(BuildContext context) {
    if (visual.refs.isEmpty) {
      return _RoadSignFallback(refCode: '—', height: height);
    }

    if (visual.type == VisualType.diagram) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildSvgAsset(
          ref: visual.refs.first,
          itemHeight: height,
          isDiagram: true,
        ),
      );
    }

    if (visual.type == VisualType.sign || visual.refs.length == 1) {
      return _buildSvgAsset(
        ref: visual.refs.first,
        itemHeight: height,
        isDiagram: false,
      );
    }

    // VisualType.signGroup with primary sign stacked above smaller sub-panel(s).
    const double gap = 6;
    final int subPanelCount = visual.refs.length - 1;
    final double totalGaps = gap * subPanelCount;
    final double availableHeight = (height - totalGaps).clamp(
      48.0,
      double.infinity,
    );
    final double mainRatio = subPanelCount == 1 ? 0.70 : 0.58;
    final double mainHeight = availableHeight * mainRatio;
    final double subPanelHeight =
        (availableHeight * (1.0 - mainRatio)) / subPanelCount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _buildSvgAsset(
          ref: visual.refs.first,
          itemHeight: mainHeight,
          isDiagram: false,
        ),
        for (final String subRef in visual.refs.skip(1)) ...<Widget>[
          const SizedBox(height: gap),
          _buildSvgAsset(
            ref: subRef,
            itemHeight: subPanelHeight,
            isDiagram: false,
          ),
        ],
      ],
    );
  }

  Widget _buildSvgAsset({
    required String ref,
    required double itemHeight,
    required bool isDiagram,
  }) {
    final assetPath = assetPathFor(visual.type, ref);
    return SvgPicture.asset(
      assetPath,
      height: itemHeight,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      placeholderBuilder: (_) => SizedBox(
        height: itemHeight,
        width: isDiagram ? itemHeight * 1.6 : itemHeight,
      ),
      errorBuilder: (context, error, stackTrace) =>
          _RoadSignFallback(refCode: ref, height: itemHeight),
    );
  }
}

class _RoadSignFallback extends StatelessWidget {
  const _RoadSignFallback({required this.refCode, required this.height});

  final String refCode;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: height * 0.8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.signpost_outlined,
              size: 28,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              refCode,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
