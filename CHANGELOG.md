# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [b8b543f] - 2026-12-31 13:22:30 IST

- **Progression**: `5836dab` --> `6095e29` --> `b8b543f`
- **Old Commit Hash**: `5836dab`
- **New Commit Hash**: `b8b543f`
- **Timestamp (IST)**: `2026-12-31 13:22:30 IST`
- **Commit Message**: `docs(readme): finalize WordWise documentation and release APK details`

### Progression Summary
Replaced the template `README.md` with complete **WordWise** documentation covering features, Material 3 UI, authentication, Supabase setup, project structure, and verification results.
Verified the final application with `flutter analyze` (0 issues) and `flutter test` (28/28 unit and widget tests passing).
Compiled the release Android APK via `flutter build apk --release` and copied it to `apk/wordwise-1.0.0.apk` (51.4 MB / 53,848,595 bytes).
The `.apk` binary remains untracked outside Git history per repository guidelines.

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session logs recorded on `2026-12-31` (`10-43-54`, `11-00-01`, `12-00-32`, `13-00-54`).
The earlier log (`2026-12-31__10-43-54.log`, 369 bytes) captures the initial WordWise prompts and UI direction.
This final commit documents the completed WordWise application and its release APK output.
No raw keylogger log files or `.apk` binaries were staged or committed.

---

## [5836dab] - 2026-12-31 12:56:40 IST

- **Progression**: `c92a7d1` --> `c51cbd5` --> `5836dab`
- **Old Commit Hash**: `c92a7d1`
- **New Commit Hash**: `5836dab`
- **Timestamp (IST)**: `2026-12-31 12:56:40 IST`
- **Commit Message**: `feat(nav): streamline bottom navigation to Home, Explore, and Practice hubs`

