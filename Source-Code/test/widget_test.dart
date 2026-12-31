import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordwise/app.dart';
import 'package:wordwise/providers/wordwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen displays logo and transitions to home on tap', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: true));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WordWise'), findsOneWidget);
    expect(find.text('Master English vocabulary & tricky word pairs'), findsOneWidget);

    await tester.tap(find.text('WordWise'));
    await tester.pumpAndSettle();

    expect(find.text('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('WordWise shell renders 5-tab navigation and home dashboard', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('WordWise'), findsOneWidget);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Confused'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('Navigating between tabs renders Vocabulary, Confused, Quiz, and Progress', (tester) async {
    final controller = WordWiseController();
    await controller.initialize();

    await tester.pumpWidget(WordWiseApp(controller: controller, showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Words'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary'), findsOneWidget);

    await tester.tap(find.text('Confused'));
    await tester.pumpAndSettle();
    expect(find.text('Confused Words'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Arena'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Category mastery'), findsOneWidget);
  });
}
