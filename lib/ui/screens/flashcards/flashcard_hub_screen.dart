import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../data/models/question.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import 'flashcard_play_screen.dart';

/// Flashcards mini-game hub offering Quick Mix (10), Missed Cards Drill,
/// Sprint (10) vs Full Deck mode selector, and all 8 official Category B topic decks.
class FlashcardHubScreen extends StatefulWidget {
  const FlashcardHubScreen({super.key, required this.appState, this.random});

  static const int sprintCardLimit = 10;

  final AppState appState;
  final Random? random;

  /// Launches a 10-card Quick Mix round weighted toward missed and unseen questions.
  static void launchQuickMix(
    BuildContext context, {
    required AppState appState,
    Random? random,
  }) {
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () => FlashcardEngine.buildFlashcardDeck(
        pool: appState.questions,
        progress: appState.progress,
        limit: sprintCardLimit,
        random: random,
        now: appState.now(),
      ),
      titleBuilder: () => appState.strings.quickMixDeckTitle,
    );
  }

  /// Launches a 10-card sprint round for a specific official [topic].
  static void launchTopicSprint(
    BuildContext context, {
    required AppState appState,
    required TopicId topic,
    Random? random,
  }) {
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () => FlashcardEngine.buildFlashcardDeck(
        pool: appState.questions,
        progress: appState.progress,
        topic: topic,
        limit: sprintCardLimit,
        random: random,
        now: appState.now(),
      ),
      titleBuilder: () => appState.strings.topicTitle(topic),
    );
  }

  /// Launches a drill round containing all bookmarked questions.
  static void launchBookmarksDrill(
    BuildContext context, {
    required AppState appState,
    Random? random,
  }) {
    final initialSavedIds = appState.progress.bookmarkedQuestionIds.toSet();
    if (initialSavedIds.isEmpty) {
      return;
    }
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () {
        final activeIds = appState.progress.bookmarkedQuestionIds.isNotEmpty
            ? appState.progress.bookmarkedQuestionIds.toSet()
            : initialSavedIds;
        return FlashcardEngine.buildFlashcardDeck(
          pool: appState.questions,
          progress: appState.progress,
          onlyQuestionIds: activeIds,
          random: random,
          now: appState.now(),
        );
      },
      titleBuilder: () {
        final count = appState.progress.bookmarkedQuestionIds.isNotEmpty
            ? appState.progress.bookmarkedQuestionIds.length
            : initialSavedIds.length;
        return appState.strings.savedCardsTitle(count);
      },
    );
  }

  /// Launches a 10-card sprint targeting major infractions (-5 pts).
  static void launchMajorInfractionsDrill(
    BuildContext context, {
    required AppState appState,
    Random? random,
  }) {
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () => FlashcardEngine.buildFlashcardDeck(
        pool: appState.questions,
        progress: appState.progress,
        onlyMajorInfractions: true,
        limit: sprintCardLimit,
        random: random,
        now: appState.now(),
      ),
      titleBuilder: () => appState.strings.drillMajorInfractionsButton,
    );
  }

  /// Launches a spaced-repetition review round of questions currently due.
  static void launchDueReviewDrill(
    BuildContext context, {
    required AppState appState,
    Random? random,
  }) {
    final initialDueIds = FlashcardEngine.dueReviewQuestionIds(
      appState.progress,
      appState.now(),
    );
    if (initialDueIds.isEmpty) {
      return;
    }
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () {
        final activeDueIds = FlashcardEngine.dueReviewQuestionIds(
          appState.progress,
          appState.now(),
        );
        final targetIds = activeDueIds.isNotEmpty ? activeDueIds : initialDueIds;
        return FlashcardEngine.buildFlashcardDeck(
          pool: appState.questions,
          progress: appState.progress,
          onlyQuestionIds: targetIds,
          random: random,
          now: appState.now(),
        );
      },
      titleBuilder: () {
        final activeDueIds = FlashcardEngine.dueReviewQuestionIds(
          appState.progress,
          appState.now(),
        );
        final count = activeDueIds.isNotEmpty
            ? activeDueIds.length
            : initialDueIds.length;
        return appState.strings.dueReviewBannerTitle(count);
      },
    );
  }

  /// Launches a Missed Cards Drill round targeting `appState.progress.missedQueue`.
  static void launchMissedDrill(
    BuildContext context, {
    required AppState appState,
    Random? random,
  }) {
    final initialMissedIds = appState.progress.missedQueue.keys.toSet();
    if (initialMissedIds.isEmpty) {
      return;
    }
    _pushPlaySession(
      context,
      appState: appState,
      deckBuilder: () {
        final activeIds = appState.progress.missedQueue.isNotEmpty
            ? appState.progress.missedQueue.keys.toSet()
            : initialMissedIds;
        return FlashcardEngine.buildFlashcardDeck(
          pool: appState.questions,
          progress: appState.progress,
          onlyQuestionIds: activeIds,
          random: random,
          now: appState.now(),
        );
      },
      titleBuilder: () {
        final count = appState.progress.missedQueue.isNotEmpty
            ? appState.progress.missedQueue.length
            : initialMissedIds.length;
        return appState.strings.missedDeckTitle(count);
      },
    );
  }

  static void _pushPlaySession(
    BuildContext context, {
    required AppState appState,
    required List<ExamQuestionItem> Function() deckBuilder,
    required String Function() titleBuilder,
  }) {
    final navigator = Navigator.of(context);

    void open({required bool replace}) {
      if (!navigator.mounted) {
        return;
      }
      final deck = deckBuilder();
      if (deck.isEmpty) {
        return;
      }
      final route = PlatformAdaptive.adaptivePageRoute<void>(
        context: navigator.context,
        builder: (_) => FlashcardPlayScreen(
          deck: deck,
          deckTitle: titleBuilder(),
          appState: appState,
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

  @override
  State<FlashcardHubScreen> createState() => _FlashcardHubScreenState();
}

class _FlashcardHubScreenState extends State<FlashcardHubScreen> {
  bool _isSprintMode = true;

  void _launchTopic(BuildContext context, TopicId topic) {
    final limit = _isSprintMode ? FlashcardHubScreen.sprintCardLimit : null;
    FlashcardHubScreen._pushPlaySession(
      context,
      appState: widget.appState,
      deckBuilder: () => FlashcardEngine.buildFlashcardDeck(
        pool: widget.appState.questions,
        progress: widget.appState.progress,
        topic: topic,
        limit: limit,
        random: widget.random,
        now: widget.appState.now(),
      ),
      titleBuilder: () => widget.appState.strings.topicTitle(topic),
    );
  }

  static IconData _iconForTopic(TopicId topic) {
    return switch (topic) {
      TopicId.speedRegions => Icons.speed_rounded,
      TopicId.roadSigns => Icons.signpost_rounded,
      TopicId.signalsAgents => Icons.traffic_rounded,
      TopicId.priority => Icons.alt_route_rounded,
      TopicId.parking => Icons.local_parking_rounded,
      TopicId.maneuversMotorway => Icons.add_road_rounded,
      TopicId.safetyInfractions => Icons.health_and_safety_rounded,
      TopicId.vehicleDocs => Icons.directions_car_filled_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;
        final progress = widget.appState.progress;
        final missedCount = progress.missedQueue.length;
        final savedCount = progress.bookmarkedQuestionIds.length;
        final dueReviewCount = widget.appState.readiness.dueReviewCount;

        final totalByTopic = <TopicId, int>{
          for (final topic in TopicId.values) topic: 0,
        };
        final masteredByTopic = <TopicId, int>{
          for (final topic in TopicId.values) topic: 0,
        };
        for (final question in widget.appState.questions) {
          totalByTopic[question.topic] =
              (totalByTopic[question.topic] ?? 0) + 1;
          if (progress.masteredQuestionIds.contains(question.id)) {
            masteredByTopic[question.topic] =
                (masteredByTopic[question.topic] ?? 0) + 1;
          }
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;
            final hPad = isWide ? 28.0 : 16.0;

            final quickMixCard = _QuickMixHeroCard(
              strings: strings,
              onTap: () => FlashcardHubScreen.launchQuickMix(
                context,
                appState: widget.appState,
                random: widget.random,
              ),
            );

            final missedCard = _MissedCardsDrillCard(
              missedCount: missedCount,
              strings: strings,
              onTap: missedCount > 0
                  ? () => FlashcardHubScreen.launchMissedDrill(
                      context,
                      appState: widget.appState,
                      random: widget.random,
                    )
                  : null,
            );

            final savedCard = _BookmarkedCardsCard(
              savedCount: savedCount,
              strings: strings,
              onTap: savedCount > 0
                  ? () => FlashcardHubScreen.launchBookmarksDrill(
                      context,
                      appState: widget.appState,
                      random: widget.random,
                    )
                  : null,
            );

            final dueReviewBanner = dueReviewCount > 0
                ? _DueReviewBannerCard(
                    dueCount: dueReviewCount,
                    strings: strings,
                    onTap: () => FlashcardHubScreen.launchDueReviewDrill(
                      context,
                      appState: widget.appState,
                      random: widget.random,
                    ),
                  )
                : null;

            final modeSelector = _DeckModeSelectorPill(
              isSprintMode: _isSprintMode,
              strings: strings,
              onChanged: (isSprint) {
                if (_isSprintMode != isSprint) {
                  setState(() {
                    _isSprintMode = isSprint;
                  });
                }
              },
            );

            Widget buildTopicCard(TopicId topic) {
              return _TopicDeckCard(
                topic: topic,
                icon: _iconForTopic(topic),
                mastered: masteredByTopic[topic] ?? 0,
                total: totalByTopic[topic] ?? 0,
                isSprintMode: _isSprintMode,
                strings: strings,
                onTap: () => _launchTopic(context, topic),
              );
            }

            return ListView(
              physics: PlatformAdaptive.scrollPhysics(context),
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 28),
              children: <Widget>[
                Text(
                  strings.flashcardsHubTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),

                // 1 & 2. Hero row: 2-column on desktop, stacked on mobile
                if (isWide)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(child: quickMixCard),
                        const SizedBox(width: 14),
                        Expanded(child: missedCard),
                      ],
                    ),
                  )
                else ...<Widget>[
                  quickMixCard,
                  const SizedBox(height: 12),
                  missedCard,
                ],
                const SizedBox(height: 12),

                // 2b. Bookmarked Cards & conditional Spaced-Repetition Due Review
                if (dueReviewBanner != null && isWide)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(child: dueReviewBanner),
                        const SizedBox(width: 14),
                        Expanded(child: savedCard),
                      ],
                    ),
                  )
                else if (dueReviewBanner != null) ...<Widget>[
                  dueReviewBanner,
                  const SizedBox(height: 12),
                  savedCard,
                ] else
                  savedCard,
                SizedBox(height: isWide ? 24 : 20),

                // 3. Topics Section Header + Sprint (10) vs Full Deck Mode Selector Pill
                if (isWide)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          strings.topicsSectionTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(width: 240, child: modeSelector),
                    ],
                  )
                else ...<Widget>[
                  Text(
                    strings.topicsSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  modeSelector,
                ],
                const SizedBox(height: 14),

                // 4. All 8 Official Category B Topic Decks (2-col grid on desktop)
                if (isWide)
                  for (
                    var i = 0;
                    i < TopicId.values.length;
                    i += 2
                  ) ...<Widget>[
                    if (i > 0) const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(child: buildTopicCard(TopicId.values[i])),
                          const SizedBox(width: 12),
                          Expanded(
                            child: i + 1 < TopicId.values.length
                                ? buildTopicCard(TopicId.values[i + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ]
                else
                  for (var i = 0; i < TopicId.values.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: 10),
                    buildTopicCard(TopicId.values[i]),
                  ],
              ],
            );
          },
        );
      },
    );
  }
}

