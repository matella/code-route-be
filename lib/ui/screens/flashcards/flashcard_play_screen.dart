import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/models/question.dart';
import '../../../data/models/user_progress.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/flashcard_engine.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/choice_tile.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import 'flashcard_summary_screen.dart';

/// Full-screen distraction-free arcade flashcard gameplay screen with live combo
/// multiplier, instant single-tap locked feedback, rule explanation, and mid-study FR|NL toggle.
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
  final GlobalKey _explanationKey = GlobalKey();

  late final PlayerRank _initialRank;

  int _currentIndex = 0;
  bool _answered = false;
  bool _isCompletingRound = false;
  String? _selectedChoiceId;

  int _comboStreak = 0;
  int _maxCombo = 0;
  int _correctCount = 0;
  int _sessionXp = 0;
  int _lastAwardedXp = 0;

  final List<ExamQuestionItem> _missedInRound = <ExamQuestionItem>[];
  Future<void>? _lastAnswerSave;

  @override
  void initState() {
    super.initState();
    _initialRank = FlashcardEngine.rankForXp(widget.appState.progress.xp);
  }

  @override
  void dispose() {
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

    int earnedXp = 0;
    setState(() {
      _answered = true;
      _selectedChoiceId = choice.id;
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> _handleNext() async {
    if (!_answered || _isCompletingRound || widget.deck.isEmpty) {
      return;
    }

    if (_currentIndex + 1 < widget.deck.length) {
      setState(() {
        _currentIndex += 1;
        _answered = false;
        _selectedChoiceId = null;
        _lastAwardedXp = 0;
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
      MaterialPageRoute<void>(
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
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final strings = widget.appState.strings;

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
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _buildTopHud(context, strings),
                    _buildProgressBar(),
                    Flexible(
                      fit: FlexFit.loose,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
                                text: currentItem.shuffledChoices[i].text.of(
                                  widget.appState.locale,
                                ),
                                state: _tileStateFor(
                                  currentItem.shuffledChoices[i],
                                  question.correctChoiceId,
                                ),
                                onTap: _answered
                                    ? null
                                    : () => _handleChoiceTap(
                                        currentItem.shuffledChoices[i],
                                      ),
                              ),
                            ],
                            if (_answered) ...<Widget>[
                              const SizedBox(height: 14),
                              _RuleExplanationCard(
                                key: _explanationKey,
                                question: question,
                                isCorrect:
                                    _selectedChoiceId ==
                                    question.correctChoiceId,
                                awardedXp: _lastAwardedXp,
                                locale: widget.appState.locale,
                                strings: strings,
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
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHud(BuildContext context, AppStrings strings) {
    final multiplier = FlashcardEngine.multiplierForStreak(_comboStreak);
    final isHotCombo = _comboStreak >= 3;

    final Widget comboBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isHotCombo ? AppTheme.signalAmberSoft : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isHotCombo ? AppTheme.signalAmber : AppTheme.cardBorder,
          width: isHotCombo ? 1.75 : 1.25,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.local_fire_department_rounded,
            size: 15,
            color: isHotCombo
                ? const Color(0xFFD97706)
                : const Color(0xFF94A3B8),
          ),
          const SizedBox(width: 3),
          Text(
            strings.comboMultiplierBadge(multiplier),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: isHotCombo ? const Color(0xFF92400E) : AppTheme.inkMuted,
            ),
          ),
        ],
      ),
    );

    final Widget animatedCombo = isHotCombo
        ? TweenAnimationBuilder<double>(
            key: ValueKey<int>(_comboStreak),
            tween: Tween<double>(begin: 0.84, end: 1.0),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: comboBadge,
          )
        : comboBadge;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: <Widget>[
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            padding: EdgeInsets.zero,
            tooltip: strings.closeFlashcardsTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.close_rounded,
              color: AppTheme.inkDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            strings.cardCounter(_currentIndex + 1, widget.deck.length),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.inkDark,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.safeGreenSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Text(
                        '+$_sessionXp XP',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _HudLocalePill(
                      currentLocale: widget.appState.locale,
                      onSelect: widget.appState.setLocale,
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

  Widget _buildProgressBar() {
    final completedSteps = _currentIndex + (_answered ? 1 : 0);
    final progress = widget.deck.isEmpty
        ? 0.0
        : (completedSteps / widget.deck.length).clamp(0.0, 1.0);

    return LinearProgressIndicator(
      value: progress,
      minHeight: 4,
      backgroundColor: AppTheme.cardBorder,
      color: AppTheme.belgianBlue,
    );
  }

  Widget _buildNextFooter({
    required BuildContext context,
    required AppStrings strings,
    required bool isLastCard,
  }) {
    final label = isLastCard
        ? strings.viewRoundSummaryButton
        : strings.nextQuestionButton;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.cardBorder, width: 1)),
      ),
      child: FilledButton.icon(
        onPressed: _isCompletingRound ? null : _handleNext,
        iconAlignment: IconAlignment.end,
        icon: Icon(
          isLastCard ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
          size: 19,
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  constraints: const BoxConstraints(maxWidth: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Text(
                    strings.topicTitle(question.topic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                ),
                RegionBadge(region: question.region, strings: strings),
              ],
            ),
            if (question.visual != null) ...<Widget>[
              const SizedBox(height: 14),
              Center(
                child: RoadSignView(
                  visual: question.visual!,
                  locale: locale,
                  height: 132,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              question.prompt.of(locale),
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                height: 1.38,
                color: AppTheme.inkDark,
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
    super.key,
    required this.question,
    required this.isCorrect,
    required this.awardedXp,
    required this.locale,
    required this.strings,
  });

  final Question question;
  final bool isCorrect;
  final int awardedXp;
  final AppLocale locale;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final bgColor = isCorrect ? AppTheme.safeGreenSoft : AppTheme.dangerRedSoft;
    final borderColor = isCorrect ? AppTheme.safeGreen : AppTheme.dangerRed;
    final headingColor = isCorrect
        ? const Color(0xFF15803D)
        : AppTheme.dangerRed;
    final ruleRef = question.ruleRef?.trim();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1.0 - value) * 10),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.75),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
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
                      size: 19,
                      color: headingColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isCorrect
                          ? strings.correctAnswerHeading
                          : strings.wrongAnswerHeading,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: headingColor,
                      ),
                    ),
                  ],
                ),
                if (isCorrect)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.safeGreen,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '+$awardedXp XP',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text(
                      strings.addedToMissedNote,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF991B1B),
                      ),
                    ),
                  ),
                if (question.isMajorInfraction)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.dangerRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      strings.majorInfractionBadge,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              question.explanation.of(locale),
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkDark,
              ),
            ),
            if (ruleRef != null && ruleRef.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isCorrect
                        ? const Color(0xFFBBF7D0)
                        : const Color(0xFFFECACA),
                  ),
                ),
                child: Text(
                  strings.ruleReferenceLabel(ruleRef),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HudLocalePill extends StatelessWidget {
  const _HudLocalePill({required this.currentLocale, required this.onSelect});

  final AppLocale currentLocale;
  final ValueChanged<AppLocale> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _HudLocaleSegment(
            code: 'FR',
            selected: currentLocale == AppLocale.fr,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _HudLocaleSegment(
            code: 'NL',
            selected: currentLocale == AppLocale.nl,
            onTap: () => onSelect(AppLocale.nl),
          ),
        ],
      ),
    );
  }
}

class _HudLocaleSegment extends StatelessWidget {
  const _HudLocaleSegment({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.belgianBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppTheme.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
