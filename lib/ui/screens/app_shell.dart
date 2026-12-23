import 'package:flutter/material.dart';

import '../../data/models/question.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'progress_screen.dart';

/// Responsive portrait-first application shell with top bilingual `FR | NL` pill,
/// sound toggle, centered 560dp content column, and 4-destination bottom bar.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.appState,
    this.flashcardsTabBuilder,
    this.examTabBuilder,
    this.onQuickMixTap,
    this.onReviewMissedTap,
    this.onStartExamTap,
  });

  final AppState appState;
  final WidgetBuilder? flashcardsTabBuilder;
  final WidgetBuilder? examTabBuilder;
  final VoidCallback? onQuickMixTap;
  final VoidCallback? onReviewMissedTap;
  final VoidCallback? onStartExamTap;

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void selectTab(int index) {
    if (index < 0 || index > 3 || index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleQuickMix() {
    if (widget.onQuickMixTap != null) {
      widget.onQuickMixTap!();
      return;
    }
    selectTab(1);
  }

  void _handleReviewMissed() {
    if (widget.onReviewMissedTap != null) {
      widget.onReviewMissedTap!();
      return;
    }
    selectTab(1);
  }

  void _handleStartExam() {
    if (widget.onStartExamTap != null) {
      widget.onStartExamTap!();
      return;
    }
    selectTab(2);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;
        final soundEnabled = widget.appState.soundEnabled;

        final Widget activeTab = switch (_selectedIndex) {
          0 => HomeScreen(
            appState: widget.appState,
            onQuickMixTap: _handleQuickMix,
            onPickTopicTap: () => selectTab(1),
            onStartExamTap: _handleStartExam,
            onReviewMissedTap: _handleReviewMissed,
          ),
          1 =>
            widget.flashcardsTabBuilder?.call(context) ??
                _PlaceholderModeTab(
                  icon: Icons.style_rounded,
                  accentColor: AppTheme.belgianBlue,
                  title: strings.flashcardsHubTitle,
                  subtitle: strings.quickMixDeckSubtitle,
                ),
          2 =>
            widget.examTabBuilder?.call(context) ??
                _PlaceholderModeTab(
                  icon: Icons.fact_check_rounded,
                  accentColor: AppTheme.dangerRed,
                  title: strings.examIntroTitle,
                  subtitle: strings.examIntroSubtitle,
                ),
          _ => ProgressScreen(appState: widget.appState),
        };

        return Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppTheme.cardBorder),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.belgianBlue,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(color: AppTheme.belgianBlue, spreadRadius: 1),
                    ],
                  ),
                  child: const Text(
                    'B',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    strings.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppTheme.inkDark,
                    ),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              Tooltip(
                message: strings.languageToggleTooltip,
                child: _LanguageSegmentedPill(
                  currentLocale: widget.appState.locale,
                  onSelect: widget.appState.setLocale,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: widget.appState.toggleSound,
                tooltip: soundEnabled
                    ? strings.soundEnabledTooltip
                    : strings.soundDisabledTooltip,
                icon: Icon(
                  soundEnabled ? Icons.volume_up : Icons.volume_off,
                  color: soundEnabled
                      ? AppTheme.belgianBlue
                      : AppTheme.inkMuted,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: SizedBox.expand(child: activeTab),
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppTheme.cardBorder, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: selectTab,
              destinations: <NavigationDestination>[
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: strings.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.style_outlined),
                  selectedIcon: const Icon(Icons.style_rounded),
                  label: strings.navFlashcards,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.fact_check_outlined),
                  selectedIcon: const Icon(Icons.fact_check_rounded),
                  label: strings.navExam,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: strings.navProgress,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageSegmentedPill extends StatelessWidget {
  const _LanguageSegmentedPill({
    required this.currentLocale,
    required this.onSelect,
  });

  final AppLocale currentLocale;
  final ValueChanged<AppLocale> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _LocalePillOption(
            code: 'FR',
            isSelected: currentLocale == AppLocale.fr,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _LocalePillOption(
            code: 'NL',
            isSelected: currentLocale == AppLocale.nl,
            onTap: () => onSelect(AppLocale.nl),
          ),
        ],
      ),
    );
  }
}

class _LocalePillOption extends StatelessWidget {
  const _LocalePillOption({
    required this.code,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppTheme.belgianBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : AppTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderModeTab extends StatelessWidget {
  const _PlaceholderModeTab({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: <Widget>[
                Icon(icon, size: 42, color: accentColor),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
