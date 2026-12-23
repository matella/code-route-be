# Design Document: Belgian Driving Code Revision App (Category B)

**Date:** 2026-12-23  
**Project Directory:** `C:\Users\matth\.gemini\antigravity\scratch\code-route-be`  
**Target Platforms:** Android (Google Play Store `.aab`), iOS, and Web (GitHub Pages)  
**Working App Name:** **CodeRoute BE** *(builder/user can rename before Play Store submission)*

---

## 1. Intent & Why

The user wants a fun, game-like mobile and web revision app to prepare for and pass the **Belgian Category B driving license theory exam** (*permis de conduire théorique B* / *theoretisch rijexamen B*).

Instead of a dry PDF or static textbook, the app pairs:
1. A fast-paced **4-choice arcade flashcard mini-game** for building recall and drilling weak spots, with
2. A realistic **50-question Category B exam simulation** that faithfully applies official Belgian timing, scoring, major-infraction penalties, and multi-region rules.

---

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
- **Bilingual (French primary + Dutch):** French by default, with an instant in-app `FR / NL` toggle that translates all UI text, questions, choices, explanations, ranks, and topic names without losing session state.
- **All three Belgian regions always covered:** Regardless of the chosen language, both flashcards and exams include federal rules plus regional rules across **Brussels-Capital**, **Wallonia**, and **Flanders** (with explicit region tags and explanations whenever rules diverge).
- **Arcade Flashcard Mini-Game:** 4-choice flashing cards across syllabus topic decks, streaks, combo multipliers, XP & rank progression, instant answer feedback with clear rule explanations, and smart re-drilling of missed questions.
- **Official-Rules 50-Question Exam:** 50 timed questions (15 seconds each), passing score **41/50**, official penalty model (**-5 points** for *fautes graves* / *zware overtredingen*, **-1 point** for standard mistakes), and a complete post-exam breakdown & mistake review.
- **Offline-First & Crisp Built-In Visuals:** All questions, translations, Belgian road sign SVGs, and intersection/signal diagrams are bundled directly in the app—zero external network dependency during play.
- **Play Store + GitHub Pages Ready:** One codebase that compiles to a self-contained Android App Bundle (`.aab`) for Google Play and deploys a static web build to GitHub Pages via GitHub Actions.

### Non-Goals
- User accounts, authentication, cloud sync, or online multiplayer/leaderboards.
- Licensing or hosting real-world street photography.
- Monetization (ads, subscriptions, in-app purchases).
- Driving license categories other than Category B (no A, C, D, G).
- Spoken audio / text-to-speech question narration in v1.

### Anti-Goals (What Would Make This a Failure)
- **Region-blind Belgian questions:** Asking "What is the speed limit outside a built-up area?" without specifying or showing the region (Flanders 70 km/h vs. Wallonia/Brussels 90 km/h), or getting Brussels' default 30 km/h rule wrong.
- **Dry, sluggish UX:** Slow transitions, tiny unreadable signs, or answer buttons cramped on a phone screen.
- **Fragile external assets:** Broken remote image links or requiring internet connectivity to study.
- **Misleading exam simulation:** Revealing answers or revealing which questions are *fautes graves* before the 50-question exam ends.

---

## 3. Approaches Considered

| Approach | Summary | Trade-offs | Decision |
|---|---|---|---|
| **1. Single-codebase Flutter (Android + iOS + Web)** | Native Dart/Flutter app compiling directly to Android `.aab`, iOS, and static Web (`flutter build web --base-href`) with bundled JSON questions and SVG signs. | Web initial load is ~2–3 MB (caches after first visit), slightly heavier than plain JS. Native Android performance, zero Play Store WebView review risk, Flutter 3.47.7 already installed locally. | **Selected** (user confirmed) |
| **2. React + TypeScript + Vite + Capacitor** | Lightweight web app for GitHub Pages wrapped in a Capacitor Android project for Play Store. | Tiny web bundle, but runs inside Android WebView and adds a JS-to-Android bridge layer to maintain. | Rejected (Play Store is primary target) |
| **3. Dual Codebase (Flutter/Native mobile + React Web)** | Separate native mobile and React web frontends sharing JSON data. | Doubles UI, animation, sign rendering, and bug-fix maintenance for a solo revision app. | Rejected (unnecessary maintenance cost; JSON + SVG data keeps future web split possible if ever needed) |