class _QuickMixHeroCard extends StatelessWidget {
  const _QuickMixHeroCard({required this.strings, required this.onTap});

  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF1D4ED8) : AppTheme.belgianBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? const Color(0xFF3B82F6) : AppTheme.belgianBlueDeep,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      strings.quickMixDeckTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      strings.quickMixDeckSubtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.38,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissedCardsDrillCard extends StatelessWidget {
  const _MissedCardsDrillCard({
    required this.missedCount,
    required this.strings,
    required this.onTap,
  });

  final int missedCount;
  final AppStrings strings;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasMissed = missedCount > 0;
    final accent = hasMissed ? colors.amber : colors.green;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: <Widget>[
                Container(width: 3, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 14, 14, 14),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          hasMissed
                              ? Icons.replay_rounded
                              : Icons.check_circle_outline_rounded,
                          color: hasMissed
                              ? colors.amberText
                              : colors.greenText,
                          size: 20,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                hasMissed
                                    ? strings.missedDeckTitle(missedCount)
                                    : strings.missedDeckEmpty,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: hasMissed
                                      ? colors.ink
                                      : colors.greenText,
                                ),
                              ),
                              if (hasMissed) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  strings.reviewMissedBannerSubtitle,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (hasMissed) ...<Widget>[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 19,
                            color: colors.inkMuted,
                          ),
                        ],
                      ],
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

