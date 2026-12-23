# CodeRoute BE — Belgian Driving Code Revision App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build **CodeRoute BE**, an offline-first bilingual (`FR` default / `NL`) Flutter mini-game for Android (Google Play Store `.aab`), iOS, and Web (GitHub Pages) featuring 4-choice arcade flashcards and an official-rules 50-question Belgian Category B driving theory exam covering Brussels, Wallonia, and Flanders.

**Architecture:** Single-codebase Flutter 3.47 app using a clean 3-layer split (`data` JSON/SharedPreferences repositories, pure-Dart `domain` game engines, Material 3 `ui` screens & custom SVG road-sign renderer). All 160+ bilingual questions and ~60 vector SVG road signs/diagrams are bundled offline as static assets, keeping data portable and web/mobile builds self-contained.

**Tech Stack:** Flutter 3.47.7 (Dart 3.13.5), `flutter_svg`, `shared_preferences`, `url_launcher`, `flutter_test`, GitHub Actions (`actions/deploy-pages`, `r0adkll/upload-google-play`).

**Spec:** [2026-12-23-belgian-driving-code-app-design.md](file:///C:/Users/matth/.gemini/antigravity/scratch/code-route-be/docs/superpowers/specs/2026-12-23-belgian-driving-code-app-design.md)

## Global Constraints

- Project root: `C:\Users\matth\.gemini\antigravity\scratch\code-route-be` (Flutter 3.47.7 / Dart 3.13.5).
- 100% offline-first: zero remote image URLs, zero backend/auth, all JSON & SVG assets declared in `pubspec.yaml`.
- Languages: French (`fr`) default, live switchable to Dutch (`nl`) everywhere without app restart or losing session progress.
- All three Belgian regions (`brussels`, `wallonia`, `flanders`) plus federal (`all`) are always covered regardless of active language; regional questions state the region in prompt text AND display a visual `RegionBadge`.
- Legal baseline: Active Belgian *Code de la route* (Arrêté royal du 1er décembre 1975 **as amended through 2023–2026**) + active Brussels, Wallonia, and Flanders regional decrees (including 3rd-degree handheld screen/phone ban, e-scooter rules, *couloir de secours*, cycle zones `F111`/`F113`, harmonized 12h alcohol driving ban as of July 2026, EV/hydrogen 4.25t Cat B derogation, and active LEZ rules; excluding unactivated *Code de la voie publique* changes postponed to 2027/2028).
- Unified 4-choice format (`a`, `b`, `c`, `d`), shuffled on every question presentation.
- Official Category B exam rules: 50 unique questions, 15s timer per question, start at 50/50, standard mistake/timeout = `-1`, major infraction (*faute grave* / *zware overtreding*) mistake/timeout = `-5`, floor at `0`, pass at `>= 41`, no mid-exam answer reveals or advance *faute grave* tags.
- GitHub Pages compatibility: hash/in-app navigation only (no server rewrite dependency) and builds cleanly with `flutter build web --release --base-href "/code-route-be/"`.
- Responsive portrait-first UI: legible on `360×640` mobile with ≥56dp answer tap targets, centered (`maxWidth: 560`) on desktop web screens.

## Review Focus

1. **Extreme exam penalty floor & exact boundary:** 2 major infractions (`40/50`) must FAIL, 1 major + 4 standard (`41/50`) must PASS, and 12 major infractions (`-60`) must clamp cleanly to `0/50` (tested in Task 2).
2. **Timeout on a major infraction:** Letting the 15s timer expire on a `isMajorInfraction == true` question must apply `-5` (not `-1`) and auto-advance without double-submitting (tested in Task 2 & Task 8).
3. **Corrupt or outdated local storage:** Malformed JSON in `shared_preferences` (`user_progress_v1`) must recover safely to `UserProgress.initial()` instead of crashing app startup (tested in Task 5).
4. **Rapid double-tap during answer lock-in:** Tapping two answer buttons rapidly during flashcard feedback or exam 250ms lock-in must record only the first choice and never skip two questions or double-award XP (tested in Task 7 & Task 8).
5. **Broken/unmatched question bank visuals or translations:** Every question across all 8 JSON files must have valid non-empty FR & NL copy, 4 distinct choices, valid `correctChoiceId`, and an existing SVG file on disk for every `visual.ref` (tested in Task 4).

---

## File Structure Map

```text
code-route-be/
├── pubspec.yaml
├── README.md
├── .github/workflows/
│   ├── ci.yml
│   ├── deploy-pages.yml
│   ├── release-android.yml
│   └── code-update-watch.yml
├── assets/
│   ├── data/questions/
│   │   ├── speed_regions.json
│   │   ├── road_signs.json
│   │   ├── signals_agents.json
│   │   ├── priority.json
│   │   ├── parking.json
│   │   ├── maneuvers_motorway.json
│   │   ├── safety_infractions.json
│   │   └── vehicle_docs.json
│   ├── signs/*.svg              (~48 Belgian road signs A/B/C/D/E/F/M/G)
│   └── diagrams/*.svg           (12 traffic/intersection/agent diagrams)
├── lib/
│   ├── main.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── question.dart
│   │   │   ├── exam_models.dart
│   │   │   └── user_progress.dart
│   │   ├── question_repository.dart
│   │   └── progress_repository.dart
│   ├── domain/
│   │   ├── exam_scorer.dart
│   │   ├── exam_generator.dart
│   │   └── flashcard_engine.dart
│   ├── l10n/
│   │   └── app_strings.dart
│   ├── state/
│   │   ├── app_state.dart
│   │   └── feedback_service.dart
│   └── ui/
│       ├── theme/app_theme.dart
│       ├── widgets/
│       │   ├── road_sign_view.dart
│       │   ├── region_badge.dart
│       │   ├── choice_tile.dart
│       │   ├── timer_bar.dart
│       │   └── rank_progress_card.dart
│       └── screens/
│           ├── app_shell.dart
│           ├── home_screen.dart
│           ├── progress_screen.dart
│           ├── flashcards/
│           │   ├── flashcard_hub_screen.dart
│           │   ├── flashcard_play_screen.dart
│           │   └── flashcard_summary_screen.dart
│           └── exam/
│               ├── exam_intro_screen.dart
│               ├── exam_play_screen.dart
│               └── exam_result_screen.dart
└── test/
    ├── data/models_test.dart
    ├── data/question_bank_validator_test.dart
    ├── data/progress_repository_test.dart
    ├── domain/exam_scorer_test.dart
    ├── domain/exam_generator_test.dart
    ├── domain/flashcard_engine_test.dart
    └── ui/
        ├── road_sign_view_test.dart
        ├── app_shell_home_test.dart
        ├── flashcard_flow_test.dart
        └── exam_flow_test.dart
```

---

### Task 1: Project Scaffold, Core Data Models & Live FR/NL Strings

**Files:**
- Create: `pubspec.yaml`, `lib/data/models/question.dart`, `lib/data/models/exam_models.dart`, `lib/data/models/user_progress.dart`, `lib/l10n/app_strings.dart`
- Modify: `android/app/build.gradle.kts`, `web/manifest.json`, `.gitignore`
- Test: `test/data/models_test.dart`

**Interfaces:**
- Consumes: Flutter SDK, `flutter_svg`, `shared_preferences`, `url_launcher`.
- Produces:
  - `enum AppLocale { fr, nl }`
  - `enum TopicId { speedRegions, roadSigns, signalsAgents, priority, parking, maneuversMotorway, safetyInfractions, vehicleDocs }` (with JSON snake_case `jsonKey` & `TopicId.fromJson(String)`)
  - `enum RegionCode { all, brussels, wallonia, flanders }`
  - `enum VisualType { sign, signGroup, diagram }`
  - `class LocalizedText { final String fr; final String nl; String of(AppLocale locale); }`
  - `class VisualRef { final VisualType type; final List<String> refs; final LocalizedText? caption; }` (accepts JSON `"ref": "F3a"` or `"refs": ["C1", "M2"]`)
  - `class Choice { final String id; final LocalizedText text; }`
  - `class Question { final String id; final String rulesetVersion; final TopicId topic; final RegionCode region; final bool isMajorInfraction; final VisualRef? visual; final LocalizedText prompt; final List<Choice> choices; final String correctChoiceId; final LocalizedText explanation; final String? ruleRef; }` (defaults `rulesetVersion` to `'be-1975-2026'` when omitted in JSON)
  - `class ExamAnswer { final Question question; final List<Choice> presentedChoices; final String? selectedChoiceId; final bool timedOut; }`
  - `class ExamResult`, `class ExamSummary`, `class UserProgress`, `class PlayerRank`
  - `class AppStrings` (`AppStrings.of(AppLocale locale)`) exposing every UI string, topic title, region label, and 6 bilingual rank titles.

- [ ] **Step 1: Scaffold Flutter project and configure dependencies & Android/Web metadata**

Run from `C:\Users\matth\.gemini\antigravity\scratch`:
```pwsh
flutter create --org be.coderoute --project-name code_route_be --platforms android,ios,web code-route-be
```
Init git inside `code-route-be` if not already initialized, remove default counter `test/widget_test.dart`, add `flutter_svg`, `shared_preferences`, and `url_launcher` in `pubspec.yaml`, declare asset folders (`assets/data/questions/`, `assets/signs/`, `assets/diagrams/`), set `applicationId = "be.coderoute.quiz"` in `android/app/build.gradle.kts`, update `web/manifest.json` (`name: "CodeRoute BE"`, `theme_color: "#0055A4"`), and ignore `android/key.properties` and `*.jks` in `.gitignore`.

- [ ] **Step 2: Write failing tests for models and bilingual strings in `test/data/models_test.dart`**

```dart
void main() {
  test('Question.fromJson parses single sign and sign_group visuals', () {
    // Assert id, topic, region, isMajorInfraction, visual.refs, 4 choices, ruleRef
  });
  test('LocalizedText.of returns French for fr and Dutch for nl', () {
    // Assert exact fr / nl selection
  });
  test('UserProgress JSON round-trip preserves xp, streak, missedQueue, examHistory', () {
    // Assert fromJson(toJson()) equals original fields
  });
  test('AppStrings provides non-empty FR and NL labels for all 8 topics, 4 regions, and 6 ranks', () {
    // Loop over TopicId.values, RegionCode.values, and 0..5 ranks in both locales
  });
}
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `flutter test test/data/models_test.dart`
Expected: FAIL (model & string files do not exist yet).

- [ ] **Step 4: Implement models and `AppStrings`**

Implement:
- `lib/data/models/question.dart`: `AppLocale`, `TopicId`, `RegionCode`, `VisualType`, `LocalizedText`, `VisualRef`, `Choice`, `Question` with `fromJson` / `toJson`.
- `lib/data/models/exam_models.dart`: `ExamAnswer`, `CategoryStat`, `ExamResult`, `ExamSummary` (`fromJson`/`toJson`).
- `lib/data/models/user_progress.dart`: `PlayerRank`, `UserProgress` (`initial()`, `copyWith()`, `fromJson`/`toJson`).
- `lib/l10n/app_strings.dart`: `AppStrings` with complete FR & NL copy matching all spec screens, rules, 8 topics, 4 regions, and 6 rank names.

- [ ] **Step 5: Run tests and analyzer**

Run: `flutter test test/data/models_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 6: Commit**

```pwsh
git add -A && git commit -m "feat: scaffold Flutter app, core models, and FR/NL strings"
```

---

### Task 2: Domain Game Engines (`ExamScorer`, `ExamGenerator`, `FlashcardEngine`)

**Files:**
- Create: `lib/domain/exam_scorer.dart`, `lib/domain/exam_generator.dart`, `lib/domain/flashcard_engine.dart`
- Test: `test/domain/exam_scorer_test.dart`, `test/domain/exam_generator_test.dart`, `test/domain/flashcard_engine_test.dart`

**Interfaces:**
- Consumes: Models from Task 1 (`Question`, `ExamAnswer`, `ExamResult`, `UserProgress`, `PlayerRank`, `TopicId`, `RegionCode`).
- Produces:
  - `ExamScorer.score(List<ExamAnswer> answers) -> ExamResult` (constants: `maxScore = 50`, `passThreshold = 41`, `standardPenalty = 1`, `majorPenalty = 5`).
  - `ExamGenerator({Random? random}).generate(List<Question> pool) -> List<ExamQuestionItem>` (where `ExamQuestionItem` bundles `Question` + shuffled `List<Choice>`).
  - `FlashcardEngine`:
    - `static const List<PlayerRank> ranks` (thresholds: `0, 250, 750, 1500, 3000, 5000`)
    - `static double multiplierForStreak(int streak)` (`1.0` for 1–2, `1.5` for 3–4, `2.0` for 5–9, `3.0` for 10+)
    - `static int xpForCorrectAnswer(int newStreak)` (`(10 * multiplierForStreak(newStreak)).round()`)
    - `static int roundCompletionBonus({required int correct, required int total})` (`50` if `total > 0 && correct == total`, else `25`)
    - `static PlayerRank rankForXp(int xp)` and `static PlayerRank? nextRankForXp(int xp)`
    - `static UserProgress recordFlashcardAnswer(UserProgress current, {required String questionId, required bool isCorrect, required int xpEarned, required DateTime now})` (wrong sets `missedQueue[id] = 0`; correct increments `missedQueue[id]` if present and removes + adds to `masteredQuestionIds` once it reaches `2`, or adds directly to `masteredQuestionIds` if not in missedQueue; updates daily streak).
    - `static List<ExamQuestionItem> buildFlashcardDeck({required List<Question> pool, TopicId? topic, Set<String>? onlyQuestionIds, int? limit, Random? random})` (weights unseen & missed cards first, shuffles 4 choices per card).

- [ ] **Step 1: Write failing unit tests for `ExamScorer`, `ExamGenerator`, and `FlashcardEngine`**

In `test/domain/exam_scorer_test.dart`:
- `test('50 correct answers scores 50 and passes')`
- `test('1 major infraction + 4 standard errors scores 41 and passes')`
- `test('2 major infractions scores 40 and fails even with 48 correct')` *(Review Focus #1)*
- `test('timeout on major infraction deducts 5 points, not 1')` *(Review Focus #2)*
- `test('12 major infractions clamps score at 0')` *(Review Focus #1)*
- `test('computes per-topic and per-region accuracy counts accurately')`

In `test/domain/exam_generator_test.dart`:
- `test('generates 50 unique questions covering all 8 topics, >=6 regional (>=2 each), and 8..10 major infractions')`
- `test('shuffles 4 choices while preserving correctChoiceId membership')`

In `test/domain/flashcard_engine_test.dart`:
- `test('multiplierForStreak and xpForCorrectAnswer match 1x, 1.5x, 2x, 3x tiers')`
- `test('rankForXp resolves all 6 rank thresholds accurately')`
- `test('missed question requires 2 consecutive correct answers to graduate and reset on wrong')`
- `test('daily streak increments on next calendar day, stays same on same day, resets after 2+ day gap')`
- `test('buildFlashcardDeck caps gracefully when pool is smaller than requested limit')`

- [ ] **Step 2: Run domain tests to verify they fail**

Run: `flutter test test/domain/`
Expected: FAIL (engine classes not implemented).

- [ ] **Step 3: Implement `ExamScorer`, `ExamGenerator`, and `FlashcardEngine`**

Implement the 3 pure-Dart domain classes matching the exact interfaces and rules above.
For `ExamGenerator.generate`: select regional minimums first (≥2 each of `brussels`, `wallonia`, `flanders`), ensure all 8 topics are represented, target 8–10 `isMajorInfraction` questions total, fill remainder proportionally across topics without duplicates, then shuffle final order and shuffle each question's 4 choices.

- [ ] **Step 4: Run domain tests and analyzer**

Run: `flutter test test/domain/ && flutter analyze`
Expected: All domain tests PASS, 0 analyzer issues.

- [ ] **Step 5: Commit**

```pwsh
git add lib/domain test/domain && git commit -m "feat: add exam scorer, exam generator, and flashcard game engine"
```

---

### Task 3: Built-In SVG Belgian Road Signs, Traffic Diagrams & `RoadSignView`

**Files:**
- Create: `assets/signs/*.svg` (~48 Belgian road signs), `assets/diagrams/*.svg` (12 top-down traffic/intersection/agent diagrams), `lib/ui/widgets/road_sign_view.dart`
- Test: `test/ui/road_sign_view_test.dart`

**Interfaces:**
- Consumes: `VisualRef`, `VisualType`, `AppLocale` from Task 1, `flutter_svg`.
- Produces:
  - Bundled SVG assets under `assets/signs/` covering:
    - **A (Danger):** `A1a`, `A7a`, `A14`, `A21`, `A23`, `A25`, `A31`, `A45`, `A47`, `A51`
    - **B (Priority):** `B1`, `B5`, `B9`, `B11`, `B15`, `B17`, `B19`, `B21`
    - **C (Prohibition):** `C1`, `C3`, `C5`, `C11`, `C31a`, `C31b`, `C33`, `C35`, `C43_30`, `C43_50`, `C43_70`, `C43_90`, `C45`, `C46`
    - **D (Obligation):** `D1`, `D5`, `D7`, `D9`
    - **E (Parking/Stopping):** `E1`, `E3`, `E5`, `E7`, `E9a`, `E9a_disc`
    - **F (Indication):** `F1a`, `F3a`, `F4a`, `F4b`, `F5`, `F9`, `F12a`, `F17`, `F19`, `F49`, `F111`, `F117`
    - **M/G (Sub-panels):** `M2`, `M3`, `Xa_150m`, `G_rain`
  - Bundled SVG diagrams under `assets/diagrams/`:
    - `agent_stop_front`, `agent_stop_all`, `agent_proceed`, `prio_right_equal`, `prio_tram_turns`, `prio_roundabout`, `prio_private_exit`, `zipper_merge`, `emergency_corridor`, `overtake_solid_line`, `parking_yellow_line`, `traffic_light_green_arrow`
  - `class RoadSignView extends StatelessWidget { const RoadSignView({super.key, required this.visual, required this.locale, this.height = 140}); }` — resolves `assets/signs/<ref>.svg` or `assets/diagrams/<ref>.svg`, stacks `signGroup` vertically (main sign + sub-panel), renders optional localized caption, and shows a clean fallback badge if an asset path fails.

- [ ] **Step 1: Author the authentic Belgian road-sign SVGs and traffic/agent diagram SVGs**

Create clean, valid, lightweight SVGs (using standard `viewBox`, simple `<path>`, `<rect>`, `<circle>`, `<polygon>`, `<line>`, and `<text>` with safe sans-serif font stack — avoiding unsupported SVG filters/CSS classes so `flutter_svg` renders identically on Android, iOS, and Web). Follow Belgian colors: red `#D92B2B`, blue `#0055A4`, yellow `#FACC15`, green `#16A34A`, white `#FFFFFF`, black `#111827`.

- [ ] **Step 2: Write failing widget & asset test in `test/ui/road_sign_view_test.dart`**

```dart
void main() {
  testWidgets('RoadSignView renders single sign, signGroup stack, and diagram without error', (tester) async {
    // Pump RoadSignView for VisualType.sign('B5'), VisualType.signGroup(['C1', 'M2']), VisualType.diagram('prio_right_equal')
    // Assert SvgPicture widgets found (1, 2, 1) and no tester.takeException()
  });
  test('All SVG files under assets/signs and assets/diagrams are well-formed XML with <svg> root', () {
    // Read Directory('assets/signs') & Directory('assets/diagrams'), assert >= 48 signs and >= 12 diagrams, valid <svg> tags
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `flutter test test/ui/road_sign_view_test.dart`
Expected: FAIL (`RoadSignView` not implemented).

- [ ] **Step 4: Implement `lib/ui/widgets/road_sign_view.dart`**

Implement `RoadSignView` with crisp card framing, `SvgPicture.asset` rendering for single signs/diagrams and vertical composition for `signGroup`, plus graceful error placeholder.

- [ ] **Step 5: Run test and analyzer**

Run: `flutter test test/ui/road_sign_view_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 6: Commit**

```pwsh
git add assets/signs assets/diagrams lib/ui/widgets/road_sign_view.dart test/ui/road_sign_view_test.dart && git commit -m "feat: add Belgian SVG road signs, traffic diagrams, and RoadSignView"
```

---

### Task 4: Verified Bilingual Question Bank (164+ Questions) & `QuestionRepository`

**Files:**
- Create:
  - `assets/data/questions/speed_regions.json` (~22 questions)
  - `assets/data/questions/road_signs.json` (~28 questions)
  - `assets/data/questions/signals_agents.json` (~18 questions)
  - `assets/data/questions/priority.json` (~22 questions)
  - `assets/data/questions/parking.json` (~20 questions)
  - `assets/data/questions/maneuvers_motorway.json` (~20 questions)
  - `assets/data/questions/safety_infractions.json` (~20 questions)
  - `assets/data/questions/vehicle_docs.json` (~14 questions)
  - `lib/data/question_repository.dart`
- Test: `test/data/question_bank_validator_test.dart`

**Interfaces:**
- Consumes: `Question`, `TopicId`, `RegionCode`, `VisualType` from Task 1; `ExamGenerator` from Task 2; SVG assets from Task 3.
- Produces:
  - `class QuestionRepository { QuestionRepository({AssetBundle? bundle}); Future<List<Question>> loadAll(); }` (loads & caches all 8 JSON files).

- [ ] **Step 1: Write failing `QuestionRepository` & Question Bank Validator test in `test/data/question_bank_validator_test.dart`** *(Review Focus #5)*

Assertions to include:
- Total questions `>= 160` and all IDs unique.
- Every `TopicId` has at least `12` questions.
- Regional minimums: `brussels >= 8`, `wallonia >= 8`, `flanders >= 8` (and every regional question mentions its region or has clear regional context).
- Major infractions (`isMajorInfraction == true`) are between `22%` and `35%` of total bank.
- Every question has non-empty `prompt.fr`, `prompt.nl`, `explanation.fr`, `explanation.nl`, `ruleRef`, exactly 4 choices with distinct IDs `{'a','b','c','d'}`, non-empty FR & NL text on every choice, and `correctChoiceId` in `{'a','b','c','d'}`.
- Every `visual.refs` entry resolves to an actual existing file on disk (`assets/signs/<ref>.svg` or `assets/diagrams/<ref>.svg`).
- `ExamGenerator(random: Random(seed)).generate(allQuestions)` succeeds across 30 different seeds (`0..29`) returning 50 unique questions satisfying all quotas.

- [ ] **Step 2: Run validator test to verify it fails**

Run: `flutter test test/data/question_bank_validator_test.dart`
Expected: FAIL (`QuestionRepository` and JSON files missing).

- [ ] **Step 3: Author all 8 verified bilingual JSON question banks & `QuestionRepository`**

Author 164+ original, legally accurate FR + NL questions grounded in the active Belgian *Code de la route* (AR 1 déc. 1975) + active Brussels (30 km/h city default, LEZ), Wallonia (90 km/h outside built-up area), and Flanders (70 km/h outside built-up area, LEZ Antwerp/Ghent) decrees, citing `ruleRef` on every question and attaching authentic SVG visuals from Task 3 wherever signs or scenarios apply.
Implement `lib/data/question_repository.dart` loading all 8 files in parallel and caching the immutable list.

- [ ] **Step 4: Run validator test and analyzer**

Run: `flutter test test/data/question_bank_validator_test.dart && flutter analyze`
Expected: PASS (100% schema, translation, asset-path, and 30-seed ExamGenerator validation green).

- [ ] **Step 5: Commit**

```pwsh
git add assets/data/questions lib/data/question_repository.dart test/data/question_bank_validator_test.dart && git commit -m "feat: add 164+ bilingual Belgian Category B questions and validator"
```

---

### Task 5: Local Persistence (`ProgressRepository`), `FeedbackService` & `AppState`

**Files:**
- Create: `lib/data/progress_repository.dart`, `lib/state/feedback_service.dart`, `lib/state/app_state.dart`
- Test: `test/data/progress_repository_test.dart`

**Interfaces:**
- Consumes: `UserProgress`, `AppLocale`, `ExamResult`, `ExamSummary` from Task 1; `FlashcardEngine` from Task 2; `QuestionRepository` from Task 4; `shared_preferences`.
- Produces:
  - `class ProgressRepository` (`loadLocale()`, `saveLocale(AppLocale)`, `loadSoundEnabled()`, `saveSoundEnabled(bool)`, `loadProgress()`, `saveProgress(UserProgress)`, `clearProgress()`).
  - `class FeedbackService` (`playCorrect({required bool enabled})`, `playWrong({required bool enabled})`, `playTick({required bool enabled})`) — uses `HapticFeedback` safely (guarded for web) and never throws on autoplay/platform limitations.
  - `class AppState extends ChangeNotifier`:
    - `AppLocale get locale`, `AppStrings get strings`, `bool get soundEnabled`, `UserProgress get progress`, `List<Question> get questions`, `bool get isLoaded`
    - `Future<void> init()`
    - `Future<void> setLocale(AppLocale locale)`
    - `Future<void> toggleSound()`
    - `Future<void> recordFlashcardAnswer({required String questionId, required bool isCorrect, required int xpEarned})`
    - `Future<void> awardRoundBonus(int bonusXp)`
    - `Future<void> recordExamCompletion(ExamResult result)` (saves summary to `examHistory` capped at 50, adds all missed exam question IDs to `missedQueue`, awards `+100 XP` + `+100 XP` pass bonus, updates daily streak)
    - `Future<void> resetProgress()`

- [ ] **Step 1: Write failing tests in `test/data/progress_repository_test.dart`**

Test cases:
- `test('defaults to French locale, sound enabled, and empty UserProgress')`
- `test('persists and reloads locale, sound toggle, and UserProgress')`
- `test('recovers safely to UserProgress.initial() when stored JSON is corrupted')` *(Review Focus #3)*
- `test('AppState.setLocale switches locale live without wiping progress')`
- `test('AppState.recordExamCompletion appends exam history, adds mistakes to missedQueue, and awards XP')`

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/data/progress_repository_test.dart`
Expected: FAIL (classes not implemented).

- [ ] **Step 3: Implement `ProgressRepository`, `FeedbackService`, and `AppState`**

Implement persistence keys (`locale`, `sound_enabled`, `user_progress_v1`) with `try/catch` JSON recovery, safe haptic `FeedbackService`, and reactive `AppState`.

- [ ] **Step 4: Run test and analyzer**

Run: `flutter test test/data/progress_repository_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 5: Commit**

```pwsh
git add lib/data/progress_repository.dart lib/state test/data/progress_repository_test.dart && git commit -m "feat: add local persistence repository, feedback service, and AppState"
```

---

### Task 6: Design System, Shared Widgets, App Shell, Home Hub & Progress Screen

**Files:**
- Create:
  - `lib/ui/theme/app_theme.dart`
  - `lib/ui/widgets/region_badge.dart`
  - `lib/ui/widgets/choice_tile.dart`
  - `lib/ui/widgets/timer_bar.dart`
  - `lib/ui/widgets/rank_progress_card.dart`
  - `lib/ui/screens/app_shell.dart`
  - `lib/ui/screens/home_screen.dart`
  - `lib/ui/screens/progress_screen.dart`
- Modify: `lib/main.dart`
- Test: `test/ui/app_shell_home_test.dart`

**Interfaces:**
- Consumes: `AppState`, `AppStrings`, `UserProgress`, `FlashcardEngine`, `RegionCode`, `TopicId`.
- Produces:
  - `AppTheme.light()` (Belgian blue `#0055A4`, red `#D92B2B`, amber `#F59E0B`, green `#16A34A`, warm light surface `#F8FAFC`).
  - `RegionBadge(region: RegionCode, strings: AppStrings)`
  - `ChoiceTile(letter: String, text: String, state: ChoiceTileState, onTap: VoidCallback?)` (`ChoiceTileState { idle, selected, correct, wrong, dimmed }`, minimum height `56.0`).
  - `TimerBar(remainingSeconds: double, totalSeconds: double)` (blue > 5s, amber ≤ 5s, red ≤ 3s).
  - `RankProgressCard(progress: UserProgress, strings: AppStrings, totalQuestions: int)`
  - `AppShell` (4 tabs: Home, Flashcards, Exam, Progress; top bar `FR | NL` pill + sound icon; `ConstrainedBox(maxWidth: 560)` responsive centering).
  - `HomeScreen` & `ProgressScreen` (with double-confirmed reset, active ruleset version badge `be-1975-2026`, and a voluntary Buy Me a Coffee support card launching `https://buymeacoffee.com/matella` via `url_launcher`).

- [ ] **Step 1: Write failing widget tests in `test/ui/app_shell_home_test.dart`**

Test cases:
- `testWidgets('HomeScreen renders in French by default and switches live to Dutch on FR|NL tap')`
- `testWidgets('HomeScreen displays Review Missed Cards banner only when missedQueue is non-empty')`
- `testWidgets('AppShell renders cleanly with zero overflow at 360x640 mobile and 1280x800 web')`
- `testWidgets('ProgressScreen displays exam history and requires double confirmation to reset')`

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/ui/app_shell_home_test.dart`
Expected: FAIL (UI files not implemented).

- [ ] **Step 3: Implement theme, shared widgets, `AppShell`, `HomeScreen`, `ProgressScreen`, and wire `lib/main.dart`**

Create the theme, 4 shared widgets, `HomeScreen`, `ProgressScreen`, and `AppShell` (using placeholder tabs for Flashcards/Exam until Tasks 7 & 8 wire them in), and bootstrap `AppState` in `lib/main.dart`.

- [ ] **Step 4: Run test and analyzer**

Run: `flutter test test/ui/app_shell_home_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 5: Commit**

```pwsh
git add lib/main.dart lib/ui test/ui/app_shell_home_test.dart && git commit -m "feat: add Material 3 Belgian road-sign theme, shared widgets, Home, and Progress screens"
```

---

### Task 7: Flashcards Mini-Game Flow (Hub, Arcade Play, Round Summary)

**Files:**
- Create:
  - `lib/ui/screens/flashcards/flashcard_hub_screen.dart`
  - `lib/ui/screens/flashcards/flashcard_play_screen.dart`
  - `lib/ui/screens/flashcards/flashcard_summary_screen.dart`
- Modify: `lib/ui/screens/app_shell.dart`, `lib/ui/screens/home_screen.dart`
- Test: `test/ui/flashcard_flow_test.dart`

**Interfaces:**
- Consumes: `AppState`, `FlashcardEngine`, `RoadSignView`, `RegionBadge`, `ChoiceTile`, `FeedbackService`.
- Produces:
  - `FlashcardHubScreen` (Quick Mix 10, Missed Cards Drill, 8 Topic Decks with mastery bar + 10-card Sprint / Full Deck choice).
  - `FlashcardPlayScreen({required List<ExamQuestionItem> deck, required String deckTitle, required AppState appState})` — full-screen arcade round with combo pill, XP gain indicator, instant feedback + slide-up rule explanation + `ruleRef` + Next button, and single-answer lock per card.
  - `FlashcardSummaryScreen` — round stats, XP earned, max combo, rank-up celebration if rank increased, "Drill Missed Cards" & "Play Again".

- [ ] **Step 1: Write failing widget tests in `test/ui/flashcard_flow_test.dart`**

Test cases:
- `testWidgets('Answering correctly increments combo, awards XP, shows explanation and ruleRef')`
- `testWidgets('Answering incorrectly highlights wrong & correct choices, resets combo, and queues missed card')`
- `testWidgets('Rapid double-tap on choices only registers the first tap and does not double-award XP')` *(Review Focus #4)*
- `testWidgets('Completing a round opens FlashcardSummaryScreen with accuracy and round bonus')`

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/ui/flashcard_flow_test.dart`
Expected: FAIL (flashcard screens not implemented).

- [ ] **Step 3: Implement Flashcard Hub, Arcade Play, and Summary screens, and wire into `AppShell` & `HomeScreen`**

Implement smooth animated card transitions (`AnimatedSwitcher`), combo multiplier pill, floating XP indicator, slide-up explanation panel, tap lock once answered, and direct launch from `HomeScreen` Quick Mix / Review Missed Cards buttons.

- [ ] **Step 4: Run test and analyzer**

Run: `flutter test test/ui/flashcard_flow_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 5: Commit**

```pwsh
git add lib/ui/screens/flashcards lib/ui/screens/app_shell.dart lib/ui/screens/home_screen.dart test/ui/flashcard_flow_test.dart && git commit -m "feat: implement arcade flashcards mini-game flow"
```

---

### Task 8: 50-Question Exam Simulation & Filterable Review Flow

**Files:**
- Create:
  - `lib/ui/screens/exam/exam_intro_screen.dart`
  - `lib/ui/screens/exam/exam_play_screen.dart`
  - `lib/ui/screens/exam/exam_result_screen.dart`
- Modify: `lib/ui/screens/app_shell.dart`, `lib/ui/screens/home_screen.dart`
- Test: `test/ui/exam_flow_test.dart`

**Interfaces:**
- Consumes: `AppState`, `ExamGenerator`, `ExamScorer`, `RoadSignView`, `RegionBadge`, `ChoiceTile`, `TimerBar`, `FeedbackService`, `FlashcardPlayScreen`.
- Produces:
  - `ExamIntroScreen` (official Category B rules summary + last exam badge + Start button).
  - `ExamPlayScreen({required List<ExamQuestionItem> questions, required AppState appState, Duration questionDuration = const Duration(seconds: 15)})` (`questionDuration` injectable for fast deterministic timer tests!).
  - `ExamResultScreen({required ExamResult result, required AppState appState})` — PASS/FAIL hero card, `-1`/`-5`/timeout breakdown, per-topic & per-region accuracy bars, filterable review (`Mistakes` / `Major Infractions` / `All`), and "Practice my mistakes in Flashcards" launcher.

- [ ] **Step 1: Write failing widget tests in `test/ui/exam_flow_test.dart`**

Test cases:
- `testWidgets('ExamPlayScreen hides right/wrong feedback and faute grave badges during exam')`
- `testWidgets('Rapid double-tap during 250ms lock-in records only the first choice and advances by 1 question')` *(Review Focus #4)*
- `testWidgets('Timer expiry on a major infraction auto-advances and deducts 5 points in final ExamResultScreen')` *(Review Focus #2)*
- `testWidgets('Tapping close triggers exit confirmation dialog and Cancel keeps exam active')`
- `testWidgets('ExamResultScreen filters Mistakes vs Major Infractions vs All and launches Flashcards for mistakes')`

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/ui/exam_flow_test.dart`
Expected: FAIL (exam screens not implemented).

- [ ] **Step 3: Implement Exam Intro, Exam Play, and Exam Result screens, and wire into `AppShell` & `HomeScreen`**

Implement smooth 100ms ticker countdown (`TimerBar`), neutral 250ms selection lock-in, 400ms timeout notice, `PopScope` + `[✕]` exit confirmation guard, official `ExamScorer` result handoff, `AppState.recordExamCompletion(result)`, filterable review cards with full FR/NL explanations, and one-tap Flashcards mistake drill.

- [ ] **Step 4: Run test and analyzer**

Run: `flutter test test/ui/exam_flow_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 5: Commit**

```pwsh
git add lib/ui/screens/exam lib/ui/screens/app_shell.dart lib/ui/screens/home_screen.dart test/ui/exam_flow_test.dart && git commit -m "feat: implement 50-question Belgian Category B exam simulation and review"
```

---

### Task 9: GitHub Pages CI, Android Play Store Packaging & Final Verification

**Files:**
- Create: `.github/workflows/ci.yml`, `.github/workflows/deploy-pages.yml`, `.github/workflows/release-android.yml`, `.github/workflows/code-update-watch.yml`, `README.md`
- Modify: `web/index.html`, `android/app/src/main/AndroidManifest.xml`

**Interfaces:**
- Consumes: Complete Flutter app from Tasks 1–8.
- Produces:
  - `.github/workflows/ci.yml`: Runs `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build web --release` on push/PR.
  - `.github/workflows/deploy-pages.yml`: Builds `flutter build web --release --base-href "/${{ github.event.repository.name }}/"` on push to `main` and deploys via `actions/upload-pages-artifact` + `actions/deploy-pages`.
  - `.github/workflows/release-android.yml`: Tag-triggered (`v*`) workflow that decodes keystore & `key.properties` from GitHub Secrets, runs `flutter test`, builds `flutter build appbundle --release`, and uploads to Google Play (`r0adkll/upload-google-play`, `track: internal`).
  - `.github/workflows/code-update-watch.yml`: Monthly scheduled workflow (plus `workflow_dispatch`) checking Belgian code update sources (`codedelaroute.be` / `wegcode.be`) and opening a deduplicated reminder issue ahead of 2027/2028 *Code de la voie publique* changes.
  - Clean `android:label="CodeRoute BE"` in `AndroidManifest.xml` and `<title>CodeRoute BE</title>` in `web/index.html`.
  - `README.md`: Local dev commands, GitHub Pages setup steps, Google Play Store `.aab` keystore & GitHub Secrets setup guide, legal source attribution (Belgian *Code de la route* 1975 as amended through 2026 + Brussels/Wallonia/Flanders decrees), and `https://buymeacoffee.com/matella` support link.

- [ ] **Step 1: Add CI/CD workflows, update Android/Web titles, and write `README.md`**

Create `.github/workflows/ci.yml`, `.github/workflows/deploy-pages.yml`, and `README.md`; verify `web/index.html` uses `<base href="$FLUTTER_BASE_HREF">` so `--base-href` works on GitHub Pages.

- [ ] **Step 2: Run full end-to-end verification suite**

Run:
```pwsh
flutter analyze
flutter test
flutter build web --release --base-href "/code-route-be/"
```
Expected:
- `flutter analyze`: `No issues found!`
- `flutter test`: All unit, validator, and widget tests PASS.
- `flutter build web`: Succeeds cleanly and outputs `build/web/index.html` + bundled JSON/SVG assets.

- [ ] **Step 3: Commit**

```pwsh
git add -A && git commit -m "chore: add GitHub Pages deployment, CI workflow, and Play Store release guide"
```