---

## 4. Constraints & Environment

- **Toolchain:** Flutter `3.47.7` (stable) / Dart `3.13.5` already installed on the user's Windows machine.
- **Android Build Note:** `ANDROID_HOME` / `adb` are not yet configured locally; the project will include complete Android Gradle configuration, adaptive icon setup, and a GitHub Actions workflow (plus clear local build instructions) so `.aab` builds work cleanly once Android SDK is installed or in CI.
- **GitHub Pages Routing:** Flutter Web build must support subpath hosting (`--base-href "/<repo-name>/"`) and avoid server-dependent URL routing (use hash routing or in-app navigation so refreshing never 404s on GitHub Pages).
- **Local Persistence:** `shared_preferences` (maps to Android `SharedPreferences`, iOS `NSUserDefaults`, and Web `localStorage`) — 100% offline, zero native SQLite web incompatibilities.
- **Portrait-First Responsive Layout:** Optimized for mobile portrait screens (`360×640` to `430×932`), gracefully centered in a mobile-proportioned column (`max-width: 560dp` for gameplay cards, responsive grid on wider desktop web screens) so it looks intentional on both phones and GitHub Pages desktop browsers.

---

## 5. Content & Belgian Category B Domain Rules

### 5.1 Unified 4-Choice Format *(Design Call)*
- Every question in the question bank has **4 distinct choices** (`A`, `B`, `C`, `D`) and exactly **1 correct answer**.
- This matches the user's request for 4-choice flashing cards and allows the entire question bank to power both Flashcard mode and the 50-question Exam mode seamlessly.
- Answer choices are **shuffled** on every presentation (preserving stable `choiceId` mapping to `correctChoiceId`) so the user learns rules rather than button positions.

### 5.2 All Three Regions Always Included
Every question carries a `region` metadata tag:
- `all` — Federal / nationwide Belgian Highway Code rule (`Belgique` / `België`)
- `brussels` — Brussels-Capital Region rule (`Bruxelles` / `Brussel`)
- `wallonia` — Wallonia rule (`Wallonie` / `Wallonië`)
- `flanders` — Flanders rule (`Flandre` / `Vlaanderen`)

**Key regional rules that MUST be accurately represented and tested:**
- **Inside built-up areas (`F1a`–`F3a`):** Brussels = **30 km/h** default (unless signed 50/70 on structural axes); Wallonia & Flanders = **50 km/h** default.
- **Outside built-up areas (ordinary road, not 2×2 separated):** Flanders & Brussels = **70 km/h** default (Brussels lowered from 90 to 70 km/h via Arrêté Gouv. RBC 16/07/2020, in force 1 Jan 2021); Wallonia = **90 km/h** default.
- **2×2 lanes separated by a physical central reservation** (or motorways `F5`): **120 km/h** across all 3 regions (without physical separation, reverts to regional ordinary road limit: 70 in Flanders/Brussels, 90 in Wallonia).
- **Motorways (`F5`):** Max **120 km/h**, min **70 km/h** (normal conditions, flat road).
- **Low-Emission Zones (`F117`/`F118`):** Brussels, Antwerp, Ghent (and Wallonia framework).
- **Federal universal rules:** Residential/meeting zone `F12a` (20 km/h), cycle street `F111` (30 km/h, no overtaking cyclists), emergency corridor (*couloir de secours* / *reddingsstrook*), zipper merging (*tirette* / *ritsen*), lateral passing distance for cyclists/pedestrians (1 m in built-up area, 1.5 m outside).

