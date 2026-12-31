import 'package:flutter_test/flutter_test.dart';
import 'package:wordwise/models/learning_reminder.dart';
import 'package:wordwise/models/user_profile.dart';
import 'package:wordwise/models/user_progress.dart';
import 'package:wordwise/services/cloud_sync_service.dart';

void main() {
  group('CloudSyncService', () {
    test('builds normalized payload matching Supabase schema', () {
      final service = CloudSyncService(
        backend: SupabaseCloudBackend(supabaseUrl: '', supabaseAnonKey: ''),
      );
      final user = UserProfile(
        name: 'Alex Rivera',
        email: 'alex@wordwise.app',
        isGuest: false,
        signedInAt: DateTime(2026, 12, 31),
      );
      const progress = UserProgress(
        learnedWordIds: {'w_articulate'},
        bookmarkedWordIds: {'w_candid'},
        xp: 45,
        streakDays: 3,
      );
      const reminder = LearningReminder(enabled: true, hour: 9, minute: 30, days: {1, 2, 3});

      final payload = service.buildSnapshotPayload(
        user: user,
        progress: progress,
        reminder: reminder,
      );

      expect(payload['profile']['email'], 'alex@wordwise.app');
      expect(payload['progress']['learned_word_ids'], ['w_articulate']);
      expect(payload['progress']['xp'], 45);
      expect(payload['reminder']['enabled'], isTrue);
      expect(payload['reminder']['days'], [1, 2, 3]);
    });

    test('falls back gracefully to offline-first local mode when unconfigured', () async {
      final service = CloudSyncService(
        backend: SupabaseCloudBackend(supabaseUrl: '', supabaseAnonKey: ''),
      );
      final result = await service.syncNow(
        user: null,
        progress: const UserProgress(),
        reminder: const LearningReminder(),
      );

      expect(result.success, isTrue);
      expect(result.isRemote, isFalse);
      expect(result.message, contains('offline-first'));
    });
  });
}
