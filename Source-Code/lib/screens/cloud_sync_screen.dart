import 'package:material_ui/material_ui.dart';

import '../core/cloud_config.dart';
import '../providers/wordwise_controller.dart';
import '../services/cloud_sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';

/// Displays cloud database status (Supabase / Offline-First Local Mode),
/// synced data tables, and a manual Sync Now control.
class CloudSyncScreen extends StatelessWidget {
  const CloudSyncScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final isRemote = controller.cloudSync.isRemoteConfigured;
        final isSyncing = controller.syncState == CloudSyncState.syncing;
        final progress = controller.progress;

        final syncedTables = [
          (
            name: CloudConfig.tableProfiles,
            icon: Icons.person_outline_rounded,
            detail: controller.currentUser?.email ?? 'Guest / local profile',
            color: AppColors.indigo,
          ),
          (
            name: CloudConfig.tableUserProgress,
            icon: Icons.insights_rounded,
            detail:
                '${progress.learnedWordIds.length} learned • ${progress.bookmarkedWordIds.length} saved • ${progress.xp} XP',
            color: AppColors.teal,
          ),
          (
            name: CloudConfig.tableQuizResults,
            icon: Icons.quiz_outlined,
            detail: '${progress.quizHistory.length} quiz result(s)',
            color: AppColors.violet,
          ),
          (
            name: CloudConfig.tableReminders,
            icon: Icons.notifications_none_rounded,
            detail: controller.reminder.statusLabel,
            color: AppColors.amber,
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Cloud Database & Sync'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // Connection Banner
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: isRemote ? AppColors.tealGradient : AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: (isRemote ? AppColors.teal : AppColors.indigo)
                              .withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            isRemote ? Icons.cloud_done_rounded : Icons.cloud_queue_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRemote ? 'Supabase Connected' : 'Offline-First Mode',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isRemote
                                    ? 'Ready to sync accounts, words, and scores to Supabase.'
                                    : 'Data is saved safely on-device. Add Supabase keys to enable cloud sync.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontSize: 13,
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
                const SizedBox(height: 16),

                // Sync Action Button
                FadeSlideIn(
                  delayMs: 60,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSyncing
                          ? null
                          : () async {
                              final result = await controller.syncWithCloud();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result.message),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                      icon: isSyncing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sync_rounded),
                      label: Text(isSyncing ? 'Syncing...' : 'Sync now'),
                    ),
                  ),
                ),
                if (controller.lastSyncMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    controller.lastSyncMessage!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: controller.syncState == CloudSyncState.error
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
                const SizedBox(height: 22),

                Text(
                  'Synced database tables',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      for (int i = 0; i < syncedTables.length; i++) ...[
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: syncedTables[i].color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              syncedTables[i].icon,
                              color: syncedTables[i].color,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            syncedTables[i].name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(syncedTables[i].detail),
                        ),
                        if (i < syncedTables.length - 1) const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Supabase setup instructions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Run supabase/schema.sql in your Supabase SQL Editor.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '2. Launch WordWise with your project URL and anon key:',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'flutter run \\\n'
                            '  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \\\n'
                            '  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY',
                            style: TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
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
