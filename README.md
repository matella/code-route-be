# CodeRoute BE

**Offline-first trilingual (FR / NL / DE) Belgian Category B driving theory revision mini-game — Flashcards & Official 50-Question Exam Simulation (372 multi-variant questions).**

[![Live Web App](https://img.shields.io/badge/Live%20Web%20App-GitHub%20Pages-0055A4?style=flat-square&logo=github)](https://matella.github.io/code-route-be/)
[![CI](https://github.com/matella/code-route-be/actions/workflows/ci.yml/badge.svg)](https://github.com/matella/code-route-be/actions/workflows/ci.yml)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Support%20CodeRoute%20BE-FFDD00?style=flat-square&logo=buy-me-a-coffee&logoColor=000000)](https://buymeacoffee.com/matella)

---

## Overview / Aperçu / Overzicht

**CodeRoute BE** helps candidates in Belgium prepare for the **Category B theoretical driving exam** (*Permis théorique B* / *Theoretisch rijbewijs B*) on Web (GitHub Pages PWA) and Android:

- **100% Offline-First & Private**: No account, no ads, no analytics, and zero network calls required to study. All questions, vector signs, intersection diagrams, and study progress live locally on your device.
- **Instant Trilingual Toggle (`FR` / `NL` / `DE`)**: Switch between Belgium's three national languages — French, Dutch, and German (*Deutschsprachige Gemeinschaft*) — at any moment. Every UI label, question prompt, choice, pedagogical explanation, and legal article citation (`ruleRef`) updates immediately.
- **372 Multi-Variant Anti-Memorization Questions**: Covers all 8 official syllabus topics with multiple differently-formulated versions of key signs, rules, regional limits, and *fautes graves*, balanced `a/b/c/d` keys, and runtime choice-slot shuffling on every session.
- **All 3 Belgian Regions + Federal Code**: Explicit regional coverage and badges across all three regional built-up-area / outside-built-up-area speed regimes — **Brussels (30 / 70 km/h)** (*Bruxelles-Capitale / Brussel*, *Ville 30 / Stad 30*), **Flanders (50 / 70 km/h)** (*Flandre / Vlaanderen*), and **Wallonia (50 / 90 km/h)** (*Wallonie / Wallonië*) — alongside federal traffic rules.
- **Arcade Flashcards Mini-Game**:
  - **Quick Mix (10 cards)** prioritizing unseen and previously missed cards, **8 Topic Decks**, and a dedicated **Missed-Cards Drill** queue.
  - **Combo streaks (`x1.5`, `x2`, `x3` XP multipliers) and optional haptic feedback**, immediate legal explanations, and a 6-tier trilingual Belgian rank ladder (*Piéton Curieux / Nieuwsgierige Voetganger / Neugieriger Fußgänger* -> *Permis en Poche / Rijbewijs op Zak / Führerschein sicher*).
- **Official 50-Question Belgian Exam Simulation**:
  - Quota-balanced 50-question generator drawing across all 8 official syllabus topics, all 3 regions, and realistic major-infraction (*faute grave / zware overtreding*) proportions.
  - **15-second timer** per question with automatic progression.
  - Authentic Belgian exam scoring: start at **`50 / 50`**, **`-1`** per ordinary mistake or timeout, **`-5`** per major infraction (*faute grave* / *zware overtreding*) mistake or timeout (floored at `0`), with **`41 / 50`** required to pass.
  - Post-exam review filterable by mistakes, major infractions, and all questions.
- **Visual Sign & Rules Cheat-Sheet (`Mémo / Gids / Memo`)**: Searchable, filterable offline library of all **58 bundled road signs**, 3-region speed comparison table (Brussels 30/70, Flanders 50/70, Wallonia 50/90), parking & stopping-distance cheat sheet, and *Fautes graves* (`−5`) checklist with 1-tap drill.
- **Exam Read-Aloud (TTS), Bookmarks & Spaced Repetition**: Optional `fr-BE` / `nl-BE` / `de-BE` speech synthesis (`speechSynthesis` on Web, `TextToSpeech` on Android, `AVSpeechSynthesizer` on iOS), star bookmarks, Leitner 3/7/14-day spaced repetition, daily study goals (`10 / 15 / 20 / 30`), Exam Readiness Gauge, weakest-topic shortcut, Web Audio API feedback chimes/ticks, and hash URL deep-linking (`#/`, `#/flashcards`, `#/exam`, `#/guide`, `#/progress`).
- **Crisp Vector Road Signs & Diagrams**: Bundled SVG Belgian road signs (`assets/signs/*.svg`, 58 signs, series A–F & sub-panels) and **28** top-down trilingual-clean traffic scenario diagrams (`assets/diagrams/*.svg`).
- **Store-Ready Privacy & iOS/Android CI**: Hosted trilingual Privacy Policy at [`/privacy/`](https://matella.github.io/code-route-be/privacy/), `--dart-define=STORE_RELEASE=true` gate hiding external tip links in Play Store / App Store release builds, `1024×500` feature graphic, trilingual listings (`docs/store/store_listings.md`), and `.github/workflows/release-ios.yml` (`macos-latest` TestFlight workflow).

---

## Local Development

### Prerequisites

- **Flutter** `3.47.7` (stable channel) / **Dart** `^3.13.5`

### Common Commands

```bash
# Install dependencies
flutter pub get

# Static analysis (zero lints/warnings policy)
flutter analyze

# Run full unit, widget, and question-bank validation test suite
flutter test

# Launch locally in Chrome
flutter run -d chrome

# Build production web bundle (for a /code-route-be/ subpath)
flutter build web --release --base-href "/code-route-be/"
```

---

## Deploying to GitHub Pages

`.github/workflows/deploy-pages.yml` automatically tests, builds, and deploys the Flutter Web app on every push to `main` (and supports manual runs via **Run workflow**).

1. Push the repository to GitHub (`https://github.com/matella/code-route-be`).
2. In your GitHub repository, open **Settings -> Pages**.
3. Under **Build and deployment -> Source**, select **GitHub Actions**.
4. Push to `main` (or open **Actions -> Deploy to GitHub Pages -> Run workflow**).
5. The workflow builds with `--base-href "/${{ github.event.repository.name }}/"` (preserving `<base href="$FLUTTER_BASE_HREF">` in `web/index.html`) and publishes the app at `https://matella.github.io/code-route-be/`.

---

## Google Play Store `.aab` Release Guide

Android packaging uses application ID `be.coderoute.quiz` and display label **CodeRoute BE**. Release signing in `android/app/build.gradle.kts` loads `android/key.properties` when present and **safely falls back to debug signing** when `android/key.properties` is absent, so local development and PR builds work out of the box.

### 1. Create an Upload Keystore

Generate your upload keystore once and store a secure offline backup (both `android/key.properties` and `*.jks` are gitignored):

```bash
keytool -genkey -v \
  -keystore android/app/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

### 2. Local Signed Build (Optional)

Create `android/key.properties` (never commit this file):

```properties
storePassword=<your-keystore-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=upload-keystore.jks
```

Then build the Play Store Android App Bundle locally:

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### 3. Automated GitHub Actions Release (`release-android.yml`)

`.github/workflows/release-android.yml` builds a signed `.aab`, verifies the signature with `jarsigner`, and uploads it to the Google Play **Internal** track (`status: draft`) whenever a `v*` tag is pushed.

1. **Bootstrap the app once in Google Play Console**: Create the `be.coderoute.quiz` app in Google Play Console, enable Play App Signing, and upload your very first `.aab` manually once (Google Play requires the initial upload via the UI before unlocking the Google Play Developer API).
2. **Create a Play Console Service Account**: Link a Google Cloud project / service account with **Release to testing tracks** (*Admin* or *Release Manager* on Internal testing) for `be.coderoute.quiz` and download its JSON key.
3. **Configure GitHub Repository Secrets** under **Settings -> Secrets and variables -> Actions**:

   | Secret Name | Value |
   | --- | --- |
   | `ANDROID_KEYSTORE_BASE64` | Base64-encoded contents of `upload-keystore.jks` (Linux/macOS: `base64 -i android/app/upload-keystore.jks \| tr -d '\n'`; PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes('android/app/upload-keystore.jks'))`) |
   | `ANDROID_KEYSTORE_PASSWORD` | Keystore password (`storePassword`) |
   | `ANDROID_KEY_PASSWORD` | Upload key password (`keyPassword`) |
   | `ANDROID_KEY_ALIAS` | Upload key alias (e.g. `upload`) |
   | `PLAY_STORE_SERVICE_ACCOUNT_JSON` | Raw JSON contents of the Google Play service account key |

4. **Bump Version & Tag a Release**:
   Update `version: X.Y.Z+BUILD` in `pubspec.yaml` (incrementing `+BUILD` for every Play upload), commit to `main`, and push a version tag:

   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```

> **Google Play Policy Note on Voluntary Tip Links:** The Web / open-source build includes a voluntary external support button (`https://buymeacoffee.com/matella`) on the Progress screen (`lib/ui/screens/progress_screen.dart` via `AppStrings.supportUrl`). Store release workflows (`release-android.yml` and `release-ios.yml`) automatically pass `--dart-define=STORE_RELEASE=true`, which hides the external tip button and displays a store-safe open-source note while keeping the hosted Privacy Policy link (`https://matella.github.io/code-route-be/privacy/`) visible.

---

## Updating Rules for the 2028 *Code de la voie publique* (`be-2028-cvp`)

Every question carries an explicit `rulesetVersion` tag (currently **`be-1975-2026`**), and `.github/workflows/code-update-watch.yml` runs on the 1st of every month to check `https://www.codedelaroute.be`, `https://www.wegcode.be`, and proximity to Belgium's upcoming ***Code de la voie publique* / *Code van de openbare weg*** transition (opening or updating a deduplicated `legal-watch` GitHub Issue when review is due).

To migrate the question bank to **`be-2028-cvp`** (or incorporate interim federal/regional decrees):

1. **Update Question Bank JSON**: Review and update affected prompts, answers, bilingual explanations, and `ruleRef` citations across all 8 files in `assets/data/questions/*.json`, setting `"rulesetVersion": "be-2028-cvp"`.
2. **Add/Update Vector Visuals**: Place any newly introduced road sign SVGs in `assets/signs/` or traffic diagrams in `assets/diagrams/`.
3. **Update Ruleset Constants & Validator**:
   - Update `Question.defaultRulesetVersion` in `lib/data/models/question.dart` (which automatically updates `AppStrings.activeRulesetVersion`) and review the legal baseline summary in `lib/l10n/app_strings.dart`.
   - Update the expected `q.rulesetVersion` assertion in `test/data/question_bank_validator_test.dart`.
4. **Run the JSON/SVG Validator Gate**:

   ```bash
   flutter test test/data/question_bank_validator_test.dart
   flutter analyze && flutter test
   ```

   The validator test gate automatically checks:
   - Schema integrity, unique IDs, 4 distinct choices (`a`–`d`) in FR, NL, and DE, non-empty trilingual explanations, raw JSON `"de"` completeness, zero duplicate prompts across all 3 languages, balanced `a/b/c/d` keys, runtime choice-slot shuffling across 60 seeds, and `ruleRef` citations on every question.
   - Topic minimums (`>= 30` per topic across all 8 topics, `>= 350` total — currently **372**), regional quotas (`>= 15` each for Brussels, Wallonia, and Flanders with explicit region naming in FR, NL, and DE prompts), and realistic major-infraction ratio (`22%`–`35%`).
   - Existence on disk of every referenced SVG sign/diagram and solvability of the 50-question `ExamGenerator` across 30 deterministic seeds.

---

## Legal Baseline Attribution & Disclaimer

### Legal Sources (`rulesetVersion: be-1975-2026`)

Questions, regional speed rules, sign codes, and article citations (`ruleRef`) are grounded in:

- **Federal Belgian Highway Code**: *Arrêté royal du 1er décembre 1975 portant règlement général sur la police de la circulation routière et de l'usage de la voie publique* (*Code de la route*) / *Koninklijk besluit van 1 december 1975 houdende algemeen reglement op de politie van het wegverkeer en van het gebruik van de openbare weg* (*Wegcode*), as amended through 2023–2026.
- **Regional Traffic Decrees**: Active regional traffic regulations and default city / outside-built-up-area speed limits in **Brussels (30 / 70 km/h)** (*Région de Bruxelles-Capitale / Brussels Hoofdstedelijk Gewest*), **Flanders (50 / 70 km/h)** (*Région flamande / Vlaams Gewest*), and **Wallonia (50 / 90 km/h)** (*Région wallonne / Waals Gewest*).
- **Official Public Portals**: [codedelaroute.be](https://www.codedelaroute.be) (FR) and [wegcode.be](https://www.wegcode.be) (NL), alongside official publications in the *Moniteur belge / Belgisch Staatsblad*.

### Disclaimer

**CodeRoute BE** is an **independent educational study aid** created to help learners practice Belgian road-traffic rules. It is **not** affiliated with, endorsed by, or certified by **GOCA Vlaanderen**, **AUTOSÉCURITÉ / Wallonie (SPW Mobilité et Infrastructures)**, **Bruxelles Mobilité / Brussel Mobiliteit**, **Vlaamse Overheid**, or **SPF Mobilité et Transports / FOD Mobiliteit en Vervoer**. Official examination phrasing, scoring rules, and consolidated legal texts published in the *Moniteur belge / Belgisch Staatsblad* always take precedence.

---

## Support the Project

CodeRoute BE is free and ad-free. If it helped you pass your Belgian Category B theory exam, you can support ongoing maintenance and legal updates here:

- **[Buy Me a Coffee — buymeacoffee.com/matella](https://buymeacoffee.com/matella)**