### Progression Summary
Streamlined `FloatingNavBar` and `AppRoutes` from 5 tabs to 3 focused tabs: **Home**, **Explore**, and **Practice**.
Created `ExploreScreen` (segmented switcher for **Words**, **Confused**, and **Topics** linking to Word Search, Daily Vocabulary, Categories & Grammar, Difficulty Levels, and Favourite Words).
Created `PracticeHubScreen` (segmented switcher for **Quiz**, **Lab**, and **Progress**, plus a **3D Flashcards** shortcut button) and made `_FillInBlankActivity` scrollable to avoid overflow inside the hub.
Updated all widget tests for the new 3-tab structure; verified with `flutter analyze` (0 issues) and `flutter test` (all 28 tests passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 23 request for bottom navigation with Home, Explore, and Practice.
No raw keylogger log files were staged or committed.

---

## [c92a7d1] - 2026-12-31 12:51:45 IST

- **Progression**: `052c95f` --> `c67d7a4` --> `c92a7d1`
- **Old Commit Hash**: `052c95f`
- **New Commit Hash**: `c92a7d1`
- **Timestamp (IST)**: `2026-12-31 12:51:45 IST`
- **Commit Message**: `feat(profile): add user profile screen with stats, achievements, and editable username`

### Progression Summary
Added `updateProfileName(String name)` to `WordWiseController` so users can edit and persist their display name locally.
Created `ProfileScreen` featuring a gradient avatar hero header, editable username dialog (`_EditUsernameDialog`), email/guest badge, 6-stat learning overview, 6 unlockable achievement badges, and account shortcuts (**Favourite Words**, **Learning Reminders**, **Cloud Database & Sync**, **Log out**).
Wired `ProfileScreen` into `HomeScreen`'s header avatar button and `ProgressScreen`'s account card.
Added a widget test verifying username, email, learning statistics, and username editing; verified with `flutter analyze` (0 issues) and `flutter test` (28/28 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 22 request for a user profile displaying username, email, learning statistics, and more.
No raw keylogger log files were staged or committed.

---

## [052c95f] - 2026-12-31 12:48:15 IST

- **Progression**: `017e80f` --> `3d43be0` --> `052c95f`
- **Old Commit Hash**: `017e80f`
- **New Commit Hash**: `052c95f`
- **Timestamp (IST)**: `2026-12-31 12:48:15 IST`
- **Commit Message**: `feat(cloud): add Supabase schema, cloud sync service, and offline-first fallback`

### Progression Summary
Added `http` (`^1.7.0`), `CloudConfig` (reading `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `--dart-define`), and `supabase/schema.sql` with RLS policies for `profiles`, `user_progress`, `quiz_results`, and `learning_reminders`.
Built `CloudSyncService` with an abstract `CloudBackend` adapter, `SupabaseCloudBackend` PostgREST client, and safe offline-first fallback when credentials are not configured.
Created `CloudSyncScreen` showing connection status, synced tables, **Sync now** button, and setup instructions, and wired it into `WordWiseController` and `ProgressScreen`.
Added unit and widget tests (`cloud_sync_service_test.dart`, `widget_test.dart`); verified with `flutter analyze` (0 issues) and `flutter test` (all 27 tests passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 21 request for cloud database integration (Supabase) with offline-first support.
No raw keylogger log files were staged or committed.

---

## [017e80f] - 2026-12-31 12:37:35 IST

- **Progression**: `e451107` --> `52d1508` --> `017e80f`
- **Old Commit Hash**: `e451107`
- **New Commit Hash**: `017e80f`
- **Timestamp (IST)**: `2026-12-31 12:37:35 IST`
- **Commit Message**: `feat(reminders): add daily learning reminders screen with time picker and weekday schedule`

### Progression Summary
Added `LearningReminder` model and `SharedPreferences` persistence in `AppConstants`, `StorageService`, and `WordWiseController`.
Created `RemindersScreen` with a dynamic status banner, enable/disable toggle, native time picker, **Mon–Sun** weekday chips, quick presets (**Every day**, **Weekdays**, **Weekends**), and a save confirmation SnackBar.
Wired **Learning Reminders** into `HomeScreen`'s header bell icon and `ProgressScreen`'s Preferences section.
Added a widget test verifying toggling, weekday preset selection, and saving; verified with `flutter analyze` (0 issues) and `flutter test` (24/24 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 20 request for daily learning reminders.
No raw keylogger log files were staged or committed.

---

## [e451107] - 2026-12-31 12:24:50 IST

- **Progression**: `dc17d29` --> `9e77b4e` --> `e451107`
- **Old Commit Hash**: `dc17d29`
- **New Commit Hash**: `e451107`
- **Timestamp (IST)**: `2026-12-31 12:24:50 IST`
- **Commit Message**: `feat(search): add alphabetical A-Z and Z-A sort filters`

### Progression Summary
Added **`Default`**, **`A → Z`**, and **`Z → A`** alphabetical sort filter chips to `WordSearchScreen`, sorting both vocabulary word matches and confused pair matches.
Added a cycling **`Sort A–Z` / `A → Z` / `Z → A`** filter chip to `VocabularyScreen` for alphabetical browsing.
Selecting an alphabetical order in `WordSearchScreen` with an empty query now displays the full sorted catalog immediately.
Added a widget test verifying `A → Z` and `Z → A` ordering; verified with `flutter analyze` (0 issues) and `flutter test` (23/23 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 19 request for alphabetical search filters.
No raw keylogger log files were staged or committed.

---

## [dc17d29] - 2026-12-31 12:20:15 IST

- **Progression**: `a68c5fe` --> `10117e4` --> `dc17d29`
- **Old Commit Hash**: `a68c5fe`
- **New Commit Hash**: `dc17d29`
- **Timestamp (IST)**: `2026-12-31 12:20:15 IST`
- **Commit Message**: `feat(levels): add Beginner, Intermediate, and Advanced difficulty learning paths`

### Progression Summary
Added `wordsForDifficulty()`, `learnedCountForDifficulty()`, and `difficultyMastery()` helpers to `WordWiseController`.
Created `DifficultyLevelsScreen` with gradient cards for **Beginner** (Teal), **Intermediate** (Indigo), and **Advanced** (Amber) featuring learned counts, animated mastery bars, in-card Flashcards buttons, and tap-to-browse filtered word lists.
Wired **Difficulty Levels** shortcuts into `HomeScreen` and `VocabularyScreen`.
Added a widget test verifying all three levels and opening `Beginner Level`; verified with `flutter analyze` (0 issues) and `flutter test test/widget_test.dart` (16/16 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 18 request for Beginner, Intermediate, and Advanced learning levels.
No raw keylogger log files were staged or committed.

---

## [a68c5fe] - 2026-12-31 12:13:45 IST

- **Progression**: `bb325d6` --> `d42105f` --> `a68c5fe`
- **Old Commit Hash**: `bb325d6`
- **New Commit Hash**: `a68c5fe`
- **Timestamp (IST)**: `2026-12-31 12:13:45 IST`
- **Commit Message**: `feat(audio): add TTS pronunciation service with Play and Replay controls`

### Progression Summary
Added `flutter_tts` (`^4.2.5`) and created `PronunciationService` supporting normal-speed `speak()`, slower `replay()`, `stop()`, speaking-state notifications, and safe fallback in tests.
Built the reusable `PronunciationBar` widget with **Play** and **Replay** buttons and animated equalizer feedback for both light and gradient hero surfaces.
Integrated audio pronunciation into `WordDetailScreen`, `DailyVocabularyScreen`, `FlashcardsScreen` (with overflow-safe centered scrolling), and `WordCard`.
Added a widget test verifying Play and Replay buttons on `WordDetailScreen`; verified with `flutter analyze` (0 issues) and `flutter test` (21/21 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 16 request for audio pronunciation with Play and Replay buttons.
No raw keylogger log files were staged or committed.

---

## [bb325d6] - 2026-12-31 12:07:00 IST

- **Progression**: `5e17865` --> `afda13a` --> `bb325d6`
- **Old Commit Hash**: `5e17865`
- **New Commit Hash**: `bb325d6`
- **Timestamp (IST)**: `2026-12-31 12:07:00 IST`
- **Commit Message**: `feat(progress): add overall learning ring, word breakdown, and quiz score stats`

### Progression Summary
Added `totalQuizzesTaken`, `bestQuizPercentage`, `totalQuizCorrect`, and `totalQuizQuestions` summary getters to `UserProgress`.
Upgraded `ProgressScreen` with an **Overall Learning Progress** card featuring an animated mastery ring and **Total Words / Learned / Remaining** pills.
Added a **Quiz scores & history** summary row displaying **Quizzes**, **Best Score**, and **Avg Score** above recent quiz results.
Added a widget test verifying total words, learned breakdown, and quiz score stats; verified with `flutter analyze` (0 issues) and `flutter test` (20/20 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 15 request to display learning progress including total words, learned count, and quiz scores.
No raw keylogger log files were staged or committed.

---

## [5e17865] - 2026-12-31 12:03:00 IST

- **Progression**: `24dfb54` --> `2f01eac` --> `5e17865`
- **Old Commit Hash**: `24dfb54`
- **New Commit Hash**: `5e17865`
- **Timestamp (IST)**: `2026-12-31 12:03:00 IST`
- **Commit Message**: `feat(practice): add fill-in-the-blank, word matching, and synonym sprint activities`

### Progression Summary
Created `PracticeScreen` with three hands-on practice activities: **Fill in the Blank**, **Word–Meaning Matching**, and **Synonym & Antonym Sprint**, each with animated progress bars and completion summaries.
Built the 2-column matching board pairing 5 vocabulary words with shuffled definitions, and the 6-sentence fill-in-the-blank drill with simple-meaning hints.
Wired **Practice Lab** shortcuts into `HomeScreen` and `QuizScreen` for quick access.
Added a widget test covering Practice Lab navigation and activities; verified with `flutter analyze` (0 issues) and `flutter test` (19/19 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 14 request for interactive practice activities (fill in the blank, matching, and more).
No raw keylogger log files were staged or committed.

---

## [24dfb54] - 2026-12-31 11:57:00 IST

- **Progression**: `8792986` --> `2d13c14` --> `24dfb54`
- **Old Commit Hash**: `8792986`
- **New Commit Hash**: `24dfb54`
- **Timestamp (IST)**: `2026-12-31 11:57:00 IST`
- **Commit Message**: `feat(daily): add daily vocabulary screen with date rotation and 7-day archive`

### Progression Summary
Added `wordForDate(DateTime)` and `pastDailyWords({int days = 7})` to `WordWiseController` so each calendar day deterministically rotates to a new English vocabulary word.
Built `DailyVocabularyScreen` featuring today's date-badged word hero card, formal meaning, example sentence, "In simple words" & memory tip card, and a 7-day archive.
Wired `DailyVocabularyScreen` into `HomeScreen`'s Word of the Day hero card with a **7-day archive →** action.
Added a widget test verifying daily date rotation, meaning display, and the 7-day archive; verified with `flutter analyze` (0 issues) and `flutter test` (18/18 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 13 request for a daily vocabulary feature showing one new English word every day with its meaning.
No raw keylogger log files were staged or committed.

---

## [8792986] - 2026-12-31 11:52:00 IST

- **Progression**: `47e1900` --> `913163e` --> `8792986`
- **Old Commit Hash**: `47e1900`
- **New Commit Hash**: `8792986`
- **Timestamp (IST)**: `2026-12-31 11:52:00 IST`
- **Commit Message**: `feat(flashcards): add interactive swipe, flip controls, and session review summary`

### Progression Summary
Upgraded `FlashcardsScreen` with horizontal swipe gestures (swipe left to advance/master, swipe right to go back), explicit Previous/Flip/Next controls, and an in-deck bookmark button.
Added **Simple:** definitions to the flashcard back alongside formal definition, example, memory tip, and synonyms.
Implemented **Still learning** vs. **Got it!** session tracking with an end-of-deck `Session Complete` summary ring and a **Review flagged card(s)** mode.
Added a widget test for interactive flashcards; verified with `flutter analyze` (0 issues) and `flutter test` (17/17 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's interactive flashcard learning request with forward/back controls, flipping, and session review.
No raw keylogger log files were staged or committed.

---

## [47e1900] - 2026-12-31 11:48:00 IST

- **Progression**: `9f26beb` --> `3f9a4f2` --> `47e1900`
- **Old Commit Hash**: `9f26beb`
- **New Commit Hash**: `47e1900`
- **Timestamp (IST)**: `2026-12-31 11:48:00 IST`
- **Commit Message**: `feat(quiz): add grammar MCQs, question count picker, and answer review`

### Progression Summary
Added `QuizMode.grammar` and `QuizQuestionType.grammarRule` to `QuizGenerator`, generating 4-option multiple-choice grammar questions from `kGrammarRules` and including them in `QuizMode.mixed`.
Upgraded `QuizScreen` with a question-count selector (`5 Qs`, `8 Qs`, `12 Qs`), a **Grammar Essentials** mode card, A/B/C/D option badges, and a live score pill.
Added a full **Answer review** list on the quiz summary screen showing each question, selected answer, correct answer, and explanation.
Added unit and widget tests for grammar MCQs and end-to-end quiz flow; verified with `flutter analyze` (0 issues) and `flutter test` (16/16 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 11 request for a multiple-choice quiz system.
No raw keylogger log files were staged or committed.

---

## [9f26beb] - 2026-12-31 11:44:15 IST

- **Progression**: `5e045a2` --> `e5faa9c` --> `9f26beb`
- **Old Commit Hash**: `5e045a2`
- **New Commit Hash**: `9f26beb`
- **Timestamp (IST)**: `2026-12-31 11:44:15 IST`
- **Commit Message**: `feat(learning): add vocabulary categories, grammar essentials, and simple definitions`

### Progression Summary
Added `GrammarRule` model and `kGrammarRules` dataset covering 8 core English grammar topics with plain-English rules, correct/incorrect examples, and quick tips.
Built `CategoriesScreen` with a segmented **Vocabulary / Grammar** switcher, topic mastery cards, tap-to-browse category word lists, and scannable grammar cards.
Added inline `Simple:` definition callouts to `WordCard` and wired **Categories & Grammar** shortcuts into `HomeScreen` and `VocabularyScreen`.
Added a widget test covering simple definitions, vocabulary categories, and grammar rules; verified with `flutter analyze` (0 issues) and `flutter test` (14/14 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 10 request for vocabulary categories, grammar essentials, and simple definitions.
No raw keylogger log files were staged or committed.

---

## [5e045a2] - 2026-12-31 11:37:00 IST

- **Progression**: `e3e65ce` --> `a6064de` --> `5e045a2`
- **Old Commit Hash**: `e3e65ce`
- **New Commit Hash**: `5e045a2`
- **Timestamp (IST)**: `2026-12-31 11:37:00 IST`
- **Commit Message**: `feat(favourites): add favourite words screen, study deck shortcut, and navigation links`

### Progression Summary
Added `FavouritesScreen` with an amber gradient summary banner, segmented **Words / Pairs** view, empty states, and SnackBar removal feedback.
Added a **Study** button on `FavouritesScreen` that launches `FlashcardsScreen` with the user's saved words, plus tap-to-open `WordDetailScreen`.
Wired `FavouritesScreen` shortcuts into `HomeScreen` (Quick Practice Favourites card), `VocabularyScreen` (header bookmark button), and `ProgressScreen`.
Added a widget test verifying saved words appear in `FavouritesScreen`; verified with `flutter analyze` (0 issues) and `flutter test` (13/13 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 9 request to save and manage favourite words.
No raw keylogger log files were staged or committed.

---

## [e3e65ce] - 2026-12-31 11:32:30 IST

- **Progression**: `3faa165` --> `f8c7802` --> `e3e65ce`
- **Old Commit Hash**: `3faa165`
- **New Commit Hash**: `e3e65ce`
- **Timestamp (IST)**: `2026-12-31 11:32:30 IST`
- **Commit Message**: `feat(words): add rich word detail screen with simple definitions and context`

### Progression Summary
Added `simpleMeaning` to `VocabWord` to provide beginner-friendly explanations alongside formal definitions.
Created `WordDetailScreen` with a gradient hero header, meaning and "In simple words" card, highlighted usage example, synonyms/antonyms chips, memory tip card, Previous/Next word navigation, and a sticky mark-learned button.
Wired `WordDetailScreen` into `HomeScreen`, `VocabularyScreen`, and `WordSearchScreen`, using a post-frame callback for `markWordViewed` to keep builds clean.
Added a widget test verifying `WordDetailScreen` sections and verified with `flutter analyze` (0 issues) and `flutter test` (12/12 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 8 request to display word meanings, simple definitions, examples, and related details.
No raw keylogger log files were staged or committed.

---

## [3faa165] - 2026-12-31 11:26:00 IST

- **Progression**: `fbc5c41` --> `9cccf97` --> `3faa165`
- **Old Commit Hash**: `fbc5c41`
- **New Commit Hash**: `3faa165`
- **Timestamp (IST)**: `2026-12-31 11:26:00 IST`
- **Commit Message**: `feat(search): add dedicated word search page with scope filters and shortcuts`

### Progression Summary
Added `WordSearchScreen` with an auto-focused rounded search bar, scope filter chips (`All`, `Words`, `Confused Pairs`, `Saved`), recent searches, and popular lookups.
Enabled live combined searching across vocabulary words (name, definition, category, synonyms, antonyms) and confused word pairs (title, category, meanings, memory tricks).
Added quick Word Search shortcuts on both `HomeScreen` and `VocabularyScreen`, plus full word detail sheets that update **Recently Studied**.
Added a widget test for Word Search; verified with `flutter analyze` (0 issues) and `flutter test` (11/11 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was recorded after `10:46:35`, so it reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 7 request for a dedicated word search page.
No raw keylogger log files were staged or committed.

---

## [fbc5c41] - 2026-12-31 11:23:30 IST

- **Progression**: `8838175` --> `79cd57d` --> `fbc5c41`
- **Old Commit Hash**: `8838175`
- **New Commit Hash**: `fbc5c41`
- **Timestamp (IST)**: `2026-12-31 11:23:30 IST`
- **Commit Message**: `feat(home): add daily words carousel, recently studied tracking, and quick practice grid`

### Progression Summary
Added persisted `recentlyStudiedWordIds` tracking in `UserProgress`, `StorageService`, and `WordWiseController`, along with a deterministic 5-word `dailyWords` list.
Upgraded `HomeScreen` with a horizontal **Daily Words** carousel, quick word detail bottom sheet, **Recently Studied** horizontal row, and a 2×2 **Quick Practice** grid (Flashcards, Quiz, Confused Pairs, Saved Words).
Wired `markWordViewed` into `VocabularyScreen` and `HomeScreen` so viewed and learned words automatically appear under **Recently Studied**.
Added a widget test verifying `Daily words` and `Recently studied`; verified with `flutter analyze` (0 issues) and `flutter test test/widget_test.dart` (5/5 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was generated after `10:46:35`, so it reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 6 request for an upgraded Home Dashboard with daily words, recently studied items, and quick actions.
No raw keylogger log files were staged or committed.

---

## [8838175] - 2026-12-31 11:09:30 IST

- **Progression**: `2853adc` --> `b8d058b` --> `8838175`
- **Old Commit Hash**: `2853adc`
- **New Commit Hash**: `8838175`
- **Timestamp (IST)**: `2026-12-31 11:09:30 IST`
- **Commit Message**: `feat(auth): implement email and password registration and login service`

### Progression Summary
Added `AuthService` with offline-first account registration and login backed by `SharedPreferences`, using per-user random salts and multi-round salted password hashes.
Enforced duplicate email rejection on registration and verified email existence and password match on login with clear user-friendly errors.
Updated `WelcomeScreen`'s modal bottom sheet with **Log In / Register** switch, confirm-password validation, and an inline authentication error banner.
Added `auth_service_test.dart` and expanded `widget_test.dart`; verified with `flutter analyze` (0 issues) and `flutter test` (9/9 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer log file was recorded after `10:46:35`, so it still captures the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 5 request for email and password login and registration authentication.
No raw keylogger log files were staged or committed.

---

## [2853adc] - 2026-12-31 11:07:00 IST

- **Progression**: `71b3ecf` --> `e2fcc53` --> `2853adc`
- **Old Commit Hash**: `71b3ecf`
- **New Commit Hash**: `2853adc`
- **Timestamp (IST)**: `2026-12-31 11:07:00 IST`
- **Commit Message**: `feat(auth): add welcome screen, login bottom sheet, and local user session`

### Progression Summary
Added `UserProfile` model and offline-first local session persistence (`signIn`, `continueAsGuest`, `signOut`) in `StorageService` and `WordWiseController`.
Created `WelcomeScreen` with hero card, feature highlights, guest mode, and a working Log In / Sign Up modal bottom sheet with form validation and password visibility toggle.
Wired the startup flow (`SplashScreen` → `WelcomeScreen` → 5-tab shell) in `app.dart`, personalized Home greetings, and added a Profile / Log out card in `ProgressScreen`.
Added widget tests for Splash → Welcome transition and Login bottom sheet validation/sign-in; verified with `flutter analyze` (0 issues) and `flutter test` (7/7 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
No newer keylogger log was generated after `10:46:35`, so it still reflects the earlier Prompt 1 and Prompt 2 entries.
This commit implements the user's Prompt 4 request for a working welcome screen, login bottom sheet, and local auth structure.
No raw keylogger log files were staged or committed.

---

## [71b3ecf] - 2026-12-31 11:03:00 IST

- **Progression**: `4366623` --> `46f7dab` --> `71b3ecf`
- **Old Commit Hash**: `4366623`
- **New Commit Hash**: `71b3ecf`
- **Timestamp (IST)**: `2026-12-31 11:03:00 IST`
- **Commit Message**: `feat(splash): add animated splash screen with custom WordWise logo`

### Progression Summary
Added the reusable `WordWiseLogo` brand emblem with an open-book icon, golden spark badge, and soft glow shadow supporting both gradient and inverted modes.
Created the animated `SplashScreen` with sequenced logo scale-in, wordmark slide-up, tagline fade-in, feature pills, ambient glow orbs, loading bar, and tap-to-skip support.
Wired `SplashScreen` into `WordWiseApp` with a smooth `AnimatedSwitcher` transition and reused `WordWiseLogo` in the Home screen header.
Added a splash screen widget test and verified with `flutter analyze` (0 issues) and `flutter test` (6/6 passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the newest log file in `setup/keylogger/Windows/logs/`.
No newer keylogger session file was written after `10:46:35`, so it reflects the earlier Prompt 1 and Prompt 2 setup/UI requests.
This commit implements the user's Prompt 3 request for a splash screen with a custom WordWise logo page and animated startup flow.
No raw keylogger log files were staged or committed.

---

## [4366623] - 2026-12-31 11:00:00 IST

- **Progression**: `0825109` --> `31ccf02` --> `4366623`
- **Old Commit Hash**: `0825109`
- **New Commit Hash**: `4366623`
- **Timestamp (IST)**: `2026-12-31 11:00:00 IST`
- **Commit Message**: `feat(ui): add modern color theme, rounded cards, animations, and floating nav bar`

### Progression Summary
Added the `AppColors` gradient token system and upgraded `AppTheme` with generous 24–30px rounded surfaces, tinted shadows, and polished light/dark themes.
Created reusable motion widgets (`FadeSlideIn`, `ScaleTap`, `AnimatedProgressRing`, `AnimatedProgressBar`) and the floating pill `FloatingNavBar` with animated tab transitions.
Upgraded Flashcards with a 3D Y-axis flip animation and refreshed Home, Quiz, Progress, Vocabulary, and Confused Words screens with cohesive rounded cards and smooth transitions.
Verified with `flutter analyze` (0 issues) and `flutter test` (5/5 tests passing).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) remains the latest log file in `setup/keylogger/Windows/logs/`.
It records the user's Prompt 2 request for a beautiful, modern UI with attractive colors, rounded cards, smooth animations, and easy navigation.
The staged changes directly implement those visual, motion, and navigation upgrades across 12 Dart files in `Source-Code/lib/`.
No raw keylogger log files were staged or committed.

---

## [0825109] - 2026-12-31 10:56:00 IST

- **Progression**: `a95a8d8` --> `0825109`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `0825109`
- **Timestamp (IST)**: `2026-12-31 10:56:00 IST`
- **Commit Message**: `feat(setup): initialize WordWise Flutter project structure and core screens`

### Progression Summary
Reconfigured the template from `rainwater_calculator` to **WordWise** (`com.example.wordwise`) across Android, web, and `pubspec.yaml`.
Added the complete modular Flutter architecture under `Source-Code/lib/` including models, curated offline datasets (24 words, 10 confused pairs), `StorageService`, `QuizGenerator`, and `WordWiseController`.
Implemented all six screens (Home, Vocabulary, Flashcards, Confused Words, Quiz, Progress), reusable widgets, and unit/widget tests (5/5 passing, 0 analyzer issues).
Added `IMPLEMENTATION_PLAN.md` at the repository root documenting the architecture and offline-first approach.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__10-43-54.log` (369 bytes) captures this session in VS Code.
It records typing the initial request to create the modern Android mobile app **WordWise** for learning English vocabulary and commonly confused words with a complete project structure.
It also captures follow-up confirmation (`YES AND`) and the prompt requesting a modern UI with attractive colors, rounded cards, smooth animations, and easy navigation.
Browser activity for network sign-in and connectivity checks was also logged; no raw log file was committed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
