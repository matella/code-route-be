import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/models/exam_models.dart';
import '../../../data/models/question.dart';
import '../../../domain/exam_generator.dart';
import '../../../domain/exam_scorer.dart';
import '../../../l10n/app_strings.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/choice_tile.dart';
import '../../widgets/region_badge.dart';
import '../../widgets/road_sign_view.dart';
import '../../widgets/timer_bar.dart';
import 'exam_result_screen.dart';

/// Official Belgian Category B timed exam gameplay screen.
///
/// Enforces strict exam realism:
/// - 15s countdown per question with amber (<=5s), red (<=3s), and subtle haptic tick.
/// - Neutral 250ms selection lock-in with zero right/wrong or *faute grave* spoilers.
/// - 400ms "Temps écoulé / Tijd op" timeout notice recording `timedOut: true` (`-1` or `-5`).
/// - Paused timer while the exit confirmation dialog is open.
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
  final List<ExamAnswer> _answers = <ExamAnswer>[];

  Timer? _countdownTimer;
  Timer? _transitionTimer;

  int _currentIndex = 0;
  late int _remainingMs;
  int? _lastTickedSecond;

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
    if (widget.questions.isNotEmpty) {
      _scheduleNextTick();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _transitionTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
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
        _isLocked = false;
        _timedOutNotice = false;
        _selectedChoiceId = null;
      });
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _scheduleNextTick();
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
      MaterialPageRoute<void>(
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

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final strings = widget.appState.strings;
            return AlertDialog(
              title: Text(strings.exitExamDialogTitle),
              content: Text(strings.exitExamDialogMessage),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(strings.keepPlayingButton),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.dangerRed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(strings.confirmExitExamButton),
                ),
              ],
            );
          },
        );
      },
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
      child: ListenableBuilder(
        listenable: widget.appState,
        builder: (context, _) {
          final strings = widget.appState.strings;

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
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Column(
                    children: <Widget>[
                      _buildTopHud(
                        strings: strings,
                        remainingSeconds: remainingSeconds,
                        totalSeconds: totalSeconds,
                      ),
                      if (_timedOutNotice) _buildTimeoutBanner(strings),
                      Expanded(
                        child: SingleChildScrollView(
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
                                  text: currentItem.shuffledChoices[i].text.of(
                                    widget.appState.locale,
                                  ),
                                  state: _tileStateFor(
                                    currentItem.shuffledChoices[i],
                                  ),
                                  onTap: (_isLocked || _isPaused)
                                      ? null
                                      : () => _handleChoiceTap(
                                          currentItem.shuffledChoices[i],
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
    );
  }

  Widget _buildTopHud({
    required AppStrings strings,
    required double remainingSeconds,
    required double totalSeconds,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                padding: EdgeInsets.zero,
                tooltip: strings.confirmExitExamButton,
                onPressed: _requestExit,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppTheme.inkDark,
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
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ExamLocalePill(
                currentLocale: widget.appState.locale,
                onSelect: widget.appState.setLocale,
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

class _ExamLocalePill extends StatelessWidget {
  const _ExamLocalePill({required this.currentLocale, required this.onSelect});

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
          _ExamLocaleOption(
            code: 'FR',
            selected: currentLocale == AppLocale.fr,
            onTap: () => onSelect(AppLocale.fr),
          ),
          _ExamLocaleOption(
            code: 'NL',
            selected: currentLocale == AppLocale.nl,
            onTap: () => onSelect(AppLocale.nl),
          ),
        ],
      ),
    );
  }
}

class _ExamLocaleOption extends StatelessWidget {
  const _ExamLocaleOption({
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