When a question tests a regional rule (e.g., speed outside built-up area), the **region is explicitly stated in the question prompt AND displayed as a visual region badge** (`Flandre`, `Wallonie`, `Bruxelles`) so there is never ambiguity.

### 5.3 Syllabus Topics (8 Decks)
The initial v1 question bank contains **at least 160 handcrafted, verified bilingual (FR + NL) questions** (~20 per topic), stored as modular JSON files under `assets/data/questions/`:

1. `speed_regions` — **Vitesses & Régions** / **Snelheid & Gewesten** (~22 questions)
2. `road_signs` — **Signalisation routière** / **Verkeersborden** (~28 questions covering A, B, C, D, E, F, G/M signs)
3. `signals_agents` — **Signaux, Feux & Agents** / **Lichten, Tekens & Bevoegde personen** (~18 questions: hierarchy of rules, agent arm signals, traffic/tram/rail lights, road markings)
4. `priority` — **Priorité & Carrefours** / **Voorrang & Kruispunten** (~22 questions: priority to the right, B1/B5/B9/B15/B17, roundabouts, trams, vulnerable users, private exits)
5. `parking` — **Arrêt & Stationnement** / **Stilstaan & Parkeren** (~20 questions: stopping vs parking, E1–E9, 5m/15m/20m distances, yellow broken line, blue disc)
6. `maneuvers_motorway` — **Position, Dépassement & Autoroutes** / **Plaats op de weg, Inhalen & Autosnelwegen** (~20 questions: overtaking bans, zipper merge, emergency corridor, tunnels, motorways)
7. `safety_infractions` — **Sécurité, Usagers & Fautes graves** / **Veiligheid, Weggebruikers & Zware overtredingen** (~20 questions: alcohol 0.5‰/0.22 mg/L, mobile phone in hand, seatbelts, child seats, braking distance, fog lights, emergency protocol)
8. `vehicle_docs` — **Véhicule, Documents & Éco-conduite** / **Voertuig, Documenten & Ecodriving** (~14 questions: mandatory documents & equipment, 1.6 mm tire tread, load overhang limits, dashboard lights, LEZ)

Across the bank, roughly **25–30% of questions** are tagged `isMajorInfraction: true` (real Belgian 3rd/4th degree infractions & serious speeding, such as running a red light, ignoring a police officer, failing to yield priority, overtaking on a pedestrian crossing or hill crest, holding a phone while driving, driving the wrong way on a motorway, drunk driving, ignoring a STOP sign `B5`).

### 5.4 Question JSON Schema
```json
{
  "id": "spd_001",
  "rulesetVersion": "be-1975-2026",
  "topic": "speed_regions",
  "region": "flanders",
  "isMajorInfraction": false,
  "visual": {
    "type": "sign",
    "ref": "F3a"
  },
  "question": {
    "fr": "En Flandre, vous quittez une agglomération (panneau F3a) sur une route ordinaire à 2×1 bande sans autre panneau. Quelle est la vitesse maximale autorisée ?",
    "nl": "In Vlaanderen verlaat je een bebouwde kom (bord F3a) op een gewone weg met 2×1 rijstroken zonder ander bord. Wat is de maximumsnelheid?"
  },
  "choices": [
    { "id": "a", "fr": "50 km/h", "nl": "50 km/u" },
    { "id": "b", "fr": "70 km/h", "nl": "70 km/u" },
    { "id": "c", "fr": "90 km/h", "nl": "90 km/u" },
    { "id": "d", "fr": "120 km/h", "nl": "120 km/u" }
  ],
  "correctChoiceId": "b",
  "explanation": {
    "fr": "En Flandre, hors agglomération sur une route ordinaire, la vitesse maximale par défaut est de 70 km/h (contre 90 km/h en Wallonie et à Bruxelles).",
    "nl": "In Vlaanderen is de standaard maximumsnelheid buiten de bebouwde kom op een gewone weg 70 km/u (tegenover 90 km/u in Wallonië en Brussel)."
  },
  "ruleRef": "Art. 11.2 (Vlaanderen)"
}
```

