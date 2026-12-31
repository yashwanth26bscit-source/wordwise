import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../utils/text_utils.dart';
import '../widgets/stat_tile.dart';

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
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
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
          const SizedBox(height: 18),

          // XP Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium_rounded, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '${progress.xp} total XP',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        '${progress.xpIntoCurrentLevel}/${AppConstants.xpPerLevel} to Lv.${progress.level + 1}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.levelProgress,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Streak',
                  value: '${progress.streakDays} days',
                  accentColor: scheme.tertiary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.insights_rounded,
                  label: 'Avg Quiz',
                  value: '${(progress.averageQuizAccuracy * 100).round()}%',
                  accentColor: scheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.menu_book_rounded,
                  label: 'Words',
                  value: '${progress.learnedWordIds.length}/${controller.words.length}',
                  accentColor: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.compare_arrows_rounded,
                  label: 'Pairs',
                  value: '${progress.masteredPairIds.length}/${controller.pairs.length}',
                  accentColor: const Color(0xFF0D9488),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),
          Text(
            'Category mastery',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: WordCategory.values.map((category) {
                  final mastery = controller.categoryMastery(category);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              category.label,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const Spacer(),
                            Text(
                              '${(mastery * 100).round()}%',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(value: mastery, minHeight: 6),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 22),
          Text(
            'Recent quizzes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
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
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        '${result.percentage}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    title: Text(result.mode.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${result.correct}/${result.total} correct • ${TextUtils.shortDate(result.completedAt)}',
                    ),
                    trailing: Text(
                      '+${result.xpEarned} XP',
                      style: TextStyle(
                        color: scheme.secondary,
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Daily goal', style: TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text(
                        '${progress.dailyGoal} items/day',
                        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700),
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
