import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/question.dart';
import '../../domain/exam_generator.dart';
import '../../domain/flashcard_engine.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_state.dart';
import '../navigation/web_url_sync.dart';
import '../theme/app_theme.dart';
import '../theme/platform_adaptive.dart';
import '../widgets/locale_segmented_pill.dart';
import 'exam/exam_intro_screen.dart';
import 'flashcards/flashcard_hub_screen.dart';
import 'flashcards/flashcard_play_screen.dart';
import 'guide/guide_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';

/// Platform-adaptive application shell delivering three genuinely distinct
/// native experiences:
/// - **Desktop Web (`>= 1024px`)**: Fixed 248px left sidebar with brand header,
///   missed-card badge pill, hover feedback, pinned utility dock, and wide
///   1040px Bento workspace (no bottom bar, no mobile AppBar).
/// - **Tablet / Medium (`720–1023px`)**: Slim top bar + 88px compact left rail.
/// - **Native iOS (`< 720px`)**: Centered iOS navigation bar with leading
///   `CupertinoSlidingSegmentedControl` and frosted `CupertinoTabBar`.
/// - **Native Android & Compact Web (`< 720px`)**: Material 3 `AppBar` and
///   tonal `NavigationBar` with M3 missed-card `Badge`.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.appState,
    this.flashcardsTabBuilder,
    this.examTabBuilder,
    this.guideTabBuilder,
    this.onQuickMixTap,
    this.onReviewMissedTap,
    this.onStartExamTap,
    this.onDrillWeakestTopicTap,
    this.onReviewDueTap,
    this.selectedIndex,
    this.onSelectedIndexChanged,
    this.syncUrlHash = false,
  });

  final AppState appState;
  final WidgetBuilder? flashcardsTabBuilder;
  final WidgetBuilder? examTabBuilder;
  final WidgetBuilder? guideTabBuilder;
  final VoidCallback? onQuickMixTap;
  final VoidCallback? onReviewMissedTap;
  final VoidCallback? onStartExamTap;
  final VoidCallback? onDrillWeakestTopicTap;
  final VoidCallback? onReviewDueTap;
  final int? selectedIndex;
  final ValueChanged<int>? onSelectedIndexChanged;
  final bool syncUrlHash;

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  VoidCallback? _unsubscribeHashChanges;

  int get _activeIndex => widget.selectedIndex ?? _selectedIndex;

  @override
  void initState() {
    super.initState();
    if (widget.syncUrlHash) {
      _selectedIndex = WebUrlSync.readInitialTabIndex();
      _unsubscribeHashChanges = WebUrlSync.listenToHashChanges((index) {
        if (!mounted || index == _activeIndex) {
          return;
        }
        setState(() {
          _selectedIndex = index;
        });
      });
    }
  }

  @override
  void dispose() {
    _unsubscribeHashChanges?.call();
    super.dispose();
  }

  void selectTab(int index) {
    if (index < 0 || index > 4 || index == _activeIndex) {
      return;
    }
    if (widget.onSelectedIndexChanged != null) {
      widget.onSelectedIndexChanged!(index);
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
    if (widget.syncUrlHash) {
      WebUrlSync.pushTabHash(index);
    }
  }

  void _handleQuickMix() {
    if (widget.onQuickMixTap != null) {
      widget.onQuickMixTap!();
      return;
    }
    FlashcardHubScreen.launchQuickMix(context, appState: widget.appState);
  }

  void _handleReviewMissed() {
    if (widget.onReviewMissedTap != null) {
      widget.onReviewMissedTap!();
      return;
    }
    FlashcardHubScreen.launchMissedDrill(context, appState: widget.appState);
  }

  void _handleDrillWeakestTopic() {
    if (widget.onDrillWeakestTopicTap != null) {
      widget.onDrillWeakestTopicTap!();
      return;
    }
    final TopicId? weakest = widget.appState.readiness.weakestTopic;
    if (weakest == null) {
      selectTab(1);
      return;
    }
    final deck = FlashcardEngine.buildFlashcardDeck(
      pool: widget.appState.questions,
      progress: widget.appState.progress,
      topic: weakest,
      limit: FlashcardHubScreen.sprintCardLimit,
      now: widget.appState.now(),
    );
    if (deck.isEmpty) {
      selectTab(1);
      return;
    }
    Navigator.of(context).push(
      PlatformAdaptive.adaptivePageRoute<void>(
        context: context,
        builder: (_) => FlashcardPlayScreen(
          deck: deck,
          deckTitle: widget.appState.strings.topicTitle(weakest),
          appState: widget.appState,
        ),
      ),
    );
  }

  void _handleReviewDue() {
    if (widget.onReviewDueTap != null) {
      widget.onReviewDueTap!();
      return;
    }
    final now = widget.appState.now();
    final dueIds = FlashcardEngine.dueReviewQuestionIds(
      widget.appState.progress,
      now,
    );
    if (dueIds.isEmpty) {
      selectTab(1);
      return;
    }
    final deck = FlashcardEngine.buildFlashcardDeck(
      pool: widget.appState.questions,
      progress: widget.appState.progress,
      onlyQuestionIds: dueIds,
      limit: FlashcardHubScreen.sprintCardLimit,
      now: now,
    );
    if (deck.isEmpty) {
      selectTab(1);
      return;
    }
    Navigator.of(context).push(
      PlatformAdaptive.adaptivePageRoute<void>(
        context: context,
        builder: (_) => FlashcardPlayScreen(
          deck: deck,
          deckTitle: widget.appState.strings.dueReviewBannerTitle(
            dueIds.length,
          ),
          appState: widget.appState,
        ),
      ),
    );
  }

  void _handleStartExam() {
    if (widget.onStartExamTap != null) {
      widget.onStartExamTap!();
      return;
    }
    if (widget.appState.questions.length >= ExamGenerator.examLength) {
      ExamIntroScreen.launchExam(context, appState: widget.appState);
    } else {
      selectTab(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;
        final colors = AppColors.of(context);
        final brightness = Theme.of(context).brightness;
        final isDark = brightness == Brightness.dark;
        final soundEnabled = widget.appState.soundEnabled;
        final missedCount = widget.appState.progress.missedQueue.length;
        final layoutClass = PlatformAdaptive.layoutClassOf(context);
        final isCupertino = PlatformAdaptive.isCupertino(context);

        final Widget activeTab = switch (_activeIndex) {
          0 => HomeScreen(
            appState: widget.appState,
            onQuickMixTap: _handleQuickMix,
            onPickTopicTap: () => selectTab(1),
            onStartExamTap: _handleStartExam,
            onReviewMissedTap: _handleReviewMissed,
            onDrillWeakestTopicTap: _handleDrillWeakestTopic,
            onReviewDueTap: _handleReviewDue,
          ),
          1 =>
            widget.flashcardsTabBuilder?.call(context) ??
                FlashcardHubScreen(appState: widget.appState),
          2 =>
            widget.examTabBuilder?.call(context) ??
                ExamIntroScreen(appState: widget.appState),
          3 =>
            widget.guideTabBuilder?.call(context) ??
                GuideScreen(appState: widget.appState),
          _ => ProgressScreen(appState: widget.appState),
        };

        final destinations = <_NavDestinationSpec>[
          _NavDestinationSpec(
            label: strings.navHome,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            cupertinoIcon: CupertinoIcons.house,
            cupertinoSelectedIcon: CupertinoIcons.house_fill,
          ),
          _NavDestinationSpec(
            label: strings.navFlashcards,
            icon: Icons.style_outlined,
            selectedIcon: Icons.style_rounded,
            cupertinoIcon: CupertinoIcons.rectangle_stack,
            cupertinoSelectedIcon: CupertinoIcons.rectangle_stack_fill,
            badgeCount: missedCount,
          ),
          _NavDestinationSpec(
            label: strings.navExam,
            icon: Icons.fact_check_outlined,
            selectedIcon: Icons.fact_check_rounded,
            cupertinoIcon: CupertinoIcons.checkmark_shield,
            cupertinoSelectedIcon: CupertinoIcons.checkmark_shield_fill,
          ),
          _NavDestinationSpec(
            label: strings.navGuide,
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book_rounded,
            cupertinoIcon: CupertinoIcons.book,
            cupertinoSelectedIcon: CupertinoIcons.book_fill,
          ),
          _NavDestinationSpec(
            label: strings.navProgress,
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            cupertinoIcon: CupertinoIcons.chart_bar,
            cupertinoSelectedIcon: CupertinoIcons.chart_bar_fill,
          ),
        ];

        final Widget scaffold = switch (layoutClass) {
          AppLayoutClass.expanded => _buildDesktopSidebarScaffold(
            context: context,
            colors: colors,
            strings: strings,
            destinations: destinations,
            activeTab: activeTab,
            brightness: brightness,
            isDark: isDark,
            soundEnabled: soundEnabled,
          ),
          AppLayoutClass.medium => _buildMediumRailScaffold(
            context: context,
            colors: colors,
            strings: strings,
            destinations: destinations,
            activeTab: activeTab,
            brightness: brightness,
            isDark: isDark,
            soundEnabled: soundEnabled,
          ),
          AppLayoutClass.compact =>
            isCupertino
                ? _buildCupertinoMobileScaffold(
                    context: context,
                    colors: colors,
                    strings: strings,
                    destinations: destinations,
                    activeTab: activeTab,
                    brightness: brightness,
                    isDark: isDark,
                    soundEnabled: soundEnabled,
                  )
                : _buildMaterialMobileScaffold(
                    context: context,
                    colors: colors,
                    strings: strings,
                    destinations: destinations,
                    activeTab: activeTab,
                    brightness: brightness,
                    isDark: isDark,
                    soundEnabled: soundEnabled,
                  ),
        };

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: PlatformAdaptive.systemUiOverlayStyle(context),
          child: scaffold,
        );
      },
    );
  }

  Widget _buildDesktopSidebarScaffold({
    required BuildContext context,
    required AppColors colors,
    required AppStrings strings,
    required List<_NavDestinationSpec> destinations,
    required Widget activeTab,
    required Brightness brightness,
    required bool isDark,
    required bool soundEnabled,
  }) {
    return Scaffold(
      body: Row(
        children: <Widget>[
          Container(
            width: 240,
            decoration: BoxDecoration(
              color: colors.card,
              border: Border(
                right: BorderSide(color: colors.border, width: 1),
              ),
            ),
            child: SafeArea(
              right: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
                    child: Row(
                      children: <Widget>[
                        const AppBrandIcon(size: 32, borderRadius: 8),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                strings.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.35,
                                  color: colors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: <Widget>[
                                  const BelgianTricolorMark(),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      strings.sidebarTagline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: colors.inkMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                      children: <Widget>[
                        for (var i = 0; i < destinations.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(height: 4),
                          _WebSidebarNavItem(
                            spec: destinations[i],
                            selected: i == _activeIndex,
                            onTap: () => selectTab(i),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Tooltip(
                              message: strings.languageToggleTooltip,
                              child: LocaleSegmentedPill(
                                currentLocale: widget.appState.locale,
                                onSelect: widget.appState.setLocale,
                                compact: true,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 34,
                                minHeight: 34,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () =>
                                  widget.appState.toggleDarkTheme(brightness),
                              tooltip: strings.toggleThemeTooltip,
                              icon: Icon(
                                isDark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 19,
                                color: isDark ? colors.amber : colors.inkMuted,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 34,
                                minHeight: 34,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: widget.appState.toggleSound,
                              tooltip: soundEnabled
                                  ? strings.soundEnabledTooltip
                                  : strings.soundDisabledTooltip,
                              icon: Icon(
                                soundEnabled
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                size: 19,
                                color: soundEnabled
                                    ? colors.primaryText
                                    : colors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.verified_outlined,
                              size: 13,
                              color: colors.inkMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppStrings.activeRulesetVersion,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: colors.inkMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                strings.offlineReadyBadge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colors.greenText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strings.appVersionBadgeLabel(
                            AppStrings.appVersionLabel,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: colors.inkMuted,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxWebContentWidth,
                ),
                child: SizedBox.expand(child: activeTab),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediumRailScaffold({
    required BuildContext context,
    required AppColors colors,
    required AppStrings strings,
    required List<_NavDestinationSpec> destinations,
    required Widget activeTab,
    required Brightness brightness,
    required bool isDark,
    required bool soundEnabled,
  }) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 54,
        titleSpacing: 14,
        bottom: const BelgianTricolorBar(height: 3),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppBrandIcon(size: 28, borderRadius: 8),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                strings.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: colors.ink,
                ),
              ),
            ),
          ],
        ),
        actions: _buildMaterialAppBarActions(
          colors: colors,
          strings: strings,
          brightness: brightness,
          isDark: isDark,
          soundEnabled: soundEnabled,
        ),
      ),
      body: Row(
        children: <Widget>[
          Container(
            width: 84,
            decoration: BoxDecoration(
              color: colors.card,
              border: Border(
                right: BorderSide(color: colors.border, width: 1),
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
              children: <Widget>[
                for (var i = 0; i < destinations.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 6),
                  _CompactRailNavItem(
                    spec: destinations[i],
                    selected: i == _activeIndex,
                    onTap: () => selectTab(i),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxWebContentWidth,
                ),
                child: SizedBox.expand(child: activeTab),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCupertinoMobileScaffold({
    required BuildContext context,
    required AppColors colors,
    required AppStrings strings,
    required List<_NavDestinationSpec> destinations,
    required Widget activeTab,
    required Brightness brightness,
    required bool isDark,
    required bool soundEnabled,
  }) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        centerTitle: true,
        leadingWidth: 118,
        bottom: const BelgianTricolorBar(height: 2),
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Tooltip(
                message: strings.languageToggleTooltip,
                child: LocaleSegmentedPill(
                  currentLocale: widget.appState.locale,
                  onSelect: widget.appState.setLocale,
                  compact: true,
                ),
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppBrandIcon(size: 22, borderRadius: 6),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                strings.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: colors.ink,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Tooltip(
            message: strings.toggleThemeTooltip,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(34, 34),
              onPressed: () => widget.appState.toggleDarkTheme(brightness),
              child: Icon(
                isDark
                    ? CupertinoIcons.sun_max_fill
                    : CupertinoIcons.moon_fill,
                size: 19,
                color: isDark ? colors.amber : colors.inkMuted,
              ),
            ),
          ),
          Tooltip(
            message: soundEnabled
                ? strings.soundEnabledTooltip
                : strings.soundDisabledTooltip,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(34, 34),
              onPressed: widget.appState.toggleSound,
              child: Icon(
                soundEnabled
                    ? CupertinoIcons.volume_up
                    : CupertinoIcons.volume_off,
                size: 19,
                color: soundEnabled ? colors.primaryText : colors.inkMuted,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: SizedBox.expand(child: activeTab),
        ),
      ),
      bottomNavigationBar: CupertinoTabBar(
        currentIndex: _activeIndex,
        onTap: selectTab,
        backgroundColor: colors.card.withValues(alpha: 0.90),
        activeColor: colors.primaryAccent,
        inactiveColor: colors.inkMuted,
        iconSize: 23,
        border: Border(
          top: BorderSide(color: colors.border, width: 0.5),
        ),
        items: <BottomNavigationBarItem>[
          for (final spec in destinations)
            BottomNavigationBarItem(
              icon: _buildCupertinoTabIcon(
                icon: spec.cupertinoIcon,
                badgeCount: spec.badgeCount,
                colors: colors,
              ),
              activeIcon: _buildCupertinoTabIcon(
                icon: spec.cupertinoSelectedIcon,
                badgeCount: spec.badgeCount,
                colors: colors,
              ),
              label: spec.label,
            ),
        ],
      ),
    );
  }

  Widget _buildCupertinoTabIcon({
    required IconData icon,
    required int badgeCount,
    required AppColors colors,
  }) {
    final baseIcon = Icon(icon);
    if (badgeCount <= 0) {
      return baseIcon;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        baseIcon,
        Positioned(
          top: -4,
          right: -10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.amber,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeCount > 99 ? '99+' : '$badgeCount',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppTheme.inkDark,
                height: 1.0,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialMobileScaffold({
    required BuildContext context,
    required AppColors colors,
    required AppStrings strings,
    required List<_NavDestinationSpec> destinations,
    required Widget activeTab,
    required Brightness brightness,
    required bool isDark,
    required bool soundEnabled,
  }) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 10,
        centerTitle: false,
        bottom: const BelgianTricolorBar(height: 3),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppBrandIcon(size: 26, borderRadius: 7),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                strings.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: colors.ink,
                ),
              ),
            ),
          ],
        ),
        actions: _buildMaterialAppBarActions(
          colors: colors,
          strings: strings,
          brightness: brightness,
          isDark: isDark,
          soundEnabled: soundEnabled,
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: SizedBox.expand(child: activeTab),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.border, width: 1),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarTheme.of(context).copyWith(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 10.5,
                letterSpacing: -0.2,
                overflow: TextOverflow.ellipsis,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? colors.primaryText : colors.inkMuted,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _activeIndex,
            onDestinationSelected: selectTab,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: <NavigationDestination>[
              for (final spec in destinations)
                NavigationDestination(
                  icon: Badge.count(
                    isLabelVisible: spec.badgeCount > 0,
                    count: spec.badgeCount,
                    backgroundColor: colors.amber,
                    textColor: AppTheme.inkDark,
                    child: Icon(spec.icon),
                  ),
                  selectedIcon: Badge.count(
                    isLabelVisible: spec.badgeCount > 0,
                    count: spec.badgeCount,
                    backgroundColor: colors.amber,
                    textColor: AppTheme.inkDark,
                    child: Icon(spec.selectedIcon),
                  ),
                  label: spec.label,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMaterialAppBarActions({
    required AppColors colors,
    required AppStrings strings,
    required Brightness brightness,
    required bool isDark,
    required bool soundEnabled,
  }) {
    return <Widget>[
      Tooltip(
        message: strings.languageToggleTooltip,
        child: LocaleSegmentedPill(
          currentLocale: widget.appState.locale,
          onSelect: widget.appState.setLocale,
          compact: true,
        ),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        padding: EdgeInsets.zero,
        onPressed: () => widget.appState.toggleDarkTheme(brightness),
        tooltip: strings.toggleThemeTooltip,
        icon: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          size: 20,
          color: isDark ? colors.amber : colors.inkMuted,
        ),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        padding: EdgeInsets.zero,
        onPressed: widget.appState.toggleSound,
        tooltip: soundEnabled
            ? strings.soundEnabledTooltip
            : strings.soundDisabledTooltip,
        icon: Icon(
          soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          size: 20,
          color: soundEnabled ? colors.primaryText : colors.inkMuted,
        ),
      ),
      const SizedBox(width: 4),
    ];
  }
}

class _NavDestinationSpec {
  const _NavDestinationSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.cupertinoIcon,
    required this.cupertinoSelectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final IconData cupertinoIcon;
  final IconData cupertinoSelectedIcon;
  final int badgeCount;
}

class _WebSidebarNavItem extends StatefulWidget {
  const _WebSidebarNavItem({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _NavDestinationSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_WebSidebarNavItem> createState() => _WebSidebarNavItemState();
}

class _WebSidebarNavItemState extends State<_WebSidebarNavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selected = widget.selected;
    final bgColor = selected
        ? colors.cardElevated
        : (_isHovered
              ? colors.cardElevated.withValues(alpha: 0.55)
              : Colors.transparent);
    final fgColor = selected ? colors.primaryText : colors.inkMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(9),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 2.5,
                    height: 18,
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.primaryAccent
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Icon(
                    selected ? widget.spec.selectedIcon : widget.spec.icon,
                    size: 19,
                    color: fgColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.spec.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? colors.ink : colors.inkMuted,
                      ),
                    ),
                  ),
                  if (widget.spec.badgeCount > 0) ...<Widget>[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.amberSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colors.amberBorder),
                      ),
                      child: Text(
                        widget.spec.badgeCount > 99
                            ? '99+'
                            : '${widget.spec.badgeCount}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colors.amberText,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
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
}

class _CompactRailNavItem extends StatefulWidget {
  const _CompactRailNavItem({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _NavDestinationSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CompactRailNavItem> createState() => _CompactRailNavItemState();
}

class _CompactRailNavItemState extends State<_CompactRailNavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selected = widget.selected;
    final pillColor = selected
        ? colors.primarySoft
        : (_isHovered ? colors.cardElevated.withValues(alpha: 0.72) : Colors.transparent);
    final fgColor = selected ? colors.primaryText : colors.inkMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 52,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Badge.count(
                  isLabelVisible: widget.spec.badgeCount > 0,
                  count: widget.spec.badgeCount,
                  backgroundColor: colors.amber,
                  textColor: AppTheme.inkDark,
                  child: Icon(
                    selected ? widget.spec.selectedIcon : widget.spec.icon,
                    size: 22,
                    color: fgColor,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.spec.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