### 5.5 Built-In Vector Visuals (Belgian Road Signs & Diagrams)
Rendered cleanly via `flutter_svg` from bundled SVG files under `assets/signs/` and `assets/diagrams/` (making them sharp on all DPIs, 100% offline, and reusable outside Flutter):
- **Belgian Road Signs (~45–55 SVGs):** Authentic Belgian color codes, proportions, and shapes:
  - **A (Danger):** `A1a` (bend), `A7a` (narrowing), `A14` (speed bump), `A21` (pedestrians), `A23` (children/school), `A25` (cyclists), `A31` (roadworks), `A45`/`A47` (level crossing), `A51` (general danger).
  - **B (Priority):** `B1` (give way inverted triangle), `B5` (STOP octagon), `B9` (priority road diamond), `B11` (end of priority road), `B15` (priority at next intersection), `B17` (priority to the right), `B19` (give way oncoming), `B21` (priority over oncoming).
  - **C (Prohibition):** `C1` (no entry), `C3` (prohibited both directions), `C5` (no motor vehicles >2 wheels), `C11` (no cyclists), `C31a`/`C31b` (no left/right turn), `C33` (no U-turn), `C35` (no overtaking), `C43_30`/`C43_50`/`C43_70`/`C43_90` (speed limits), `C45` (end speed limit), `C46` (end all local bans).
  - **D (Obligation):** `D1` (mandatory direction arrow), `D5` (roundabout), `D7` (mandatory cycle path), `D9` (shared/split cycle & pedestrian path).
  - **E (Stopping & Parking):** `E1` (no parking), `E3` (no stopping or parking), `E5` (no parking 1–15), `E7` (no parking 16–31), `E9a` (parking allowed), `E9a_disc` (blue disc zone).
  - **F (Indication):** `F1a` (built-up area), `F3a` (end built-up area), `F4a`/`F4b` (Zone 30 start/end), `F5` (motorway), `F9` (road for motor vehicles), `F12a` (residential/meeting zone), `F17` (bus lane), `F19` (one-way street), `F49` (pedestrian crossing), `F111` (cycle street), `F117` (LEZ).
  - **Sub-panels (M/G):** e.g., `M2` (except cyclists), `Xa` (distance), `G_rain` (when wet) — composable via `sign_group` (e.g. `["C1", "M2"]`).
- **Traffic & Intersection Diagrams (~12–15 SVGs):** Clean top-down minimalist vector diagrams (distinct color-coded cars: red = your car "YOU", blue/yellow = other cars, tram on rails, pedestrian crossing, dashed/solid lines, police officer arm gestures: stop front/back, stop all, proceed) so visual priority and signal questions are instantly legible on mobile.

---

## 6. Game Modes & User Experience

### 6.1 Navigation Structure
Simple, flat mobile-first navigation with a persistent bottom navigation bar on top-level tabs (**Home**, **Flashcards**, **Exam**, **Progress**) and full-screen distraction-free views during active gameplay. A compact `FR | NL` pill sits in the top bar on non-gameplay screens (and inside the pause/settings sheet during flashcards).

### 6.2 Screen 1: Home Hub
```text
+---------------------------------------+
| CodeRoute BE          [FR | NL]  [🔊] |
+---------------------------------------+
| [Badge] Conducteur  •  640 XP         |
| [========------] 160 XP to next rank  |
| 🔥 Streak: 5 days   🎯 Mastery: 42%   |
+---------------------------------------+
|  ⚡ FLASHCARDS MINI-GAME              |
|  4-choice sprints • Combos & XP       |
|  [ Play Quick Mix ]  [ Pick Topic ]   |
+---------------------------------------+
|  🏁 EXAMEN BLANC (50 QUESTIONS)       |
|  15s/Q • 41/50 • Faute grave = -5     |
|  Last: 43/50 (Réussi)  [ Start Exam ] |
+---------------------------------------+
|  🔁 REVIEW MISSED CARDS (7 due)  [>]  |
+---------------------------------------+
```

