import 'package:flutter/material.dart';

import '../../domain/exam_generator.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/locale_segmented_pill.dart';
import 'exam/exam_intro_screen.dart';
import 'flashcards/flashcard_hub_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';

/// Responsive portrait-first application shell with bespoke icon, live `FR | NL`
/// pill, Light/Dark theme toggle, sound toggle, centered 560dp content column,
/// and 4-destination bottom bar.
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
    FlashcardHubScreen.launchQuickMix(context, appState: widget.appState);
  }

  void _handleReviewMissed() {
    if (widget.onReviewMissedTap != null) {
      widget.onReviewMissedTap!();
      return;
    }
    FlashcardHubScreen.launchMissedDrill(context, appState: widget.appState);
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
                FlashcardHubScreen(appState: widget.appState),
          2 =>
            widget.examTabBuilder?.call(context) ??
                ExamIntroScreen(appState: widget.appState),
          _ => ProgressScreen(appState: widget.appState),
        };

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 12,
            bottom: const BelgianTricolorBar(height: 3),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AppBrandIcon(size: 30, borderRadius: 8),
                const SizedBox(width: 8),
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
            actions: <Widget>[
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
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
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
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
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
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.border, width: 1),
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
