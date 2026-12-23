import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/exam_models.dart';
import '../../../data/models/question.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/exam_scorer.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import '../../widgets/choice_tile.dart';
import '../../widgets/locale_segmented_pill.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import '../../widgets/timer_bar.dart';
import 'exam_result_screen.dart';

/// Official Belgian Category B timed exam gameplay screen.
///
/// Enforces strict exam realism:
/// - Macro exam progress strip at top + dedicated 15s countdown bar (amber <=5s, red <=3s, pulse + haptic tick).
/// - Neutral 250ms selection lock-in with zero right/wrong or *faute grave* spoilers.
/// - 400ms "Temps écoulé / Tijd op" timeout notice recording `timedOut: true` (`-1` or `-5`).
/// - Paused timer while the exit confirmation dialog is open.
/// - Desktop keyboard shortcuts (`1-4` / `A-D` to lock in choice, `Esc` to request exit).
class ExamPlayScreen extends StatefulWidget {
  const ExamPlayScreen({
    super.key,
    required this.questions,
    required this.appState,
    this.questionDuration = const Duration(seconds: 15),
    this.selectionLockDuration = const Duration(milliseconds: 250),
    this.timeoutNoticeDuration = const Duration(milliseconds: 400),
  });

  final List<ExamQuestionItem> questions;
  final AppState appState;
  final Duration questionDuration;
  final Duration selectionLockDuration;
  final Duration timeoutNoticeDuration;

  @override
  State<ExamPlayScreen> createState() => _ExamPlayScreenState();
}

class _ExamPlayScreenState extends State<ExamPlayScreen> {
  static const List<String> _choiceLetters = <String>['A', 'B', 'C', 'D'];
  static const int _tickIntervalMs = 100;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _keyboardFocusNode = FocusNode();
  final List<ExamAnswer> _answers = <ExamAnswer>[];

  Timer? _countdownTimer;
  Timer? _transitionTimer;

  int _currentIndex = 0;
  late int _remainingMs;
  int? _lastTickedSecond;
  int? _lastSpokenIndex;
  AppLocale? _lastSpokenLocale;
  late AppLocale _lastObservedLocale;

  bool _isLocked = false;
  bool _timedOutNotice = false;
  bool _isPaused = false;
  bool _isExitDialogOpen = false;
  bool _isFinishing = false;
  String? _selectedChoiceId;
  VoidCallback? _pendingAdvanceAction;

  int get _totalQuestionMs => widget.questionDuration.inMilliseconds;

