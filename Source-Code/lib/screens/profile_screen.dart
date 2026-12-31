import 'package:material_ui/material_ui.dart';

import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/stat_tile.dart';
import 'cloud_sync_screen.dart';
import 'favourites_screen.dart';
import 'reminders_screen.dart';

/// Dedicated User Profile screen displaying username, email, level,
/// editable display name, detailed learning statistics, achievement badges,
/// and quick account actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  Future<void> _showEditNameDialog(BuildContext context, String currentName) async {
    final savedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditUsernameDialog(initialName: currentName),
    );
    if (savedName != null && savedName.length >= 2) {
      await controller.updateProfileName(savedName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final user = controller.currentUser;
        final progress = controller.progress;
        final displayName = user?.name ?? 'Guest Learner';
        final displayEmail = user?.email ?? 'Offline guest session';
        final initial = user?.initial ?? 'G';
        final isGuest = user?.isGuest ?? true;
        final joinedLabel = user != null ? TextUtils.shortDate(user.signedInAt) : 'Today';

        final achievements = [
          (
            icon: Icons.eco_rounded,
            title: 'First Step',
            subtitle: 'Learn 1 word',
            unlocked: progress.learnedWordIds.isNotEmpty,
            color: AppColors.teal,
          ),
          (
            icon: Icons.menu_book_rounded,
            title: 'Word Explorer',
            subtitle: 'Learn 5 words',
            unlocked: progress.learnedWordIds.length >= 5,
            color: AppColors.indigo,
          ),
          (
            icon: Icons.quiz_rounded,
            title: 'Quiz Challenger',
            subtitle: 'Finish 1 quiz',
            unlocked: progress.totalQuizzesTaken >= 1,
            color: AppColors.violet,
          ),
          (
            icon: Icons.local_fire_department_rounded,
            title: 'Streak Starter',
            subtitle: '3-day streak',
            unlocked: progress.streakDays >= 3,
            color: AppColors.amber,
          ),
          (
            icon: Icons.bookmark_rounded,
            title: 'Collector',
            subtitle: 'Save 3 favourites',
            unlocked: (progress.bookmarkedWordIds.length + progress.bookmarkedPairIds.length) >= 3,
            color: AppColors.coral,
          ),
          (
            icon: Icons.workspace_premium_rounded,
            title: 'High Scorer',
            subtitle: 'Score 80%+ quiz',
            unlocked: progress.bestQuizPercentage >= 80,
            color: AppColors.cyan,
          ),
        ];

        final unlockedCount = achievements.where((a) => a.unlocked).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Profile'),
            actions: [
              IconButton(
                tooltip: 'Edit username',
                onPressed: () => _showEditNameDialog(context, displayName),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // Profile Hero Header
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.indigo.withValues(alpha: 0.28),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: AppColors.indigo,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (isGuest)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'GUEST',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          displayEmail,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            _ProfileBadge(
                              icon: Icons.military_tech_rounded,
                              label: 'Lv.${progress.level} • ${TextUtils.levelTitle(progress.level)}',
                            ),
                            _ProfileBadge(
                              icon: Icons.calendar_today_rounded,
                              label: 'Joined $joinedLabel',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),
                FadeSlideIn(
                  delayMs: 60,
                  child: Text(
                    'Learning statistics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delayMs: 90,
                  child: Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.menu_book_rounded,
                          label: 'Words Learned',
                          value: '${progress.learnedWordIds.length}/${controller.words.length}',
                          accentColor: AppColors.indigo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          icon: Icons.compare_arrows_rounded,
                          label: 'Pairs Mastered',
                          value: '${progress.masteredPairIds.length}/${controller.pairs.length}',
                          accentColor: AppColors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 120,
                  child: Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Current Streak',
                          value: '${progress.streakDays} days',
                          accentColor: AppColors.amber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          icon: Icons.bolt_rounded,
                          label: 'Total XP',
                          value: '${progress.xp}',
                          accentColor: AppColors.violet,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 150,
                  child: Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.quiz_rounded,
                          label: 'Quizzes Taken',
                          value: '${progress.totalQuizzesTaken}',
                          accentColor: AppColors.cyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatTile(
                          icon: Icons.emoji_events_rounded,
                          label: 'Best Quiz Score',
                          value: '${progress.bestQuizPercentage}%',
                          accentColor: AppColors.coral,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                Row(
                  children: [
                    Text(
                      'Achievements',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '$unlockedCount/${achievements.length} unlocked',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.15,
                  ),
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final badge = achievements[index];
                    return Opacity(
                      opacity: badge.unlocked ? 1.0 : 0.48,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: badge.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(badge.icon, color: badge.color, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      badge.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    Text(
                                      badge.subtitle,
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
                  },
                ),

                const SizedBox(height: 22),
                Text(
                  'Account & shortcuts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.bookmark_rounded, color: AppColors.amber),
                        title: const Text('Favourite Words', style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${controller.bookmarkedWords.length} words • ${controller.bookmarkedPairs.length} pairs',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FavouritesScreen(controller: controller),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.notifications_active_rounded, color: AppColors.teal),
                        title: const Text('Learning Reminders', style: TextStyle(fontWeight: FontWeight.w700)),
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
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.cloud_queue_rounded, color: AppColors.indigo),
                        title: const Text('Cloud Database & Sync', style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          controller.cloudSync.isRemoteConfigured
                              ? 'Supabase connected'
                              : 'Offline-first mode',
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
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await controller.signOut();
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(isGuest ? 'Sign in with email' : 'Log out'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditUsernameDialog extends StatefulWidget {
  const _EditUsernameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditUsernameDialog> createState() => _EditUsernameDialogState();
}

class _EditUsernameDialogState extends State<_EditUsernameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit username'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Username',
          hintText: 'Enter your display name',
          prefixIcon: Icon(Icons.person_outline_rounded),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