class _BookmarkedCardsCard extends StatelessWidget {
  const _BookmarkedCardsCard({
    required this.savedCount,
    required this.strings,
    required this.onTap,
  });

  final int savedCount;
  final AppStrings strings;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasSaved = savedCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: <Widget>[
                if (hasSaved) Container(width: 3, color: colors.amber),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          hasSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: hasSaved ? colors.amberText : colors.inkMuted,
                          size: 19,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            hasSaved
                                ? strings.savedCardsTitle(savedCount)
                                : strings.savedCardsEmpty,
                            style: TextStyle(
                              fontSize: hasSaved ? 13.5 : 13,
                              fontWeight: hasSaved
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: hasSaved ? colors.ink : colors.inkMuted,
                            ),
                          ),
                        ),
                        if (hasSaved) ...<Widget>[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 19,
                            color: colors.inkMuted,
                          ),
                        ],
                      ],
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

class _DueReviewBannerCard extends StatelessWidget {
  const _DueReviewBannerCard({
    required this.dueCount,
    required this.strings,
    required this.onTap,
  });

  final int dueCount;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: <Widget>[
                Container(width: 3, color: colors.primaryAccent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.event_repeat_rounded,
                          color: colors.primaryText,
                          size: 19,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                strings.dueReviewBannerTitle(dueCount),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: colors.ink,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                strings.dueReviewBannerSubtitle,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: colors.inkMuted,
                        ),
                      ],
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

class _DeckModeSelectorPill extends StatelessWidget {
  const _DeckModeSelectorPill({
    required this.isSprintMode,
    required this.strings,
    required this.onChanged,
  });

