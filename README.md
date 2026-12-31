# WordWise

> **Platform:** Android & Web (Flutter, Material 3)  
> **Package ID:** `com.example.wordwise`  
> **Latest Release:** `v1.0.0` — `apk/wordwise-1.0.0.apk`  
> **Status:** Completed

---

## Description

**WordWise** is a modern, offline-first Android mobile application built with Flutter and Material 3 for mastering English vocabulary, commonly confused words, and core grammar rules. Designed for students, exam candidates, and everyday English learners, it turns daily vocabulary building into an engaging habit with crisp definitions, plain-English "In simple words" explanations, usage examples, and memory tips.

The app opens with an animated brand **Splash Screen** and **Welcome** onboarding flow featuring offline-first **email & password authentication** (salted password hashing) plus guest mode. Once inside, learners navigate smoothly across three unified hubs — **Home**, **Explore**, and **Practice** — using a floating pill bottom navigation bar with tactile animations, rounded cards, and full light/dark mode support.

All learning progress (learned words, mastered pairs, favourites, recently studied history, streaks, XP, quiz history, and daily reminders) is stored locally with `SharedPreferences` and can optionally sync to **Supabase** via `supabase/schema.sql`.

---

## Outcome

- **User Impact:** Makes building English vocabulary and eliminating commonly confused word mistakes simple, visual, and enjoyable in just a few minutes a day.
- **Functional Deliverable:** Complete Flutter application with Splash, Welcome/Auth, Home Dashboard, Explore Hub (Vocabulary, Confused Words, Topics), Word Search with A–Z / Z–A sorting, Word Details, Favourite Words, Categories & Grammar, Difficulty Levels, Daily Vocabulary (7-day archive), 3D Flip Flashcards, Multiple-Choice Quiz Arena, Practice Lab (Fill in the Blank, Word–Meaning Matching, Synonym & Antonym Sprint), Audio Pronunciation (Play / Replay TTS), Learning Reminders, User Profile & Achievements, Learning Progress, and Supabase Cloud Sync.
- **Quality & Reliability:** Verified with `flutter analyze` (0 issues), `flutter test` (28/28 unit and widget tests passing), and a compiled release Android APK (`apk/wordwise-1.0.0.apk`).

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3, custom `AppColors` gradients, rounded cards, light & dark themes |
| **Animations** | `FadeSlideIn`, `ScaleTap`, `AnimatedProgressRing`, `AnimatedProgressBar`, 3D Y-axis card flip, `AnimatedSwitcher` |
| **State Management** | `ChangeNotifier` (`WordWiseController`) |
| **Local Storage** | `shared_preferences` (offline-first persistence) |
| **Audio Pronunciation** | `flutter_tts` (normal Play & slower Replay speeds) |
| **Cloud Backend (Optional)** | Supabase / PostgreSQL (`http` PostgREST adapter + `supabase/schema.sql` with RLS) |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` two-commit workflow) |

---

## Key Features

- **Splash, Welcome & Secure Local Auth:** Animated brand splash screen, onboarding welcome page, email/password registration & login with per-user salted hashing, confirm-password validation, and guest mode.
- **Home Dashboard:** Daily Word of the Day hero card, quick search shortcut, animated daily learning goal ring, **Daily Words** carousel, **Recently Studied** row, and 2×2 quick practice shortcuts.
- **Word Search & Filters:** Dedicated search across words, definitions, synonyms, antonyms, and confused pairs with scope chips (`All`, `Words`, `Confused Pairs`, `Saved`) and alphabetical sorting (`A → Z`, `Z → A`).
- **Rich Word Details & Audio:** Formal meaning, beginner-friendly **In simple words** definition, highlighted context sentence, synonyms/antonyms, memory tip, and **Play / Replay** TTS pronunciation.
- **Confused Words & Grammar:** Side-by-side cards for 10 commonly confused pairs (*affect vs. effect*, *principal vs. principle*, etc.) with memory tricks and quick checks, plus 8 essential grammar rules.
- **3D Flashcards, Quizzes & Practice Lab:** Interactive swipeable 3D flip flashcards, 4-mode multiple-choice Quiz Arena (Mixed, Vocabulary, Confused Words, Grammar) with answer review, and Practice Lab (Fill in the Blank, Word–Meaning Matching, Synonym & Antonym Sprint).
- **Progress, Profile, Reminders & Cloud Sync:** Overall learning progress ring, quiz score stats (Quizzes, Best Score, Avg Score), editable user profile with 6 achievement badges, daily learning reminders with time picker & weekday chips, and optional Supabase cloud sync.

---

## Project Structure

```text
.
├── Source-Code/            # Flutter application
│   ├── android/            # Android Gradle & Manifest (com.example.wordwise)
│   ├── web/                # Web configuration
│   ├── lib/
│   │   ├── core/           # Constants & Supabase CloudConfig
│   │   ├── data/           # Curated offline vocab, confused pairs & grammar datasets
│   │   ├── models/         # VocabWord, ConfusedPair, GrammarRule, Quiz, Profile, Progress, Reminder
│   │   ├── providers/      # WordWiseController (ChangeNotifier)
│   │   ├── routes/         # AppRoutes tab indices
│   │   ├── screens/        # All 15 screens (Home, Explore, PracticeHub, Quiz, Flashcards, etc.)
│   │   ├── services/       # AuthService, StorageService, QuizGenerator, PronunciationService, CloudSyncService
│   │   ├── theme/          # Material 3 AppTheme & AppColors gradients
│   │   ├── utils/          # Date, greeting, and level title utilities
│   │   └── widgets/        # FloatingNavBar, WordCard, ConfusedPairCard, PronunciationBar, animated widgets
│   └── test/               # 28 unit & widget tests
├── supabase/
│   └── schema.sql          # Optional PostgreSQL + RLS schema for Supabase sync
├── apk/                    # Compiled release APK (wordwise-1.0.0.apk)
├── assets/screenshots/     # Development screenshots
├── CHANGELOG.md            # Two-commit progression log
├── IMPLEMENTATION_PLAN.md  # Architecture & milestones
└── README.md               # Project overview & setup guide
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (latest stable)
- Android SDK & JDK 17 (for Android builds)
- Git

### Run Locally
```bash
cd Source-Code
flutter pub get
flutter run
```

### Connect Optional Supabase Backend
1. Run [`supabase/schema.sql`](supabase/schema.sql) in your Supabase SQL Editor.
2. Run with `--dart-define`:
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy `Source-Code/build/app/outputs/flutter-apk/app-release.apk` to `apk/wordwise-1.0.0.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | PASS — No issues found |
| Unit & Widget Tests | `flutter test` | PASS — 28/28 tests passed |
| Release APK Build | `flutter build apk --release` | Built to `apk/wordwise-1.0.0.apk` |

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