### 6.3 Screen 2: Flashcards Mini-Game
- **Deck Selection:**
  - **Quick Mix** (10 random questions weighted toward unseen & weak topics across all 3 regions)
  - **Missed Cards Drill** (appears highlighted whenever ≥1 missed question exists)
  - **8 Topic Decks** (each showing mastery bar `X / Y mastered` and option for **10-card Sprint** or **Full Deck**)
- **Gameplay Loop:**
  1. Card slides/flips in showing: Topic chip, Region badge (`Belgique` / `Bruxelles` / `Wallonie` / `Flandre`), SVG visual (if present), and question text.
  2. Top HUD shows progress (`4 / 10`), live **Combo badge** (`🔥 x2`), and **XP counter** (`+45 XP`).
  3. **4 large answer buttons** (`A`, `B`, `C`, `D`, ≥56dp tall, wrapping cleanly for longer French/Dutch text).
  4. **Instant Feedback on Tap:**
     - **Correct:** Card pulses green, combo increments, XP floats up (`+20 XP`), subtle haptic tap + chime (if sound enabled), and a concise **Rule Explanation card** slides up below with `ruleRef` and a **Next →** button.
     - **Wrong:** Tapped choice shakes/highlights red, correct choice highlights green, combo resets to `0`, heavier haptic buzz, question is added to the **Missed Cards queue** (`masteryCount = 0`), and the **Rule Explanation card** appears clearly so the user learns immediately before tapping **Next →**.
- **XP & Combo Formula *(Design Call)*:**
  - Base `+10 XP` per correct answer.
  - Combo multiplier: streak 1–2 = `1.0×` (+10), streak 3–4 = `1.5×` (+15), streak 5–9 = `2.0×` (+20), streak 10+ = `3.0×` (+30).
  - Round completion bonus: `+25 XP` (or `+50 XP` for 100% accuracy).
- **Rank Ladder (6 Ranks, FR / NL) *(Design Call)*:**
  1. `0 XP` — *Piéton Curieux* / *Nieuwsgierige Voetganger*
  2. `250 XP` — *Apprenti Conducteur* / *Leerling-Bestuurder*
  3. `750 XP` — *Pilote Urbain* / *Stadsbestuurder*
  4. `1,500 XP` — *As de la Priorité* / *Voorrangskampioen*
  5. `3,000 XP` — *Maître des Trois Régions* / *Meester van de Drie Gewesten*
  6. `5,000 XP` — *Permis en Poche* / *Rijbewijs op Zak*
- **Missed Cards Smart Queue *(Design Call)*:**
  - Any wrong answer (in Flashcards OR Exam) adds the question to the missed queue with `consecutiveCorrect = 0`.
  - Answering it correctly **2 times** in Flashcards removes it from the missed queue and marks it mastered.

### 6.4 Screen 3: 50-Question Exam Game
- **Exam Rules Intro:** Displays official Belgian Category B rules clearly:
  - **50 questions** drawn across all 8 topics and all 3 regions.
  - **15 seconds** per question (countdown starts immediately when the question renders).
  - **Scoring:** Start at `50/50`. Standard mistake or timeout = `-1`. Major infraction (*faute grave* / *zware overtreding*) = `-5`. Pass at **≥ 41/50**.
  - No mid-exam answer reveal and no advance warning of which questions are *fautes graves* (matching the real exam).
