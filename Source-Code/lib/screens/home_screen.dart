import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/stat_tile.dart';
import '../widgets/wordwise_logo.dart';
import 'categories_screen.dart';
import 'daily_vocabulary_screen.dart';
import 'difficulty_levels_screen.dart';
import 'favourites_screen.dart';
import 'flashcards_screen.dart';
import 'practice_screen.dart';
import 'profile_screen.dart';
import 'reminders_screen.dart';
import 'word_detail_screen.dart';
import 'word_search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final WordWiseController controller;
  final ValueChanged<int> onNavigateTab;

  void _openWordSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, animation, _) => WordSearchScreen(controller: controller),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openFlashcards(BuildContext context, [List<VocabWord>? subset]) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, animation, _) => FlashcardsScreen(
          controller: controller,
          words: subset,
        ),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _showQuickWordSheet(BuildContext context, VocabWord word) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          controller: controller,
          word: word,
          wordList: controller.dailyWords,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = controller.progress;
    final wotd = controller.wordOfTheDay;
    final dailyWords = controller.dailyWords;
    final recentWords = controller.recentlyStudiedWords;
    final pair = controller.pairOfTheDay;
    final isWotdLearned = controller.isWordLearned(wotd.id);
    final isWotdBookmarked = controller.isWordBookmarked(wotd.id);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
        children: [
          // Header
          FadeSlideIn(
            delayMs: 0,
            child: Row(
              children: [
                const WordWiseLogo(size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.currentUser != null && !controller.currentUser!.isGuest
                            ? '${TextUtils.greetingForHour(DateTime.now().hour)}, ${controller.currentUser!.firstName}'
                            : TextUtils.greetingForHour(DateTime.now().hour),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'My Profile',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileScreen(controller: controller),
                      ),
                    );
                  },
                  icon: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.14),
                    child: Text(
                      controller.currentUser?.initial ?? 'G',
                      style: const TextStyle(
                        color: AppColors.indigo,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Learning Reminders',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RemindersScreen(controller: controller),
                      ),
                    );
                  },
                  icon: Icon(
                    controller.reminder.enabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    color: controller.reminder.enabled ? AppColors.indigo : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 4),
                ScaleTap(
                  onTap: () => onNavigateTab(AppRoutes.tabPractice),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppColors.amberGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.amber.withValues(alpha: 0.32),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 17),
                        const SizedBox(width: 4),
                        Text(
                          '${progress.streakDays}d',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Word Search bar shortcut
          FadeSlideIn(
            delayMs: 30,
            child: ScaleTap(
              onTap: () => _openWordSearch(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF171A29) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: scheme.onSurfaceVariant, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Search words, synonyms, or pairs...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.indigo.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Search',
                        style: TextStyle(
                          color: AppColors.indigo,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Hero Word of the Day Card
          FadeSlideIn(
            delayMs: 60,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DailyVocabularyScreen(controller: controller),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.indigo.withValues(alpha: isDark ? 0.36 : 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'WORD OF THE DAY • ${TextUtils.shortDate(DateTime.now()).toUpperCase()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: isWotdBookmarked ? 'Remove bookmark' : 'Bookmark word',
                          onPressed: () => controller.toggleWordBookmark(wotd.id),
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                            child: Icon(
                              isWotdBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              key: ValueKey(isWotdBookmarked),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wotd.word,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${wotd.pronunciation}  •  ${wotd.partOfSpeech}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      wotd.definition,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '"${wotd.example}"',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        ScaleTap(
                          onTap: () => controller.toggleWordLearned(wotd.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isWotdLearned ? Icons.check_circle_rounded : Icons.auto_awesome_rounded,
                                  size: 18,
                                  color: AppColors.indigo,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  isWotdLearned ? 'Learned!' : 'Mark learned',
                                  style: const TextStyle(
                                    color: AppColors.indigo,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DailyVocabularyScreen(controller: controller),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          child: const Text('7-day archive →'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Daily Goal Progress Ring
          FadeSlideIn(
            delayMs: 110,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    AnimatedProgressRing(
                      progress: progress.dailyGoalProgress,
                      color: progress.dailyGoalMet ? AppColors.teal : AppColors.indigo,
                      size: 64,
                      strokeWidth: 7,
                      center: Text(
                        '${progress.todayStudiedCount}/${progress.dailyGoal}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            progress.dailyGoalMet ? 'Daily goal achieved!' : 'Daily learning goal',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            progress.dailyGoalMet
                                ? 'Awesome streak! Try a quick quiz to earn bonus XP.'
                                : 'Study ${progress.dailyGoal - progress.todayStudiedCount} more item(s) today to complete your ring.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          FadeSlideIn(
            delayMs: 150,
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.bolt_rounded,
                    label: 'Level ${progress.level} XP',
                    value: '${progress.xp}',
                    accentColor: AppColors.violet,
                    onTap: () => onNavigateTab(AppRoutes.tabPractice),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.verified_rounded,
                    label: 'Mastered',
                    value: '${progress.totalMastered}',
                    accentColor: AppColors.teal,
                    onTap: () => onNavigateTab(AppRoutes.tabExplore),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Daily Words Carousel
          FadeSlideIn(
            delayMs: 190,
            child: _SectionHeader(
              title: 'Daily words',
              actionLabel: 'Study deck',
              onAction: () => _openFlashcards(context, dailyWords),
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delayMs: 220,
            child: SizedBox(
              height: 154,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dailyWords.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final word = dailyWords[index];
                  final learned = controller.isWordLearned(word.id);
                  final accent = switch (word.difficulty) {
                    DifficultyLevel.beginner => AppColors.teal,
                    DifficultyLevel.intermediate => AppColors.indigo,
                    DifficultyLevel.advanced => AppColors.amber,
                  };
                  return ScaleTap(
                    onTap: () => _showQuickWordSheet(context, word),
                    child: Container(
                      width: 196,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF171A29) : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: learned
                              ? AppColors.teal.withValues(alpha: 0.45)
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.07)
                                  : scheme.outlineVariant.withValues(alpha: 0.3)),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  word.difficulty.label,
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (learned)
                                const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 18),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            word.word,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          Text(
                            word.partOfSpeech,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                          const Spacer(),
                          Text(
                            word.definition,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  height: 1.3,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Recently Studied Section
          FadeSlideIn(
            delayMs: 250,
            child: _SectionHeader(
              title: 'Recently studied',
              actionLabel: 'Browse all',
              onAction: () => onNavigateTab(AppRoutes.tabExplore),
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delayMs: 270,
            child: recentWords.isEmpty
                ? Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.indigo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.history_edu_rounded, color: AppColors.indigo),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tap any daily word or mark a word learned to build your recent history.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox(
                    height: 62,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentWords.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final word = recentWords[index];
                        final learned = controller.isWordLearned(word.id);
                        return ScaleTap(
                          onTap: () => _showQuickWordSheet(context, word),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF171A29) : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : scheme.outlineVariant.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  learned ? Icons.check_circle_rounded : Icons.history_rounded,
                                  size: 18,
                                  color: learned ? AppColors.teal : AppColors.indigo,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      word.word,
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                    ),
                                    Text(
                                      word.category.label,
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),

          const SizedBox(height: 24),

          // Quick Practice 2x2 Grid
          FadeSlideIn(
            delayMs: 290,
            child: const _SectionHeader(title: 'Quick practice'),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delayMs: 310,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _GradientActionCard(
                        icon: Icons.style_rounded,
                        title: 'Flashcards',
                        subtitle: '${controller.words.length} 3D flip cards',
                        gradient: AppColors.violetGradient,
                        onTap: () => _openFlashcards(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GradientActionCard(
                        icon: Icons.quiz_rounded,
                        title: 'Quick Quiz',
                        subtitle: 'Mixed XP drill',
                        gradient: AppColors.tealGradient,
                        onTap: () => onNavigateTab(AppRoutes.tabPractice),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _CompactShortcutCard(
                        icon: Icons.compare_arrows_rounded,
                        color: AppColors.amber,
                        title: 'Confused Pairs',
                        subtitle: '${controller.pairs.length} pairs ready',
                        onTap: () => onNavigateTab(AppRoutes.tabExplore),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CompactShortcutCard(
                        icon: Icons.bookmark_rounded,
                        color: AppColors.coral,
                        title: 'Favourites',
                        subtitle:
                            '${controller.bookmarkedWords.length + controller.bookmarkedPairs.length} saved',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FavouritesScreen(controller: controller),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _CompactShortcutCard(
                        icon: Icons.category_rounded,
                        color: AppColors.indigo,
                        title: 'Categories & Grammar',
                        subtitle: 'Topics & 8 grammar rules',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CategoriesScreen(controller: controller),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CompactShortcutCard(
                        icon: Icons.extension_rounded,
                        color: AppColors.violet,
                        title: 'Practice Lab',
                        subtitle: 'Fill blanks & matching',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PracticeScreen(controller: controller),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _CompactShortcutCard(
                  icon: Icons.stairs_rounded,
                  color: AppColors.teal,
                  title: 'Difficulty Levels',
                  subtitle: 'Beginner, Intermediate & Advanced paths',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DifficultyLevelsScreen(controller: controller),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Confused Pair Spotlight
          FadeSlideIn(
            delayMs: 340,
            child: const _SectionHeader(title: 'Confused pair spotlight'),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delayMs: 360,
            child: ScaleTap(
              onTap: () => onNavigateTab(AppRoutes.tabExplore),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.compare_arrows_rounded, color: AppColors.amber, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pair.title,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pair.memoryTrick,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 16, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
        ),
        const Spacer(),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _GradientActionCard extends StatelessWidget {
  const _GradientActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactShortcutCard extends StatelessWidget {
  const _CompactShortcutCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScaleTap(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
