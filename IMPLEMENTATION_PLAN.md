# WordWise — Implementation Plan & Project Structure

## Goal
Build **WordWise**, a modern offline-first Android mobile application (Flutter + Material 3) for learning high-value English vocabulary and commonly confused word pairs (e.g., *affect vs. effect*, *principal vs. principle*).

## Screens & Bottom Navigation
1. **Home (`HomeScreen`)** — Daily Word of the Day hero card, daily learning goal ring, streak & XP stats, quick actions (Flashcards & Quiz), and confused pair spotlight.
2. **Words (`VocabularyScreen`)** — Searchable and filterable vocabulary browser (by difficulty, category, saved status) with full Word Detail bottom sheet and mark-learned/bookmark actions.
3. **Confused (`ConfusedWordsScreen`)** — Side-by-side comparison cards for commonly confused word pairs with memory tricks, inline Quick Check sentence practice, bookmark, and mastery tracking.
4. **Quiz (`QuizScreen`)** — 3 modes (*Mixed Challenge*, *Vocabulary Drill*, *Confused Words Check*), instant feedback with explanations, XP rewards, and summary screen.
5. **Progress (`ProgressScreen`)** — Level & XP progress bar, streak, average quiz accuracy, category mastery bars, recent quiz history, daily goal slider, theme mode toggle (System / Light / Dark), and progress reset.
6. **Flashcards (`FlashcardsScreen`)** — Modal study deck pushed from Home or Vocabulary with tap-to-flip cards, shuffle, and instant mark-learned flow.

## Project Structure (`Source-Code/lib/`)
```text
lib/
├── main.dart
├── app.dart
├── core/
│   └── constants.dart
├── data/
│   ├── vocab_data.dart
│   └── confused_data.dart
├── models/
│   ├── vocab_word.dart
│   ├── confused_pair.dart
│   ├── quiz_question.dart
│   └── user_progress.dart
├── providers/
│   └── wordwise_controller.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── home_screen.dart
│   ├── vocabulary_screen.dart
│   ├── flashcards_screen.dart
│   ├── confused_words_screen.dart
│   ├── quiz_screen.dart
│   └── progress_screen.dart
├── services/
│   ├── storage_service.dart
│   └── quiz_generator.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   └── text_utils.dart
└── widgets/
    ├── word_card.dart
    ├── confused_pair_card.dart
    ├── stat_tile.dart
    └── empty_state.dart
```

## Persistence & Offline Support
- Offline-first using `shared_preferences` (`StorageService`) to persist learned words, mastered pairs, bookmarks, daily goal, streak, XP, quiz history, and theme preference.
- Curated English vocabulary (24 words) and commonly confused pairs (10 pairs) bundled locally in `lib/data/`.

## Verification
- `flutter pub get`
- `flutter analyze`
- `flutter test`