  @override
  void initState() {
    super.initState();
    _remainingMs = _totalQuestionMs;
    _lastObservedLocale = widget.appState.locale;
    widget.appState.addListener(_onAppStateChanged);
    if (widget.questions.isNotEmpty) {
      _scheduleNextTick();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _speakCurrentIfEnabled();
        }
      });
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    unawaited(widget.appState.tts.stop());
    _countdownTimer?.cancel();
    _transitionTimer?.cancel();
    _keyboardFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onAppStateChanged() {
    if (!mounted || widget.questions.isEmpty) {
      return;
    }
    final locale = widget.appState.locale;
    if (locale != _lastObservedLocale) {
      _lastObservedLocale = locale;
      if (widget.appState.examVoiceEnabled) {
        unawaited(widget.appState.tts.stop());
        _speakCurrentIfEnabled(force: true);
      }
    }
  }

  void _speakCurrentIfEnabled({bool force = false}) {
    if (!mounted ||
        !widget.appState.examVoiceEnabled ||
        _isLocked ||
        _isPaused ||
        _isFinishing ||
        widget.questions.isEmpty) {
      return;
    }
    final locale = widget.appState.locale;
    if (!force &&
        _lastSpokenIndex == _currentIndex &&
        _lastSpokenLocale == locale) {
      return;
    }
    _lastSpokenIndex = _currentIndex;
    _lastSpokenLocale = locale;
    final prompt = widget.questions[_currentIndex].question.prompt.of(locale);
    unawaited(widget.appState.tts.speak(prompt, locale));
  }

  Future<void> _toggleExamVoice() async {
    final willEnable = !widget.appState.examVoiceEnabled;
    await widget.appState.toggleExamVoice();
    if (!mounted) {
      return;
    }
    if (willEnable) {
      _speakCurrentIfEnabled(force: true);
    } else {
      _lastSpokenIndex = null;
      _lastSpokenLocale = null;
      unawaited(widget.appState.tts.stop());
    }
  }

  void _scheduleNextTick() {
    _countdownTimer?.cancel();
    _countdownTimer = null;

    if (!mounted ||
        _isLocked ||
        _isPaused ||
        _isFinishing ||
        widget.questions.isEmpty) {
      return;
    }

    if (_remainingMs <= 0) {
      _handleTimeout();
      return;
    }

    final stepMs = _remainingMs < _tickIntervalMs
        ? _remainingMs
        : _tickIntervalMs;

    _countdownTimer = Timer(Duration(milliseconds: stepMs), () {
      if (!mounted || _isLocked || _isPaused || _isFinishing) {
        return;
      }

      final previousCeilSec = (_remainingMs / 1000.0).ceil();
      final nextRemainingMs = (_remainingMs - stepMs).clamp(
        0,
        _totalQuestionMs,
      );
      final nextCeilSec = nextRemainingMs <= 0
          ? 0
          : (nextRemainingMs / 1000.0).ceil();

      setState(() {
        _remainingMs = nextRemainingMs;
      });

      if (nextCeilSec != previousCeilSec &&
          nextCeilSec >= 1 &&
          nextCeilSec <= 3 &&
          _lastTickedSecond != nextCeilSec) {
        _lastTickedSecond = nextCeilSec;
        unawaited(
          widget.appState.feedback.playTick(
            enabled: widget.appState.soundEnabled,
          ),
        );
      }

      if (nextRemainingMs <= 0) {
        _handleTimeout();
      } else {
        _scheduleNextTick();
      }
    });
  }

  void _handleChoiceTap(Choice choice) {
    // Synchronous lock prevents rapid double-taps from double-submitting
    // or advancing by more than 1 question (Review Focus #4).
    if (_isLocked || _isPaused || _isFinishing || widget.questions.isEmpty) {
      return;
    }

    _countdownTimer?.cancel();
    _countdownTimer = null;
    unawaited(widget.appState.tts.stop());

    final chosenId = choice.id;
    setState(() {
      _isLocked = true;
      _timedOutNotice = false;
      _selectedChoiceId = chosenId;
    });

    _transitionTimer?.cancel();
    _transitionTimer = Timer(widget.selectionLockDuration, () {
      if (!mounted || _isFinishing) {
        return;
      }
      void commit() =>
          _recordAndAdvance(selectedChoiceId: chosenId, timedOut: false);
      if (_isExitDialogOpen) {
        _pendingAdvanceAction = commit;
        return;
      }
      commit();
    });
  }

  void _handleTimeout() {
    // Synchronous guard guarantees a timed-out question (including a -5 major
    // infraction) is recorded exactly once and cannot be rescued by a late tap.
    if (_isLocked || _isFinishing || widget.questions.isEmpty) {
      return;
    }

    _countdownTimer?.cancel();
    _countdownTimer = null;
    unawaited(widget.appState.tts.stop());

    setState(() {
      _isLocked = true;
      _timedOutNotice = true;
      _selectedChoiceId = null;
      _remainingMs = 0;
    });

    _transitionTimer?.cancel();
    _transitionTimer = Timer(widget.timeoutNoticeDuration, () {
      if (!mounted || _isFinishing) {
        return;
      }
      void commit() =>
          _recordAndAdvance(selectedChoiceId: null, timedOut: true);
      if (_isExitDialogOpen) {
        _pendingAdvanceAction = commit;
        return;
      }
      commit();
    });
  }

  void _recordAndAdvance({
    required String? selectedChoiceId,
    required bool timedOut,
  }) {
    if (!mounted || _isFinishing || _currentIndex >= widget.questions.length) {
      return;
    }

    final currentItem = widget.questions[_currentIndex];
    _answers.add(
      ExamAnswer(
        question: currentItem.question,
        presentedChoices: currentItem.shuffledChoices,
        selectedChoiceId: selectedChoiceId,
        timedOut: timedOut,
      ),
    );

    if (_currentIndex + 1 < widget.questions.length) {
      setState(() {
        _currentIndex += 1;
        _remainingMs = _totalQuestionMs;
        _lastTickedSecond = null;
        _lastSpokenIndex = null;
        _lastSpokenLocale = null;
        _isLocked = false;
        _timedOutNotice = false;
        _selectedChoiceId = null;
      });
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _scheduleNextTick();
      _speakCurrentIfEnabled();
      return;
    }

    unawaited(_finishExam());
  }

  Future<void> _finishExam() async {
    if (_isFinishing) {
      return;
    }
    _isFinishing = true;
    _countdownTimer?.cancel();
    _transitionTimer?.cancel();

    final result = ExamScorer.score(_answers);
    await widget.appState.recordExamCompletion(result);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      PlatformAdaptive.adaptivePageRoute<void>(
        context: context,
        builder: (_) =>
            ExamResultScreen(result: result, appState: widget.appState),
      ),
    );
  }

  Future<void> _requestExit() async {
    if (_isExitDialogOpen || _isFinishing || !mounted) {
      return;
    }

    setState(() {
      _isExitDialogOpen = true;
      _isPaused = true;
    });
    _countdownTimer?.cancel();
    _countdownTimer = null;
    unawaited(widget.appState.tts.stop());

    final strings = widget.appState.strings;
    final shouldExit = await PlatformAdaptive.showConfirmDialog(
      context: context,
      title: strings.exitExamDialogTitle,
      message: strings.exitExamDialogMessage,
      cancelLabel: strings.keepPlayingButton,
      confirmLabel: strings.confirmExitExamButton,
      isDestructive: true,
      barrierDismissible: true,
    );

    _isExitDialogOpen = false;
    if (!mounted) {
      return;
    }

    if (shouldExit == true) {
      _isFinishing = true;
      _pendingAdvanceAction = null;
      _countdownTimer?.cancel();
      _transitionTimer?.cancel();
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isPaused = false;
    });

    final deferred = _pendingAdvanceAction;
    if (deferred != null) {
      _pendingAdvanceAction = null;
      deferred();
    } else if (!_isLocked) {
      _scheduleNextTick();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _isExitDialogOpen || widget.questions.isEmpty) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      unawaited(_requestExit());
      return KeyEventResult.handled;
    }
    if (_isLocked || _isPaused || _isFinishing) {
      return KeyEventResult.ignored;
    }
    final choices = widget.questions[_currentIndex].shuffledChoices;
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

  ChoiceTileState _tileStateFor(Choice choice) {
    if (!_isLocked) {
      return ChoiceTileState.idle;
    }
    if (!_timedOutNotice && choice.id == _selectedChoiceId) {
      return ChoiceTileState.selected;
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

            if (widget.questions.isEmpty) {
              return Scaffold(
                appBar: AppBar(title: Text(strings.appName)),
                body: Center(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(strings.backButton),
                  ),
                ),
              );
            }

            final currentItem = widget.questions[_currentIndex];
            final question = currentItem.question;
            final remainingSeconds = _remainingMs / 1000.0;
            final totalSeconds = _totalQuestionMs <= 0
                ? 15.0
                : _totalQuestionMs / 1000.0;

            return Scaffold(
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentWidth),
                    child: Column(
                      children: <Widget>[
                        _buildTopHud(
                          colors: colors,
                          strings: strings,
                          remainingSeconds: remainingSeconds,
                          totalSeconds: totalSeconds,
                          isWide: isWide,
                        ),
                        if (_timedOutNotice) _buildTimeoutBanner(strings),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: PlatformAdaptive.scrollPhysics(context),
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _ExamQuestionCard(
                                  key: ValueKey<String>(question.id),
                                  question: question,
                                  locale: widget.appState.locale,
                                  strings: strings,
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
                                    ),
                                    strings: strings,
                                    onTap: (_isLocked || _isPaused)
                                        ? null
                                        : () => _handleChoiceTap(
                                            currentItem.shuffledChoices[i],
                                          ),
                                  ),
                                ],
                                if (showKeyboardHint) ...<Widget>[
                                  const SizedBox(height: 14),
                                  Text(
                                    strings.examKeyboardHint,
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

  Widget _buildTopHud({
    required AppColors colors,
    required AppStrings strings,
    required double remainingSeconds,
    required double totalSeconds,
    required bool isWide,
  }) {
    final macroFraction = widget.questions.isEmpty
        ? 0.0
        : ((_currentIndex + 1) / widget.questions.length).clamp(0.0, 1.0);

    return Container(
      margin: isWide ? const EdgeInsets.fromLTRB(16, 14, 16, 0) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: isWide ? BorderRadius.circular(16) : BorderRadius.zero,
        border: isWide
            ? Border.all(color: colors.border, width: 1)
            : Border(
                bottom: BorderSide(color: colors.border, width: 1),
              ),
      ),
      clipBehavior: isWide ? Clip.antiAlias : Clip.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LinearProgressIndicator(
            value: macroFraction,
            minHeight: 3.5,
            color: colors.primaryAccent,
            backgroundColor: colors.progressTrack,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: strings.confirmExitExamButton,
                      onPressed: _requestExit,
                      icon: Icon(
                        PlatformAdaptive.closeIcon(context),
                        color: colors.ink,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        strings.examQuestionCounter(
                          _currentIndex + 1,
                          widget.questions.length,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: colors.ink,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: widget.appState.examVoiceEnabled
                          ? strings.voiceOnTooltip
                          : strings.voiceOffTooltip,
                      onPressed: _toggleExamVoice,
                      icon: Icon(
                        widget.appState.examVoiceEnabled
                            ? Icons.record_voice_over_rounded
                            : Icons.voice_over_off_rounded,
                        size: 20,
                        color: widget.appState.examVoiceEnabled
                            ? colors.primaryAccent
                            : colors.inkMuted,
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
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: TimerBar(
                    remainingSeconds: remainingSeconds,
                    totalSeconds: totalSeconds,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeoutBanner(AppStrings strings) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: const BoxDecoration(color: AppTheme.dangerRed),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.timer_off_rounded, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              strings.timeExpiredNotice,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Question card for [ExamPlayScreen] displaying ONLY the region badge,
/// road sign / traffic diagram visual (when present), and localized prompt.
/// Never displays `isMajorInfraction` or topic spoilers during the exam.
class _ExamQuestionCard extends StatelessWidget {
  const _ExamQuestionCard({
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            RegionBadge(region: question.region, strings: strings),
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.44,
                letterSpacing: -0.15,
                color: colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
