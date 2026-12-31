import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../providers/wordwise_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/stat_tile.dart';
import 'flashcards_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final WordWiseController controller;
  final ValueChanged<int> onNavigateTab;

  void _openFlashcards(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, animation, _) => FlashcardsScreen(controller: controller),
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = controller.progress;
    final wotd = controller.wordOfTheDay;
    final pair = controller.pairOfTheDay;
    final isWotdLearned = controller.isWordLearned(wotd.id);
    final isWotdBookmarked = controller.isWordBookmarked(wotd.id);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
        children: [
          FadeSlideIn(
            delayMs: 0,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.indigo.withValues(alpha: 0.30),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TextUtils.greetingForHour(DateTime.now().hour),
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
                Container(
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
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Hero Word of the Day Card
          FadeSlideIn(
            delayMs: 70,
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
                        child: const Text(
                          'WORD OF THE DAY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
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
                        onPressed: () => _openFlashcards(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          textStyle: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        child: const Text('Flashcards →'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Daily Goal Progress Card
          FadeSlideIn(
            delayMs: 130,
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
            delayMs: 180,
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.bolt_rounded,
                    label: 'Level ${progress.level} XP',
                    value: '${progress.xp}',
                    accentColor: AppColors.violet,
                    onTap: () => onNavigateTab(AppRoutes.tabProgress),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.verified_rounded,
                    label: 'Mastered',
                    value: '${progress.totalMastered}',
                    accentColor: AppColors.teal,
                    onTap: () => onNavigateTab(AppRoutes.tabWords),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          FadeSlideIn(
            delayMs: 220,
            child: Text(
              'Quick practice',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delayMs: 250,
            child: Row(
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
                    onTap: () => onNavigateTab(AppRoutes.tabQuiz),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          FadeSlideIn(
            delayMs: 290,
            child: Text(
              'Confused pair spotlight',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delayMs: 320,
            child: ScaleTap(
              onTap: () => onNavigateTab(AppRoutes.tabConfused),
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
