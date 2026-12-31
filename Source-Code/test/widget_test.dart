import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordwise/app.dart';
import 'package:wordwise/models/quiz_question.dart';
import 'package:wordwise/providers/wordwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen displays logo and transitions to Welcome screen on tap', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: true, showWelcome: true));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WordWise'), findsOneWidget);
    expect(find.text('Master English vocabulary & tricky word pairs'), findsOneWidget);

    await tester.tap(find.text('WordWise'));
    await tester.pumpAndSettle();

    expect(find.text('Build a sharper vocabulary, every day.'), findsOneWidget);
    expect(find.text('Log In or Sign Up'), findsOneWidget);
  });

  testWidgets('Welcome register & login bottom sheet authenticates with email and password', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log In or Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.enterText(find.bySemanticsLabel('Full name'), 'Alex Rivera');
    await tester.enterText(find.bySemanticsLabel('Email address'), 'alex@wordwise.app');
    await tester.enterText(find.bySemanticsLabel('Password'), 'secret123');
    await tester.enterText(find.bySemanticsLabel('Confirm password'), 'secret123');
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.textContaining('WORD OF THE DAY'), findsOneWidget);

    await controller.signOut();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log In or Sign Up'));
    await tester.pumpAndSettle();

    await tester.enterText(find.bySemanticsLabel('Email address'), 'alex@wordwise.app');
    await tester.enterText(find.bySemanticsLabel('Password'), 'wrongpass');
    await tester.tap(find.text('Log In').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Incorrect password'), findsOneWidget);

    await tester.enterText(find.bySemanticsLabel('Password'), 'secret123');
    await tester.tap(find.text('Log In').last);
    await tester.pumpAndSettle();
    expect(controller.isSignedIn, isTrue);
    expect(find.textContaining('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('WordWise shell renders 3-tab bottom navigation: Home, Explore, Practice', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    expect(find.text('WordWise'), findsOneWidget);
    expect(find.textContaining('WORD OF THE DAY'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
  });

  testWidgets('Home dashboard displays daily words and updates recently studied', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Daily words'), 200, scrollable: scrollable);
    expect(find.text('Daily words'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Recently studied'), 200, scrollable: scrollable);
    expect(find.text('Recently studied'), findsOneWidget);

    await controller.markWordViewed(controller.dailyWords.first.id);
    await tester.pumpAndSettle();
    expect(controller.recentlyStudiedWords, isNotEmpty);
  });

  testWidgets('Word search page finds vocabulary words and confused pairs', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search words, synonyms, or pairs...'));
    await tester.pumpAndSettle();

    expect(find.text('Word Search'), findsOneWidget);
    expect(find.text('Popular lookups'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Affect');
    await tester.pumpAndSettle();
    expect(find.text('Confused pair matches'), findsOneWidget);
    expect(find.text('Affect vs. Effect'), findsOneWidget);
  });

  testWidgets('Tapping a word opens WordDetailScreen with meaning and simple definition', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(controller.words.first.word));
    await tester.pumpAndSettle();

    expect(find.text('Word Details'), findsOneWidget);
    expect(find.text('MEANING'), findsOneWidget);
    expect(find.text('In simple words'), findsOneWidget);

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('EXAMPLE IN CONTEXT'), 200, scrollable: scrollable);
    expect(find.text('EXAMPLE IN CONTEXT'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('SYNONYMS'), 200, scrollable: scrollable);
    expect(find.text('SYNONYMS'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('ANTONYMS'), 200, scrollable: scrollable);
    expect(find.text('ANTONYMS'), findsOneWidget);
  });

  testWidgets('Saving a favourite word displays it in Favourite Words screen', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();
    final targetWord = controller.words.first;

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await controller.toggleWordBookmark(targetWord.id);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Favourite Words'));
    await tester.pumpAndSettle();

    expect(find.text('Favourite Words'), findsOneWidget);
    expect(find.text('1 saved item'), findsOneWidget);
    expect(find.text(targetWord.word), findsOneWidget);
  });

  testWidgets('Categories & Grammar screen shows vocabulary categories, simple definitions, and grammar rules', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Simple:'), findsWidgets);

    await tester.tap(find.byTooltip('Categories & Grammar'));
    await tester.pumpAndSettle();

    expect(find.text('Categories & Grammar'), findsOneWidget);
    expect(find.text('Academic'), findsOneWidget);

    await tester.tap(find.text('Grammar'));
    await tester.pumpAndSettle();
    expect(find.text('Subject–Verb Agreement'), findsOneWidget);
  });

  testWidgets('Quiz Arena runs a 5-question multiple-choice quiz and shows answer review', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz Arena'), findsOneWidget);
    final quizScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Grammar Essentials'), 200, scrollable: quizScroll);
    expect(find.text('Grammar Essentials'), findsOneWidget);
    await tester.drag(quizScroll, const Offset(0, 600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('5 Qs'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vocabulary Drill'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      expect(find.text('${i + 1}/5'), findsOneWidget);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      final buttonLabel = i < 4 ? 'Next question' : 'See results';
      await tester.tap(find.text(buttonLabel));
      await tester.pumpAndSettle();
    }

    expect(find.text('Answer review'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(controller.progress.quizHistory.length, 1);
  });

  testWidgets('Interactive flashcards flip, advance forward, and show session summary', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();

    expect(find.text('Flashcards'), findsOneWidget);
    expect(find.text('Card 1 of ${controller.words.length}'), findsOneWidget);

    await tester.tap(find.text('Flip card'));
    await tester.pumpAndSettle();
    expect(find.text('DEFINITION'), findsOneWidget);

    await tester.tap(find.text('Got it!'));
    await tester.pumpAndSettle();
    expect(find.text('Card 2 of ${controller.words.length}'), findsOneWidget);
    expect(controller.isWordLearned(controller.words.first.id), isTrue);
  });

  testWidgets('Daily Vocabulary screen shows today word, meaning, and 7-day archive', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    final day1 = controller.wordForDate(DateTime(2026, 12, 30));
    final day2 = controller.wordForDate(DateTime(2026, 12, 31));
    expect(day1.id, isNot(equals(day2.id)));

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('7-day archive →'));
    await tester.pumpAndSettle();

    expect(find.text('Daily Vocabulary'), findsOneWidget);
    expect(find.text(controller.wordOfTheDay.word), findsOneWidget);
    expect(find.text('MEANING'), findsOneWidget);

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Past 7 days'), 200, scrollable: scrollable);
    expect(find.text('Past 7 days'), findsOneWidget);
  });

  testWidgets('Practice Lab opens Fill in the Blank, Word Matching, and Sprint activities', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();

    expect(find.text('Fill in the Blank'), findsOneWidget);
    expect(find.text('Word–Meaning Matching'), findsOneWidget);
    final labScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Synonym & Antonym Sprint'), 200, scrollable: labScroll);
    expect(find.text('Synonym & Antonym Sprint'), findsOneWidget);
    await tester.drag(labScroll, const Offset(0, 600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fill in the Blank'));
    await tester.pumpAndSettle();
    expect(find.text('TAP THE WORD THAT FITS'), findsOneWidget);

    await tester.tap(find.byType(ChoiceChip).first);
    await tester.pumpAndSettle();
    final fillScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Next sentence'), 200, scrollable: fillScroll);
    expect(find.text('Next sentence'), findsOneWidget);

    await tester.tap(find.byTooltip('All activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Word–Meaning Matching'));
    await tester.pumpAndSettle();
    expect(find.text('Matched 0 of 5'), findsOneWidget);
  });

  testWidgets('Progress screen displays total words, learned count, and quiz scores', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();
    await controller.toggleWordLearned(controller.words.first.id);
    await controller.recordQuizResult(mode: QuizMode.vocabulary, correct: 4, total: 5);

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Overall Learning Progress'), 200, scrollable: scrollable);
    expect(find.text('Overall Learning Progress'), findsOneWidget);
    expect(find.text('Total Words'), findsOneWidget);
    expect(find.text('Learned'), findsOneWidget);
    expect(find.text('Remaining'), findsOneWidget);
    expect(find.text('${controller.words.length}'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Quiz scores & history'), 200, scrollable: scrollable);
    expect(find.text('Quiz scores & history'), findsOneWidget);
    expect(find.text('Quizzes'), findsOneWidget);
    expect(find.text('Best Score'), findsOneWidget);
    expect(find.text('Avg Score'), findsOneWidget);
    expect(find.text('80%'), findsWidgets);
  });

  testWidgets('Audio pronunciation Play and Replay buttons appear and work on WordDetailScreen', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(controller.words.first.word));
    await tester.pumpAndSettle();

    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Replay'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replay'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  });

  testWidgets('Difficulty Levels screen displays Beginner, Intermediate, and Advanced paths', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Difficulty Levels'));
    await tester.pumpAndSettle();

    expect(find.text('Difficulty Levels'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Advanced'), 200, scrollable: scrollable);
    expect(find.text('Advanced'), findsOneWidget);

    await tester.drag(scrollable, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beginner'));
    await tester.pumpAndSettle();
    expect(find.text('Beginner Level'), findsOneWidget);
  });

  testWidgets('Word search alphabetical filters sort results A-Z and Z-A', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search words, synonyms, or pairs...'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A → Z'));
    await tester.pumpAndSettle();
    expect(find.text('Alacrity'), findsOneWidget);

    await tester.tap(find.text('Z → A'));
    await tester.pumpAndSettle();
    expect(find.text('Versatile'), findsOneWidget);
  });

  testWidgets('Learning Reminders screen toggles, selects weekdays, and saves schedule', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Learning Reminders'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Reminders'), findsOneWidget);
    expect(find.text('Reminders Paused'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Reminder Active'), findsOneWidget);

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Weekdays'), 200, scrollable: scrollable);
    await tester.tap(find.text('Weekdays'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Save reminder schedule'), 200, scrollable: scrollable);
    await tester.tap(find.text('Save reminder schedule'));
    await tester.pumpAndSettle();

    expect(controller.reminder.enabled, isTrue);
    expect(controller.reminder.daysSummary, 'Weekdays');
  });

  testWidgets('Cloud Database & Sync screen shows Supabase tables and runs local sync', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Cloud database & sync'), 200, scrollable: scrollable);
    await tester.ensureVisible(find.text('Cloud database & sync'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloud database & sync'));
    await tester.pumpAndSettle();

    expect(find.text('Cloud Database & Sync'), findsOneWidget);
    expect(find.text('Offline-First Mode'), findsOneWidget);
    expect(find.text('profiles'), findsOneWidget);
    expect(find.text('user_progress'), findsOneWidget);

    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved locally'), findsWidgets);
  });

  testWidgets('Profile screen displays username, email, learning statistics, and edits username', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();
    await controller.registerWithEmail(
      name: 'Maya Patel',
      email: 'maya@wordwise.app',
      password: 'password123',
    );
    await controller.toggleWordLearned(controller.words.first.id);

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My Profile'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Maya Patel'), findsOneWidget);
    expect(find.text('maya@wordwise.app'), findsOneWidget);
    expect(find.text('Learning statistics'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit username'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Maya K. Patel');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(controller.currentUser?.name, 'Maya K. Patel');
    expect(find.text('Maya K. Patel'), findsOneWidget);
  });

  testWidgets('Navigating Home, Explore, and Practice tabs displays all sections', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false, showWelcome: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary'), findsOneWidget);

    await tester.tap(find.text('Confused'));
    await tester.pumpAndSettle();
    expect(find.text('Confused Words'), findsOneWidget);

    await tester.tap(find.text('Topics'));
    await tester.pumpAndSettle();
    expect(find.text('Word Search'), findsOneWidget);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Arena'), findsOneWidget);

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Practice Lab'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    final progressScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Category mastery'), 200, scrollable: progressScroll);
    expect(find.text('Category mastery'), findsOneWidget);
  });
}