  final bool isSprintMode;
  final AppStrings strings;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    if (PlatformAdaptive.isCupertino(context)) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<bool>(
          groupValue: isSprintMode,
          backgroundColor: colors.cardElevated,
          thumbColor: colors.card,
          onValueChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
          children: <bool, Widget>{
            true: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Text(
                strings.sprint10Button,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: isSprintMode ? FontWeight.w700 : FontWeight.w500,
                  color: isSprintMode ? colors.ink : colors.inkMuted,
                ),
              ),
            ),
            false: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Text(
                strings.fullDeckModeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: !isSprintMode ? FontWeight.w700 : FontWeight.w500,
                  color: !isSprintMode ? colors.ink : colors.inkMuted,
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
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.border, width: 1.0),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ModeOptionButton(
              icon: Icons.bolt_rounded,
              label: strings.sprint10Button,
              selected: isSprintMode,
              onTap: () => onChanged(true),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: _ModeOptionButton(
              icon: Icons.layers_rounded,
              label: strings.fullDeckModeLabel,
              selected: !isSprintMode,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeOptionButton extends StatelessWidget {
  const _ModeOptionButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: selected ? colors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected ? colors.border : Colors.transparent,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? colors.primaryText : colors.inkMuted,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? colors.ink : colors.inkMuted,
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

class _TopicDeckCard extends StatefulWidget {
  const _TopicDeckCard({
    required this.topic,
    required this.icon,
    required this.mastered,
    required this.total,
    required this.isSprintMode,
    required this.strings,
    required this.onTap,
  });

  final TopicId topic;
  final IconData icon;
  final int mastered;
  final int total;
  final bool isSprintMode;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  State<_TopicDeckCard> createState() => _TopicDeckCardState();
}

class _TopicDeckCardState extends State<_TopicDeckCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isCupertino = PlatformAdaptive.isCupertino(context);
    final fraction = widget.total <= 0
        ? 0.0
        : (widget.mastered / widget.total).clamp(0.0, 1.0);
    final isComplete = widget.total > 0 && widget.mastered >= widget.total;

    return MouseRegion(
      cursor: widget.total > 0
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: (_isHovered && widget.total > 0)
                ? colors.primaryBorder
                : colors.border,
            width: 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashFactory: isCupertino ? NoSplash.splashFactory : null,
          onTap: widget.total > 0 ? widget.onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isComplete ? colors.greenSoft : colors.cardElevated,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: isComplete ? colors.greenBorder : colors.border,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 18,
                    color: isComplete ? colors.greenText : colors.inkMuted,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              widget.strings.topicTitle(widget.topic),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: colors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: colors.inkMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.strings.topicDescription(widget.topic),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: fraction,
                                minHeight: 5,
                                color: isComplete
                                    ? colors.green
                                    : colors.primaryAccent,
                                backgroundColor: colors.progressTrack,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (!widget.isSprintMode)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                widget.strings.fullDeckButton(widget.total),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.primaryText,
                                ),
                              ),
                            ),
                          Text(
                            '${widget.mastered} / ${widget.total}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isComplete
                                  ? colors.greenText
                                  : colors.inkMuted,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
        ),
      ),
    );
  }
}