- **Exam Question Sampling Algorithm *(Design Call)*:**
  - Draws exactly 50 unique questions with balanced topic quotas (proportional to the 8 topics, guaranteeing every topic is represented).
  - Guarantees **8 to 10 major-infraction questions** (`isMajorInfraction == true`) per 50-question exam (mirroring official exam distribution where 2 major infractions fail the test).
  - Guarantees at least **6 explicitly regional questions** (≥2 Brussels, ≥2 Wallonia, ≥2 Flanders) in every exam.
- **Exam Gameplay Screen:**
  ```text
  +---------------------------------------+
  | [✕]   Question 14 / 50        ⏱ 11s  |
  | [===========-------------] (timer bar)|
  +---------------------------------------+
  | [Region: Wallonie]                    |
  |         [ SVG Road Sign / Diagram ]   |
  |  Question prompt text in FR or NL...  |
  +---------------------------------------+
  | [ A ] Choice text 1                   |
  | [ B ] Choice text 2                   |
  | [ C ] Choice text 3                   |
  | [ D ] Choice text 4                   |
  +---------------------------------------+
  ```
  - **Timer behavior:** Smooth 15-second bar; turns amber at ≤5s, red at ≤3s (with subtle haptic tick on mobile). When timer reaches `0`, marks question as `timedOut` (unanswered = wrong, `-1` or `-5`) and auto-advances after a 400ms "Temps écoulé / Tijd op" flash.
  - **Selection behavior:** Tapping a choice locks it in with a crisp 250ms highlight (neutral accent color—no right/wrong spoiler!) and advances to the next question.
  - **Exit guard:** Tapping `[✕]` or Android Back shows a confirmation dialog so an accidental press never aborts an exam.
- **Exam Results & Review Screen:**
  - **Hero Result Card:** `RÉUSSI` / `GESLAAGD` (green) if score ≥ 41, else `ÉCHOUÉ` / `GEZAKT` (red), with large score `XX / 50` (floored at `0`).
  - **Penalty Summary:** Correct answers, Standard errors (`-1`), Major infractions (`-5`), Timeouts.
  - **Breakdown by Topic & Region:** Compact progress bars highlighting weakest topics.
  - **Filterable Question Review:** Filter pills (`Erreurs / Fouten`, `Fautes graves / Zware overtredingen`, `Toutes / Alle`). Each row expands/displays the sign/diagram, user's chosen answer, correct answer, `-5` / `-1` badge, region badge, and full explanation.
  - **Action Buttons:** `Réviser mes erreurs en Flashcards` (adds all exam mistakes to Missed Queue & launches Flashcard drill) + `Nouvel Examen`.
  - **XP Reward:** Completing a 50-question exam awards `+100 XP` (plus `+100 XP` bonus if passed).

### 6.5 Screen 4: Progress & History
- Current rank, total XP, current & best daily study streak, total unique questions mastered (`X / N`), and per-topic mastery bars.
- Past 50-question exam history list (most recent first: date, score `/50`, pass/fail badge, major-infraction count).
- Reset progress option (behind a double confirmation dialog).
- Compact **About / Support** card at the bottom displaying the active ruleset version (`be-1975-2026`) and a tasteful **"Offrir un café / Koop een koffie"** button opening `https://buymeacoffee.com/matella` in an external browser (100% voluntary, zero locked features).

---

## 7. Data Persistence & State Architecture

- **Clean Layered Flutter Architecture:**
  - `lib/data/` — Models (`Question`, `LocalizedText`, `VisualAsset`, `ExamSession`, `ExamAnswer`, `UserProgress`), JSON asset loader (`QuestionRepository`), `ProgressRepository` (`shared_preferences` JSON serialization).
  - `lib/domain/` — Pure Dart game engines (100% unit-testable without Flutter widgets):
    - `ExamGenerator` (balanced 50-question sampler with topic, region, and major-infraction quotas)
    - `ExamScorer` (official Belgian scoring: `max(0, 50 - penalties)`, pass ≥ 41)
    - `FlashcardEngine` (combo, XP, rank lookup, smart missed-card graduation logic)
  - `lib/ui/` — Theme (`AppTheme`), reusable widgets (`RoadSignView`, `RegionBadge`, `ChoiceTile`, `TimerBar`), and feature screens (`home`, `flashcards`, `exam`, `progress`).
  - `lib/l10n/` — Strongly typed FR/NL UI strings (clean static dictionary or Flutter `gen_l10n` ARB files — leaving exact mechanism to builder, must support instant live toggle without app restart).
