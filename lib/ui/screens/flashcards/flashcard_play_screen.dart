import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/question.dart';
import '../../../data/models/user_progress.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import '../../widgets/choice_tile.dart';
import '../../widgets/locale_segmented_pill.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import 'flashcard_summary_screen.dart';

/// Full-screen distraction-free arcade flashcard gameplay screen with live combo
/// multiplier, instant single-tap locked feedback, missed-card graduation status,
/// exit confirmation guard, keyboard shortcuts (`1-4`/`A-D` + `Enter`), and FR|NL toggle.
class FlashcardPlayScreen extends StatefulWidget {
  const FlashcardPlayScreen({
    super.key,
    required this.deck,
    required this.deckTitle,
    required this.appState,
    this.onReplay,
  });

  final List<ExamQuestionItem> deck;
  final String deckTitle;
  final AppState appState;
  final VoidCallback? onReplay;

  @override
  State<FlashcardPlayScreen> createState() => _FlashcardPlayScreenState();
}

class _FlashcardPlayScreenState extends State<FlashcardPlayScreen> {
  static const List<String> _choiceLetters = <String>['A', 'B', 'C', 'D'];

  final ScrollController _scrollController = ScrollController();
  final FocusNode _keyboardFocusNode = FocusNode();
  final GlobalKey _explanationKey = GlobalKey();

  late final PlayerRank _initialRank;

  int _currentIndex = 0;
  bool _answered = false;
  bool _isCompletingRound = false;
  bool _isExitDialogOpen = false;
  String? _selectedChoiceId;

  int _comboStreak = 0;
  int _maxCombo = 0;
  int _correctCount = 0;
  int _sessionXp = 0;
  int _lastAwardedXp = 0;
  int? _missedConsecutiveAfterAnswer;
  bool _didGraduateFromMissed = false;

  final List<ExamQuestionItem> _missedInRound = <ExamQuestionItem>[];
  Future<void>? _lastAnswerSave;

  @override
  void initState() {
    super.initState();
    _initialRank = FlashcardEngine.rankForXp(widget.appState.progress.xp);
  }

