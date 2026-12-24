import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../data/models/question.dart';
import '../../../data/sign_catalog.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import '../../widgets/road_sign_view.dart';
import '../flashcards/flashcard_play_screen.dart';

enum _GuideTab { signs, speeds, distances, major }

/// Offline visual quick-reference guide covering all 58 Belgian road signs,
/// regional speed limits (Brussels / Flanders / Wallonia), stopping distances,
/// and the 3rd/4th-degree infraction checklist vs. classic 2nd-degree traps.
class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.appState,
    this.onDrillMajorInfractions,
  });

  final AppState appState;
  final VoidCallback? onDrillMajorInfractions;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  _GuideTab _activeTab = _GuideTab.signs;
  SignCategory? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleDrillMajorInfractions() {
    final callback = widget.onDrillMajorInfractions;
    if (callback != null) {
      callback();
      return;
    }

    final navigator = Navigator.of(context);
    void open({required bool replace}) {
      if (!navigator.mounted) {
        return;
      }
      final deck = FlashcardEngine.buildFlashcardDeck(
        pool: widget.appState.questions,
        progress: widget.appState.progress,
        onlyMajorInfractions: true,
        limit: 10,
        now: widget.appState.now(),
      );
      if (deck.isEmpty) {
        return;
      }
      final route = PlatformAdaptive.adaptivePageRoute<void>(
        context: navigator.context,
        builder: (_) => FlashcardPlayScreen(
          deck: deck,
          deckTitle: widget.appState.strings.majorInfractionsLabel,
          appState: widget.appState,
          onReplay: () => open(replace: true),
        ),
      );
      if (replace) {
        navigator.pushReplacement(route);
      } else {
        navigator.push(route);
      }
    }

    open(replace: false);
  }

  List<SignCatalogEntry> _filteredSigns(AppLocale locale) {
    final query = _searchQuery.trim().toLowerCase();
    return SignCatalog.entries.where((entry) {
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return entry.code.toLowerCase().contains(query) ||
          entry.title.of(locale).toLowerCase().contains(query) ||
          entry.rule.of(locale).toLowerCase().contains(query) ||
          entry.ruleRef.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  Future<void> _showSignDetailDialog(
    BuildContext context,
    SignCatalogEntry entry,
    AppLocale locale,
    AppStrings strings,
  ) {
    final colors = AppColors.of(context);
    final isStopTrap = entry.code == 'B5';
    final badgeColor = entry.isMajorRisk
        ? colors.red
        : (isStopTrap ? colors.amber : colors.primaryAccent);
    final badgeBg = entry.isMajorRisk
        ? colors.redSoft
        : (isStopTrap ? colors.amberSoft : colors.primarySoft);
    final badgeTextColor = entry.isMajorRisk
        ? colors.redText
        : (isStopTrap ? colors.amberText : colors.primaryText);
    final badgeLabel = entry.isMajorRisk
        ? strings.majorRiskShortBadge
        : (isStopTrap
              ? strings.standardTrapShortBadge
              : strings.guideCategoryLabel(entry.category));

    if (PlatformAdaptive.isCupertino(context)) {
      return showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>[entry.code],
                  ),
                  locale: locale,
                  height: 96,
                ),
              ),
              Text(
                '${entry.code} — ${entry.title.of(locale)}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  entry.rule.of(locale),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.ruleReferenceLabel(entry.ruleRef),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.closeAction),
            ),
          ],
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>[entry.code],
                  ),
                  locale: locale,
                  height: 112,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  _CodePill(code: entry.code),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.title.of(locale),
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                entry.rule.of(locale),
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                  height: 1.48,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                strings.ruleReferenceLabel(entry.ruleRef),
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.closeAction),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;
        final locale = widget.appState.locale;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isWide = width >= 720;
            final hPad = isWide ? 28.0 : 16.0;
            final innerWidth = (width - hPad * 2).clamp(0.0, double.infinity);

            return ListView(
              physics: PlatformAdaptive.scrollPhysics(context),
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 28),
              children: <Widget>[
                Text(
                  strings.guideScreenTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                _GuideTabBar(
                  activeTab: _activeTab,
                  strings: strings,
                  onChanged: (tab) {
                    if (_activeTab != tab) {
                      setState(() => _activeTab = tab);
                    }
                  },
                ),
                const SizedBox(height: 18),
                switch (_activeTab) {
                  _GuideTab.signs => _buildSignsTab(
                    context,
                    locale: locale,
                    strings: strings,
                    innerWidth: innerWidth,
                  ),
                  _GuideTab.speeds => _buildSpeedsTab(
                    context,
                    locale: locale,
                    strings: strings,
                    isWide: isWide,
                  ),
                  _GuideTab.distances => _buildDistancesTab(
                    context,
                    locale: locale,
                    strings: strings,
                    isWide: isWide,
                  ),
                  _GuideTab.major => _buildMajorTab(
                    context,
                    locale: locale,
                    strings: strings,
                    isWide: isWide,
                  ),
                },
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSignsTab(
    BuildContext context, {
    required AppLocale locale,
    required AppStrings strings,
    required double innerWidth,
  }) {
    final colors = AppColors.of(context);
    final filtered = _filteredSigns(locale);
    final columns = innerWidth >= 900 ? 4 : (innerWidth >= 600 ? 3 : 2);
    const spacing = 10.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: strings.guideSearchHint,
            hintStyle: TextStyle(color: colors.inkMuted, fontSize: 14),
            prefixIcon: Icon(Icons.search_rounded, color: colors.inkMuted),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded, color: colors.inkMuted),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: colors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.primaryAccent, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: PlatformAdaptive.scrollPhysics(context),
          child: Row(
            children: <Widget>[
              _CategoryFilterChip(
                label: strings.guideCategoryAll,
                selected: _selectedCategory == null,
                onTap: () => setState(() => _selectedCategory = null),
              ),
              for (final category in SignCategory.values) ...<Widget>[
                const SizedBox(width: 8),
                _CategoryFilterChip(
                  label: strings.guideCategoryLabel(category),
                  selected: _selectedCategory == category,
                  onTap: () => setState(() => _selectedCategory = category),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.search_off_rounded,
                  size: 36,
                  color: colors.inkMuted,
                ),
                const SizedBox(height: 10),
                Text(
                  strings.guideNoSignsMatch,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < filtered.length; i += columns) ...<Widget>[
            if (i > 0) const SizedBox(height: spacing),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (var col = 0; col < columns; col++) ...<Widget>[
                    if (col > 0) const SizedBox(width: spacing),
                    Expanded(
                      child: i + col < filtered.length
                          ? _SignGridCard(
                              entry: filtered[i + col],
                              locale: locale,
                              onTap: () => _showSignDetailDialog(
                                context,
                                filtered[i + col],
                                locale,
                                strings,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }

  Widget _buildSpeedsTab(
    BuildContext context, {
    required AppLocale locale,
    required AppStrings strings,
    required bool isWide,
  }) {
    final colors = AppColors.of(context);
    final brusselsLabel = strings.regionLabel(RegionCode.brussels);
    final flandersLabel = strings.regionLabel(RegionCode.flanders);
    final walloniaLabel = strings.regionLabel(RegionCode.wallonia);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primarySoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.primaryBorder),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.info_outline_rounded,
                size: 19,
                color: colors.primaryText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.guideSpeedTableNote,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (isWide)
          Container(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                Container(
                  color: colors.cardElevated,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      const Expanded(flex: 4, child: SizedBox.shrink()),
                      Expanded(
                        flex: 2,
                        child: Text(
                          brusselsLabel,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          flandersLabel,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          walloniaLabel,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (
                  var i = 0;
                  i < SignCatalog.regionalSpeedRows.length;
                  i++
                ) ...<Widget>[
                  const Divider(height: 1),
                  _SpeedMatrixDesktopRow(
                    row: SignCatalog.regionalSpeedRows[i],
                    locale: locale,
                  ),
                ],
              ],
            ),
          )
        else
          for (
            var i = 0;
            i < SignCatalog.regionalSpeedRows.length;
            i++
          ) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            _SpeedRuleMobileCard(
              row: SignCatalog.regionalSpeedRows[i],
              locale: locale,
              brusselsLabel: brusselsLabel,
              flandersLabel: flandersLabel,
              walloniaLabel: walloniaLabel,
            ),
          ],
      ],
    );
  }

  Widget _buildDistancesTab(
    BuildContext context, {
    required AppLocale locale,
    required AppStrings strings,
    required bool isWide,
  }) {
    final colors = AppColors.of(context);
    final distances = SignCatalog.keyDistances;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (isWide)
          for (var i = 0; i < distances.length; i += 2) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _DistanceRuleCard(
                      entry: distances[i],
                      locale: locale,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < distances.length
                        ? _DistanceRuleCard(
                            entry: distances[i + 1],
                            locale: locale,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ]
        else
          for (var i = 0; i < distances.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            _DistanceRuleCard(entry: distances[i], locale: locale),
          ],
        const SizedBox(height: 24),
        Text(
          strings.guideStoppingDistancesTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: PlatformAdaptive.scrollPhysics(context),
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll<Color>(
                colors.cardElevated,
              ),
              columnSpacing: isWide ? 34 : 20,
              horizontalMargin: 16,
              columns: <DataColumn>[
                DataColumn(
                  label: Text(
                    strings.guideStoppingSpeedCol,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    strings.guideStoppingReactionCol,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    strings.guideStoppingBrakingCol,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    strings.guideStoppingDryCol,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    strings.guideStoppingWetCol,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: colors.redText,
                    ),
                  ),
                ),
              ],
              rows: SignCatalog.stoppingDistances
                  .map(
                    (row) => DataRow(
                      cells: <DataCell>[
                        DataCell(
                          Text(
                            '${row.speedKmh} km/h',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        DataCell(_MetersText(row.reactionM)),
                        DataCell(_MetersText(row.brakingDryM)),
                        DataCell(
                          _MetersText(
                            row.totalDryM,
                            bold: true,
                            color: colors.primaryText,
                          ),
                        ),
                        DataCell(
                          _MetersText(
                            row.totalWetM,
                            bold: true,
                            color: colors.redText,
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMajorTab(
    BuildContext context, {
    required AppLocale locale,
    required AppStrings strings,
    required bool isWide,
  }) {
    final majorItems = SignCatalog.majorInfractionChecklist
        .where((e) => !e.isTrapSecondDegree)
        .toList(growable: false);
    final trapItems = SignCatalog.majorInfractionChecklist
        .where((e) => e.isTrapSecondDegree)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: widget.appState.questions.isNotEmpty
              ? _handleDrillMajorInfractions
              : null,
          icon: const Icon(Icons.flash_on_rounded, size: 20),
          label: Text(strings.drillMajorInfractionsButton),
        ),
        const SizedBox(height: 18),
        Text(
          strings.guideMajorSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        if (isWide)
          for (var i = 0; i < majorItems.length; i += 2) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _InfractionCard(
                      entry: majorItems[i],
                      locale: locale,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < majorItems.length
                        ? _InfractionCard(
                            entry: majorItems[i + 1],
                            locale: locale,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ]
        else
          for (var i = 0; i < majorItems.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            _InfractionCard(entry: majorItems[i], locale: locale),
          ],
        const SizedBox(height: 22),
        Text(
          strings.guideTrapSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        if (isWide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (var i = 0; i < trapItems.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _InfractionCard(
                      entry: trapItems[i],
                      locale: locale,
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          for (var i = 0; i < trapItems.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            _InfractionCard(entry: trapItems[i], locale: locale),
          ],
      ],
    );
  }
}

class _GuideTabBar extends StatelessWidget {
  const _GuideTabBar({
    required this.activeTab,
    required this.strings,
    required this.onChanged,
  });

  final _GuideTab activeTab;
  final AppStrings strings;
  final ValueChanged<_GuideTab> onChanged;

  String _labelFor(_GuideTab tab) {
    return switch (tab) {
      _GuideTab.signs => strings.guideTabSigns,
      _GuideTab.speeds => strings.guideTabSpeeds,
      _GuideTab.distances => strings.guideTabDistances,
      _GuideTab.major => strings.guideTabMajor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    if (PlatformAdaptive.isCupertino(context)) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<_GuideTab>(
          groupValue: activeTab,
          backgroundColor: colors.cardElevated,
          thumbColor: colors.card,
          onValueChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
          children: <_GuideTab, Widget>{
            for (final tab in _GuideTab.values)
              tab: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _labelFor(tab),
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: activeTab == tab
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: activeTab == tab ? colors.ink : colors.inkMuted,
                    ),
                  ),
                ),
              ),
          },
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < _GuideTab.values.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  color: activeTab == _GuideTab.values[i]
                      ? colors.card
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: activeTab == _GuideTab.values[i]
                        ? colors.border
                        : Colors.transparent,
                    width: 1.0,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(7),
                    onTap: () => onChanged(_GuideTab.values[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8.5,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _labelFor(_GuideTab.values[i]),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: activeTab == _GuideTab.values[i]
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: activeTab == _GuideTab.values[i]
                                  ? colors.ink
                                  : colors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: selected ? colors.primarySoft : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? colors.primaryAccent : colors.border,
          width: 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.primaryText : colors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _SignGridCard extends StatefulWidget {
  const _SignGridCard({
    required this.entry,
    required this.locale,
    required this.onTap,
  });

  final SignCatalogEntry entry;
  final AppLocale locale;
  final VoidCallback onTap;

  @override
  State<_SignGridCard> createState() => _SignGridCardState();
}

class _SignGridCardState extends State<_SignGridCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isCupertino = PlatformAdaptive.isCupertino(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: _isHovered ? colors.primaryBorder : colors.border,
            width: 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashFactory: isCupertino ? NoSplash.splashFactory : null,
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 11, 10, 12),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _CodePill(code: widget.entry.code),
                    const Spacer(),
                    if (widget.entry.isMajorRisk)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.redSoft,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: colors.redBorder),
                        ),
                        child: Text(
                          '−5',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: colors.redText,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: RoadSignView(
                    visual: VisualRef(
                      type: VisualType.sign,
                      refs: <String>[widget.entry.code],
                    ),
                    locale: widget.locale,
                    height: 68,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text(
                      widget.entry.title.of(widget.locale),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.32,
                        color: colors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodePill extends StatelessWidget {
  const _CodePill({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colors.cardElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        code,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: colors.ink,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SpeedMatrixDesktopRow extends StatelessWidget {
  const _SpeedMatrixDesktopRow({required this.row, required this.locale});

  final SpeedRuleRow row;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final differs =
        row.brussels != row.flanders || row.flanders != row.wallonia;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Row(
              children: <Widget>[
                if (row.signRef != null) ...<Widget>[
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: RoadSignView(
                        visual: VisualRef(
                          type: VisualType.sign,
                          refs: <String>[row.signRef!],
                        ),
                        locale: locale,
                        height: 36,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        row.label.of(locale),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        row.note.of(locale),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: _SpeedBadgeCell(
              value: row.brussels,
              highlight: differs && row.brussels != row.wallonia,
            ),
          ),
          Expanded(
            flex: 2,
            child: _SpeedBadgeCell(
              value: row.flanders,
              highlight: differs && row.flanders != row.brussels,
            ),
          ),
          Expanded(
            flex: 2,
            child: _SpeedBadgeCell(
              value: row.wallonia,
              highlight: differs && row.wallonia != row.flanders,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedRuleMobileCard extends StatelessWidget {
  const _SpeedRuleMobileCard({
    required this.row,
    required this.locale,
    required this.brusselsLabel,
    required this.flandersLabel,
    required this.walloniaLabel,
  });

  final SpeedRuleRow row;
  final AppLocale locale;
  final String brusselsLabel;
  final String flandersLabel;
  final String walloniaLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final differs =
        row.brussels != row.flanders || row.flanders != row.wallonia;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (row.signRef != null) ...<Widget>[
                RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>[row.signRef!],
                  ),
                  locale: locale,
                  height: 36,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  row.label.of(locale),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _RegionSpeedPill(
                  region: brusselsLabel,
                  value: row.brussels,
                  highlight: differs && row.brussels != row.wallonia,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _RegionSpeedPill(
                  region: flandersLabel,
                  value: row.flanders,
                  highlight: differs && row.flanders != row.brussels,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _RegionSpeedPill(
                  region: walloniaLabel,
                  value: row.wallonia,
                  highlight: differs && row.wallonia != row.flanders,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            row.note.of(locale),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SpeedBadgeCell extends StatelessWidget {
  const _SpeedBadgeCell({required this.value, required this.highlight});

  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: highlight ? colors.amberSoft : colors.cardElevated,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: highlight ? colors.amberBorder : colors.border,
          ),
        ),
        child: Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: highlight ? colors.amberText : colors.ink,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _RegionSpeedPill extends StatelessWidget {
  const _RegionSpeedPill({
    required this.region,
    required this.value,
    required this.highlight,
  });

  final String region;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: highlight ? colors.amberSoft : colors.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight ? colors.amberBorder : colors.border,
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(
            region,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: highlight ? colors.amberText : colors.inkMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: highlight ? colors.amberText : colors.ink,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DistanceRuleCard extends StatelessWidget {
  const _DistanceRuleCard({required this.entry, required this.locale});

  final DistanceRuleEntry entry;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.primaryBorder),
                ),
                child: Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (entry.signRef != null)
                RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>[entry.signRef!],
                  ),
                  locale: locale,
                  height: 34,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.label.of(locale),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            entry.detail.of(locale),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.42),
          ),
          const SizedBox(height: 8),
          Text(
            entry.ruleRef,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetersText extends StatelessWidget {
  const _MetersText(this.value, {this.bold = false, this.color});

  final double value;
  final bool bold;
  final Color? color;

  static String _format(double v) {
    final formatted = v == v.roundToDouble()
        ? v.toInt().toString()
        : v.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted m';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _format(value),
      style: TextStyle(
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}

class _InfractionCard extends StatelessWidget {
  const _InfractionCard({required this.entry, required this.locale});

  final InfractionGuideEntry entry;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isTrap = entry.isTrapSecondDegree;
    final bgColor = isTrap ? colors.amberSoft : colors.redSoft;
    final borderColor = isTrap ? colors.amberBorder : colors.redBorder;
    final accentText = isTrap ? colors.amberText : colors.redText;
    final badgeBg = (isTrap ? colors.amber : colors.red).withValues(alpha: 0.16);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${entry.degree} (${entry.penalty})',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: accentText,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (entry.signRef != null)
                RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>[entry.signRef!],
                  ),
                  locale: locale,
                  height: 36,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.title.of(locale),
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: accentText,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            entry.detail.of(locale),
            style: TextStyle(
              fontSize: 13,
              height: 1.42,
              fontWeight: FontWeight.w500,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.ruleRef,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
