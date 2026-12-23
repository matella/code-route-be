import 'package:flutter/material.dart';

import '../data/models/exam_models.dart';
import '../data/models/question.dart';
import '../data/models/user_progress.dart';
import '../data/progress_repository.dart';
import '../data/question_repository.dart';
import '../domain/flashcard_engine.dart';
import '../l10n/app_strings.dart';
import 'feedback_service.dart';

/// Central application state managing bilingual FR/NL switching, sound toggle,
/// question bank loading, and offline progress persistence.
class AppState extends ChangeNotifier {
  AppState({
    required this._questionRepository,
    required this._progressRepository,
    this._feedbackService = const FeedbackService(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int maxExamHistoryEntries = 50;

  final QuestionRepository _questionRepository;
  final ProgressRepository _progressRepository;
  final FeedbackService _feedbackService;
  final DateTime Function() _clock;

  AppLocale _locale = AppLocale.fr;
  bool _soundEnabled = true;
  ThemeMode _themeMode = ThemeMode.system;
  UserProgress _progress = UserProgress.initial();
  List<Question> _questions = const <Question>[];
  bool _isLoaded = false;

  AppLocale get locale => _locale;

  AppStrings get strings => AppStrings.of(_locale);

  bool get soundEnabled => _soundEnabled;

  ThemeMode get themeMode => _themeMode;

  UserProgress get progress => _progress;

  List<Question> get questions => _questions;

  bool get isLoaded => _isLoaded;

  FeedbackService get feedback => _feedbackService;

  Future<void> init() async {
    final loadedLocale = await _progressRepository.loadLocale();
    final loadedSound = await _progressRepository.loadSoundEnabled();
    final loadedThemeMode = await _progressRepository.loadThemeMode();
    final loadedProgress = await _progressRepository.loadProgress();
    final loadedQuestions = await _questionRepository.loadAll();

    _locale = loadedLocale;
    _soundEnabled = loadedSound;
    _themeMode = loadedThemeMode;
    _progress = loadedProgress;
    _questions = List<Question>.unmodifiable(loadedQuestions);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setLocale(AppLocale newLocale) async {
    if (_locale == newLocale) {
      return;
    }
    _locale = newLocale;
    await _progressRepository.saveLocale(newLocale);
    notifyListeners();
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    await _progressRepository.saveSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    await _progressRepository.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> toggleDarkTheme(Brightness currentBrightness) async {
    final nextMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(nextMode);
  }

  Future<void> recordFlashcardAnswer({
    required String questionId,
    required bool isCorrect,
    required int xpEarned,
  }) async {
    _progress = FlashcardEngine.recordFlashcardAnswer(
      _progress,
      questionId: questionId,
      isCorrect: isCorrect,
      xpEarned: xpEarned,
      now: _clock(),
    );
    await _progressRepository.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> awardRoundBonus(int bonusXp) async {
    if (bonusXp <= 0) {
      return;
    }
    _progress = _progress.copyWith(xp: _progress.xp + bonusXp);
    await _progressRepository.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> recordExamCompletion(ExamResult result) async {
    final streakUpdated = FlashcardEngine.updateDailyStreak(
      _progress,
      _clock(),
    );
    final earnedXp =
        FlashcardEngine.examCompletionBonus +
        (result.passed ? FlashcardEngine.examPassBonus : 0);

    final mastered = Set<String>.of(streakUpdated.masteredQuestionIds);
    final missed = Map<String, int>.of(streakUpdated.missedQueue);

    for (final answer in result.answers) {
      if (!answer.isCorrect) {
        final id = answer.question.id;
        missed[id] = 0;
        mastered.remove(id);
      }
    }

    final summary = ExamSummary(
      completedAt: result.completedAt,
      score: result.score,
      passed: result.passed,
      majorInfractionCount: result.majorInfractionCount,
      standardMistakeCount: result.standardMistakeCount,
    );
    final updatedHistory = <ExamSummary>[
      summary,
      ...streakUpdated.examHistory,
    ].take(maxExamHistoryEntries).toList(growable: false);

    _progress = streakUpdated.copyWith(
      xp: streakUpdated.xp + earnedXp,
      masteredQuestionIds: mastered,
      missedQueue: missed,
      examHistory: updatedHistory,
    );
    await _progressRepository.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await _progressRepository.clearProgress();
    _progress = UserProgress.initial();
    notifyListeners();
  }
}
