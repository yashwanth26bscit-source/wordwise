import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/stat_tile.dart';
import 'cloud_sync_screen.dart';
import 'favourites_screen.dart';
import 'profile_screen.dart';
import 'reminders_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final WordWiseController controller;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This will clear your learned words, mastered pairs, bookmarks, streak, XP, and quiz history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = controller.progress;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Level ${progress.level}  •  ${TextUtils.levelTitle(progress.level)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Account / Profile Card
          if (controller.currentUser != null) ...[
            FadeSlideIn(
              delayMs: 30,
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileScreen(controller: controller),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.14),
                    child: Text(
                      controller.currentUser!.initial,
                      style: const TextStyle(
                        color: AppColors.indigo,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  title: Text(
                    controller.currentUser!.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    controller.currentUser!.isGuest
                        ? 'Guest mode • Tap Sign out to log in'
                        : controller.currentUser!.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: TextButton.icon(
                    onPressed: () => controller.signOut(),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(controller.currentUser!.isGuest ? 'Sign in' : 'Log out'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Gradient XP Banner Card
          FadeSlideIn(
            delayMs: 60,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.violetGradient,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 26),
                      const SizedBox(width: 8),
                      Text(
                        '${progress.xp} total XP',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${progress.xpIntoCurrentLevel}/${AppConstants.xpPerLevel} to Lv.${progress.level + 1}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AnimatedProgressBar(
                    value: progress.levelProgress,
                    height: 9,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          FadeSlideIn(
            delayMs: 110,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AnimatedProgressRing(
                          progress: controller.words.isEmpty
                              ? 0
                              : progress.learnedWordIds.length / controller.words.length,
                          color: AppColors.teal,
                          size: 72,
                          strokeWidth: 8,
                          center: Text(
                            controller.words.isEmpty
                                ? '0%'
                                : '${((progress.learnedWordIds.length / controller.words.length) * 100).round()}%',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.teal,
                                ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Overall Learning Progress',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${progress.learnedWordIds.length} of ${controller.words.length} total words learned  •  '
                                '${(controller.words.length - progress.learnedWordIds.length).clamp(0, controller.words.length)} left',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniProgressPill(
                            label: 'Total Words',
                            value: '${controller.words.length}',
                            color: AppColors.indigo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniProgressPill(
                            label: 'Learned',
                            value: '${progress.learnedWordIds.length}',
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniProgressPill(
                            label: 'Remaining',
                            value:
                                '${(controller.words.length - progress.learnedWordIds.length).clamp(0, controller.words.length)}',
                            color: AppColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          FadeSlideIn(
            delayMs: 130,
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Streak',
                    value: '${progress.streakDays} days',
                    accentColor: AppColors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.compare_arrows_rounded,
                    label: 'Pairs Mastered',
                    value: '${progress.masteredPairIds.length}/${controller.pairs.length}',
                    accentColor: AppColors.cyan,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          FadeSlideIn(
            delayMs: 170,
            child: ScaleTap(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FavouritesScreen(controller: controller),
                  ),
                );
              },
              child: Card(
                child: ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.amber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.bookmark_rounded, color: AppColors.amber),
                  ),
                  title: const Text(
                    'Favourite Words & Pairs',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${controller.bookmarkedWords.length} words • ${controller.bookmarkedPairs.length} pairs saved',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),
          FadeSlideIn(
            delayMs: 190,
            child: Text(
              'Category mastery',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delayMs: 220,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: WordCategory.values.map((category) {
                    final mastery = controller.categoryMastery(category);
                    final barColor = switch (category) {
                      WordCategory.academic => AppColors.indigo,
                      WordCategory.everyday => AppColors.teal,
                      WordCategory.business => AppColors.cyan,
                      WordCategory.literary => AppColors.violet,
                      WordCategory.communication => AppColors.amber,
                    };
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                category.label,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const Spacer(),
                              Text(
                                '${(mastery * 100).round()}%',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: barColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          AnimatedProgressBar(value: mastery, height: 7, color: barColor),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),
          Text(
            'Quiz scores & history',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniProgressPill(
                  label: 'Quizzes',
                  value: '${progress.totalQuizzesTaken}',
                  color: AppColors.violet,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniProgressPill(
                  label: 'Best Score',
                  value: '${progress.bestQuizPercentage}%',
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniProgressPill(
                  label: 'Avg Score',
                  value: '${(progress.averageQuizAccuracy * 100).round()}%',
                  color: AppColors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (progress.quizHistory.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Complete a quiz in the Quiz tab to start tracking your scores.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: progress.quizHistory.take(5).map((result) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.indigo.withValues(alpha: 0.14),
                      child: Text(
                        '${result.percentage}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.indigo,
                        ),
                      ),
                    ),
                    title: Text(result.mode.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${result.correct}/${result.total} correct • ${TextUtils.shortDate(result.completedAt)}',
                    ),
                    trailing: Text(
                      '+${result.xpEarned} XP',
                      style: const TextStyle(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 22),
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Daily goal', style: TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text(
                        '${progress.dailyGoal} items/day',
                        style: const TextStyle(color: AppColors.indigo, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  Slider(
                    value: progress.dailyGoal.toDouble(),
                    min: AppConstants.minDailyGoal.toDouble(),
                    max: AppConstants.maxDailyGoal.toDouble(),
                    divisions: AppConstants.maxDailyGoal - AppConstants.minDailyGoal,
                    label: '${progress.dailyGoal}',
                    onChanged: (value) => controller.updateDailyGoal(value.round()),
                  ),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        controller.reminder.enabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        color: AppColors.teal,
                      ),
                    ),
                    title: const Text(
                      'Daily learning reminders',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(controller.reminder.statusLabel),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RemindersScreen(controller: controller),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.indigo.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        controller.cloudSync.isRemoteConfigured
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_queue_rounded,
                        color: AppColors.indigo,
                      ),
                    ),
                    title: const Text(
                      'Cloud database & sync',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      controller.cloudSync.isRemoteConfigured
                          ? 'Supabase connected'
                          : 'Offline-first mode (Supabase ready)',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CloudSyncScreen(controller: controller),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 20),
                  const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, label: Text('System')),
                        ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                      ],
                      selected: {controller.themeMode},
                      onSelectionChanged: (selection) => controller.setThemeMode(selection.first),
                    ),
                  ),
                  const Divider(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset learning progress'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProgressPill extends StatelessWidget {
  const _MiniProgressPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