  @override
  void dispose() {
    unawaited(widget.appState.tts.stop());
    _keyboardFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleChoiceTap(Choice choice) {
    // Strict synchronous single-tap guard (Review Focus #4):
    // Prevents rapid double-taps from double-awarding XP or skipping cards.
    if (_answered || _isCompletingRound || widget.deck.isEmpty) {
      return;
    }

    final currentItem = widget.deck[_currentIndex];
    final question = currentItem.question;
    final isCorrect = choice.id == question.correctChoiceId;
    final priorMissedCount = widget.appState.progress.missedQueue[question.id];

    int? nextMissedCount;
    bool graduated = false;
    if (priorMissedCount != null) {
      if (isCorrect) {
        final updated = priorMissedCount + 1;
        if (updated >= FlashcardEngine.missedGraduationTarget) {
          graduated = true;
        } else {
          nextMissedCount = updated;
        }
      } else {
        nextMissedCount = 0;
      }
    }

    int earnedXp = 0;
    setState(() {
      _answered = true;
      _selectedChoiceId = choice.id;
      _missedConsecutiveAfterAnswer = nextMissedCount;
      _didGraduateFromMissed = graduated;
      if (isCorrect) {
        _comboStreak += 1;
        if (_comboStreak > _maxCombo) {
          _maxCombo = _comboStreak;
        }
        _correctCount += 1;
        earnedXp = FlashcardEngine.xpForCorrectAnswer(_comboStreak);
        _lastAwardedXp = earnedXp;
        _sessionXp += earnedXp;
      } else {
        _comboStreak = 0;
        _lastAwardedXp = 0;
        _missedInRound.add(currentItem);
      }
    });

    _lastAnswerSave = widget.appState.recordFlashcardAnswer(
      questionId: question.id,
      isCorrect: isCorrect,
      xpEarned: earnedXp,
    );

    if (isCorrect) {
      unawaited(
        widget.appState.feedback.playCorrect(
          enabled: widget.appState.soundEnabled,
        ),
      );
    } else {
      unawaited(
        widget.appState.feedback.playWrong(
          enabled: widget.appState.soundEnabled,
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_answered) {
        return;
      }
      final explanationCtx = _explanationKey.currentContext;
      if (explanationCtx != null) {
        Scrollable.ensureVisible(
          explanationCtx,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: 1.0,
        );
      }
    });
  }

  Future<void> _handleNext() async {
    if (!_answered || _isCompletingRound || widget.deck.isEmpty) {
      return;
    }

    unawaited(widget.appState.tts.stop());

    if (_currentIndex + 1 < widget.deck.length) {
      setState(() {
        _currentIndex += 1;
        _answered = false;
        _selectedChoiceId = null;
        _lastAwardedXp = 0;
        _missedConsecutiveAfterAnswer = null;
        _didGraduateFromMissed = false;
      });
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      return;
    }

    setState(() {
      _isCompletingRound = true;
    });

    if (_lastAnswerSave != null) {
      await _lastAnswerSave;
    }

    final roundBonus = FlashcardEngine.roundCompletionBonus(
      correct: _correctCount,
      total: widget.deck.length,
    );
    await widget.appState.awardRoundBonus(roundBonus);

    if (!mounted) {
      return;
    }

    final newRank = FlashcardEngine.rankForXp(widget.appState.progress.xp);
    Navigator.of(context).pushReplacement(
      PlatformAdaptive.adaptivePageRoute<void>(
        context: context,
        builder: (_) => FlashcardSummaryScreen(
          deckTitle: widget.deckTitle,
          totalCards: widget.deck.length,
          correctCount: _correctCount,
          maxCombo: _maxCombo,
          xpEarned: _sessionXp,
          roundBonusXp: roundBonus,
          previousRank: _initialRank,
          newRank: newRank,
          missedInRound: List<ExamQuestionItem>.unmodifiable(_missedInRound),
          appState: widget.appState,
          onPlayAgain: widget.onReplay,
        ),
      ),
    );
  }

  Future<void> _requestExit() async {
    if (_isExitDialogOpen || _isCompletingRound || !mounted) {
      return;
    }
    unawaited(widget.appState.tts.stop());
    // Zero-friction exit when the learner hasn't answered anything yet.
    if (_currentIndex == 0 && !_answered) {
      Navigator.of(context).pop();
      return;
    }

    _isExitDialogOpen = true;
    final strings = widget.appState.strings;
    final shouldExit = await PlatformAdaptive.showConfirmDialog(
      context: context,
      title: strings.exitFlashcardsDialogTitle,
      message: strings.exitFlashcardsDialogMessage,
      cancelLabel: strings.keepPlayingButton,
      confirmLabel: strings.confirmExitFlashcardsButton,
      isDestructive: true,
    );
    _isExitDialogOpen = false;
    if (shouldExit == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _isExitDialogOpen || widget.deck.isEmpty) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      unawaited(_requestExit());
      return KeyEventResult.handled;
    }

    if (!_answered && !_isCompletingRound) {
      final choices = widget.deck[_currentIndex].shuffledChoices;
      final index = switch (key) {
        LogicalKeyboardKey.digit1 ||
        LogicalKeyboardKey.numpad1 ||
        LogicalKeyboardKey.keyA => 0,
        LogicalKeyboardKey.digit2 ||
        LogicalKeyboardKey.numpad2 ||
        LogicalKeyboardKey.keyB => 1,
        LogicalKeyboardKey.digit3 ||
        LogicalKeyboardKey.numpad3 ||
        LogicalKeyboardKey.keyC => 2,
        LogicalKeyboardKey.digit4 ||
        LogicalKeyboardKey.numpad4 ||
        LogicalKeyboardKey.keyD => 3,
        _ => -1,
      };
      if (index >= 0 && index < choices.length) {
        _handleChoiceTap(choices[index]);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (_answered &&
        !_isCompletingRound &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space)) {
      unawaited(_handleNext());
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  ChoiceTileState _tileStateFor(Choice choice, String correctChoiceId) {
    if (!_answered) {
      return ChoiceTileState.idle;
    }
    if (choice.id == correctChoiceId) {
      return ChoiceTileState.correct;
    }
    if (choice.id == _selectedChoiceId) {
      return ChoiceTileState.wrong;
    }
    return ChoiceTileState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        _requestExit();
      },
      child: Focus(
        focusNode: _keyboardFocusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final strings = widget.appState.strings;
            final colors = AppColors.of(context);
            final windowWidth = MediaQuery.sizeOf(context).width;
            final isWide = windowWidth >= 840;
            final contentWidth =
                isWide ? AppTheme.maxStudyWidth : AppTheme.maxContentWidth;
            final showKeyboardHint = windowWidth >= 720;

            if (widget.deck.isEmpty) {
              return Scaffold(
                appBar: AppBar(title: Text(widget.deckTitle)),
                body: Center(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(strings.backToDecksButton),
                  ),
                ),
              );
            }

            final currentItem = widget.deck[_currentIndex];
            final question = currentItem.question;
            final isLastCard = _currentIndex + 1 >= widget.deck.length;

            return Scaffold(
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _buildTopHud(
                          context,
                          strings,
                          question: question,
                          isWide: isWide,
                        ),
                        _buildProgressBar(colors, isWide: isWide),
                        Flexible(
                          fit: FlexFit.loose,
                          child: SingleChildScrollView(
                            physics: PlatformAdaptive.scrollPhysics(context),
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  child: _QuestionPromptCard(
                                    key: ValueKey<String>(question.id),
                                    question: question,
                                    locale: widget.appState.locale,
                                    strings: strings,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                for (
                                  var i = 0;
                                  i < currentItem.shuffledChoices.length;
                                  i++
                                ) ...<Widget>[
                                  if (i > 0) const SizedBox(height: 10),
                                  ChoiceTile(
                                    letter: i < _choiceLetters.length
                                        ? _choiceLetters[i]
                                        : String.fromCharCode(65 + i),
                                    text: currentItem.shuffledChoices[i].text
                                        .of(widget.appState.locale),
                                    state: _tileStateFor(
                                      currentItem.shuffledChoices[i],
                                      question.correctChoiceId,
                                    ),
                                    strings: strings,
                                    onTap: _answered
                                        ? null
                                        : () => _handleChoiceTap(
                                            currentItem.shuffledChoices[i],
                                          ),
                                  ),
                                ],
                                if (_answered) ...<Widget>[
                                  const SizedBox(height: 14),
                                  Padding(
                                    key: _explanationKey,
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _RuleExplanationCard(
                                      question: question,
                                      isCorrect:
                                          _selectedChoiceId ==
                                          question.correctChoiceId,
                                      awardedXp: _lastAwardedXp,
                                      missedConsecutiveCount:
                                          _missedConsecutiveAfterAnswer,
                                      didGraduateFromMissed:
                                          _didGraduateFromMissed,
                                      locale: widget.appState.locale,
                                      strings: strings,
                                    ),
                                  ),
                                ],
                                if (showKeyboardHint) ...<Widget>[
                                  const SizedBox(height: 14),
                                  Text(
                                    strings.keyboardShortcutsHint,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.inkMuted.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (_answered)
                          _buildNextFooter(
                            context: context,
                            strings: strings,
                            isLastCard: isLastCard,
                            isWide: isWide,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHud(
    BuildContext context,
    AppStrings strings, {
    required Question question,
    required bool isWide,
  }) {
    final colors = AppColors.of(context);
    final multiplier = FlashcardEngine.multiplierForStreak(_comboStreak);
    final isHotCombo = _comboStreak >= 3;
    final isBookmarked = widget.appState.isBookmarked(question.id);
    final listenIcon = PlatformAdaptive.isCupertino(context)
        ? CupertinoIcons.volume_up
        : Icons.volume_up_rounded;

    final Widget comboBadge = isHotCombo
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: colors.amberSoft,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: colors.amberBorder, width: 1.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 13,
                  color: colors.amberText,
                ),
                const SizedBox(width: 2.5),
                Text(
                  strings.comboMultiplierBadge(multiplier),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: colors.amberText,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: Text(
              strings.comboMultiplierBadge(multiplier),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.inkMuted,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          );

    final Widget animatedCombo = isHotCombo
        ? TweenAnimationBuilder<double>(
            key: ValueKey<int>(_comboStreak),
            tween: Tween<double>(begin: 0.88, end: 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: comboBadge,
          )
        : comboBadge;

    final Widget sessionXpBadge = _sessionXp > 0
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: colors.greenSoft,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: colors.greenBorder, width: 1.0),
            ),
            child: Text(
              '+$_sessionXp XP',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: colors.greenText,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: Text(
              '+$_sessionXp XP',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.inkMuted,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          );

    return Container(
      margin: isWide ? const EdgeInsets.fromLTRB(16, 14, 16, 0) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: isWide
            ? const BorderRadius.vertical(top: Radius.circular(14))
            : BorderRadius.zero,
        border: isWide
            ? Border(
                top: BorderSide(color: colors.border),
                left: BorderSide(color: colors.border),
                right: BorderSide(color: colors.border),
              )
            : Border(bottom: BorderSide(color: colors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: Row(
        children: <Widget>[
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            tooltip: strings.closeFlashcardsTooltip,
            onPressed: _requestExit,
            icon: Icon(
              PlatformAdaptive.closeIcon(context),
              color: colors.ink,
              size: 21,
            ),
          ),
          const SizedBox(width: 2),
          Text(
            strings.cardCounter(_currentIndex + 1, widget.deck.length),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: colors.ink,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    animatedCombo,
                    const SizedBox(width: 6),
                    sessionXpBadge,
                    const SizedBox(width: 6),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: strings.listenQuestionTooltip,
                      onPressed: () => unawaited(
                        widget.appState.tts.speak(
                          question.prompt.of(widget.appState.locale),
                          widget.appState.locale,
                        ),
                      ),
                      icon: Icon(
                        listenIcon,
                        size: 19,
                        color: colors.inkMuted,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: isBookmarked
                          ? strings.bookmarkedTooltip
                          : strings.bookmarkTooltip,
                      onPressed: () =>
                          widget.appState.toggleBookmark(question.id),
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        size: 19,
                        color: isBookmarked ? colors.amberText : colors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    LocaleSegmentedPill(
                      currentLocale: widget.appState.locale,
                      onSelect: widget.appState.setLocale,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(AppColors colors, {required bool isWide}) {
    final completedSteps = _currentIndex + (_answered ? 1 : 0);
    final progress = widget.deck.isEmpty
        ? 0.0
        : (completedSteps / widget.deck.length).clamp(0.0, 1.0);

    final bar = LinearProgressIndicator(
      value: progress,
      minHeight: 4,
      backgroundColor: colors.border,
      color: colors.primaryAccent,
    );
    if (!isWide) {
      return bar;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
        child: bar,
      ),
    );
  }

  Widget _buildNextFooter({
    required BuildContext context,
    required AppStrings strings,
    required bool isLastCard,
    required bool isWide,
  }) {
    final colors = AppColors.of(context);
    final label = isLastCard
        ? strings.viewRoundSummaryButton
        : strings.nextQuestionButton;

    return Container(
      width: double.infinity,
      margin: isWide ? const EdgeInsets.fromLTRB(16, 0, 16, 14) : EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(16, 11, 16, 13),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: isWide ? BorderRadius.circular(14) : BorderRadius.zero,
        border: isWide
            ? Border.all(color: colors.border, width: 1)
            : Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: FilledButton.icon(
        onPressed: _isCompletingRound ? null : _handleNext,
        iconAlignment: IconAlignment.end,
        icon: Icon(
          isLastCard ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
          size: 18,
        ),
        label: Text(label),
      ),
    );
  }
}

class _QuestionPromptCard extends StatelessWidget {
  const _QuestionPromptCard({
    super.key,
    required this.question,
    required this.locale,
    required this.strings,
  });

  final Question question;
  final AppLocale locale;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.topicTitle(question.topic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                RegionBadge(region: question.region, strings: strings),
              ],
            ),
            if (question.visual != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: colors.cardElevated.withValues(
                    alpha: isDark ? 0.55 : 0.65,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.75),
                    width: 1.0,
                  ),
                ),
                child: Center(
                  child: RoadSignView(
                    visual: question.visual!,
                    locale: locale,
                    height: 136,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              question.prompt.of(locale),
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w600,
                height: 1.45,
                letterSpacing: -0.2,
                color: colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleExplanationCard extends StatelessWidget {
  const _RuleExplanationCard({
    required this.question,
    required this.isCorrect,
    required this.awardedXp,
    required this.missedConsecutiveCount,
    required this.didGraduateFromMissed,
    required this.locale,
    required this.strings,
  });

  final Question question;
  final bool isCorrect;
  final int awardedXp;
  final int? missedConsecutiveCount;
  final bool didGraduateFromMissed;
  final AppLocale locale;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accentColor = isCorrect ? colors.green : colors.red;
    final bgColor = isCorrect ? colors.greenSoft : colors.redSoft;
    final borderColor = isCorrect ? colors.greenBorder : colors.redBorder;
    final headingColor = isCorrect ? colors.greenText : colors.redText;
    final ruleRef = question.ruleRef?.trim();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1.0 - value) * 8),
          child: child,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 3.5, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 7,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                size: 17,
                                color: headingColor,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isCorrect
                                    ? strings.correctAnswerHeading
                                    : strings.wrongAnswerHeading,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: headingColor,
                                ),
                              ),
                            ],
                          ),
                          if (isCorrect)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.green,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '+$awardedXp XP',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFeatures: <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.redBorder),
                              ),
                              child: Text(
                                strings.addedToMissedNote,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.redText,
                                ),
                              ),
                            ),
                          if (didGraduateFromMissed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.greenBorder),
                              ),
                              child: Text(
                                strings.missedCardGraduatedNote,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.greenText,
                                ),
                              ),
                            )
                          else if (isCorrect && missedConsecutiveCount != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.amberSoft,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.amberBorder),
                              ),
                              child: Text(
                                strings.missedCardProgressNote(
                                  missedConsecutiveCount!,
                                  FlashcardEngine.missedGraduationTarget,
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.amberText,
                                ),
                              ),
                            ),
                          if (question.isMajorInfraction)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.dangerRed,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                strings.majorInfractionBadge,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        question.explanation.of(locale),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.52,
                          fontWeight: FontWeight.w400,
                          color: colors.ink,
                        ),
                      ),
                      if (ruleRef != null && ruleRef.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 9),
                        Text(
                          strings.ruleReferenceLabel(ruleRef),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.inkMuted,
                          ),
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
    );
  }
}