- **Persistence Keys (`shared_preferences`):**
  - `locale`: `"fr"` | `"nl"` (default `"fr"`)
  - `sound_enabled`: `bool` (default `true`)
  - `user_progress_v1`: JSON blob containing `xp`, `dailyStreak`, `lastStudiedDate`, `masteredQuestionIds`, `missedQueue` (`Map<String, int>` of questionId → consecutiveCorrect), `examHistory` (list of last 50 exam summaries).

---

## 8. Packaging, CI & Deployment

- **Android (Google Play Store):**
  - Application ID: `be.coderoute.quiz` (placeholder, easy to update in `android/app/build.gradle.kts`).
  - Target/Min SDK: Flutter 3.47 defaults (minSdk ≥ 21, targetSdk latest Play Store requirement).
  - Offline assets: All JSON question banks and SVG visuals declared in `pubspec.yaml` under `flutter.assets`.
  - App icon & splash configured cleanly; release signing documented in `README.md` (with `key.properties` gitignored).
- **GitHub Pages (Web) & Automated Release / Rule-Watch CI:**
  - `.github/workflows/deploy-pages.yml`: Builds `flutter build web --release --base-href "/${{ github.event.repository.name }}/"` and publishes `build/web` to GitHub Pages automatically on push to `main`.
  - `.github/workflows/release-android.yml`: Tag-triggered (`v*`) workflow that decodes the release keystore from GitHub Secrets, builds a signed Play Store `.aab` (`flutter build appbundle --release`), and uploads to Google Play (`r0adkll/upload-google-play`) on the internal track (ready to promote).
  - `.github/workflows/code-update-watch.yml`: Monthly scheduled workflow checking official Belgian Highway Code update sources (`codedelaroute.be` / `wegcode.be`) and opening a reminder GitHub Issue ahead of rule amendments or the 2028 *Code de la voie publique* activation.
  - Web manifest (`web/manifest.json`) configured with app name, Belgian-accent theme color, and icons so mobile web users can also add it to their home screen.
- **Verification Strategy:**
  - Unit tests covering `ExamScorer` (including -5 major infraction, timeout penalty, 41/50 boundary, 0 floor), `ExamGenerator` (50 unique questions, regional coverage, major-infraction quota), `FlashcardEngine` (combos, XP, ranks, missed-card graduation), and **Question Bank Validator Test** (automated test asserting every JSON question has valid FR & NL text, 4 distinct choices, valid `correctChoiceId`, valid topic/region, and every referenced SVG asset actually exists on disk!).
  - Widget tests covering language switching (FR ↔ NL), flashcard answer feedback + explanation display, and exam timer/navigation flow.
  - `flutter analyze`, `flutter test`, and `flutter build web --release` must all pass cleanly.

---

## 9. Left to the Builder

- Exact state management choice (`ChangeNotifier`/`Provider` vs `Riverpod` — keep dependencies minimal and idiomatic).
- Exact Material 3 visual theme tokens, typography, animations, and light/dark polish (aim for crisp high-contrast Belgian road-sign clarity).
- Exact sound effect implementation (bundled tiny `.wav`/`.mp3` tones via `audioplayers` or pure haptic-first with optional audio — must work cleanly on both Android and Web without autoplay crashes).
- Exact SVG path authoring for the ~45–55 Belgian road signs and ~12–15 intersection/agent diagrams (must be visually authentic and validated by the asset-existence test).
- Exact test file organization and GitHub Actions Flutter version pinning.
