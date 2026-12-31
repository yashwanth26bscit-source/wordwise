import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/wordwise_controller.dart';
import 'screens/confused_words_screen.dart';
import 'screens/home_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/floating_nav_bar.dart';

class WordWiseApp extends StatefulWidget {
  const WordWiseApp({
    super.key,
    this.controller,
    this.showSplash = true,
  });

  final WordWiseController? controller;
  final bool showSplash;

  @override
  State<WordWiseApp> createState() => _WordWiseAppState();
}

class _WordWiseAppState extends State<WordWiseApp> {
  late final WordWiseController _controller;
  late final bool _ownsController;
  late bool _showingSplash;
  int _selectedIndex = 0;

  static const List<NavItemData> _navItems = [
    NavItemData(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    NavItemData(
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
      label: 'Words',
    ),
    NavItemData(
      icon: Icons.compare_arrows_outlined,
      selectedIcon: Icons.compare_arrows_rounded,
      label: 'Confused',
    ),
    NavItemData(
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz_rounded,
      label: 'Quiz',
    ),
    NavItemData(
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
      label: 'Progress',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? WordWiseController();
    _showingSplash = widget.showSplash;
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Widget _buildActiveScreen() {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(
          key: const ValueKey('tab_home'),
          controller: _controller,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
        );
      case 1:
        return VocabularyScreen(
          key: const ValueKey('tab_words'),
          controller: _controller,
        );
      case 2:
        return ConfusedWordsScreen(
          key: const ValueKey('tab_confused'),
          controller: _controller,
        );
      case 3:
        return QuizScreen(
          key: const ValueKey('tab_quiz'),
          controller: _controller,
        );
      default:
        return ProgressScreen(
          key: const ValueKey('tab_progress'),
          controller: _controller,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _showingSplash
                ? SplashScreen(
                    key: const ValueKey('splash_screen'),
                    onFinished: () => setState(() => _showingSplash = false),
                  )
                : Scaffold(
                    key: const ValueKey('main_shell'),
                    extendBody: true,
                    body: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final offset = Tween<Offset>(
                          begin: const Offset(0, 0.03),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: offset, child: child),
                        );
                      },
                      child: _buildActiveScreen(),
                    ),
                    bottomNavigationBar: FloatingNavBar(
                      selectedIndex: _selectedIndex,
                      items: _navItems,
                      onSelected: (index) => setState(() => _selectedIndex = index),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
