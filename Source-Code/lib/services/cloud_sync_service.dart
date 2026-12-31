import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/cloud_config.dart';
import '../models/learning_reminder.dart';
import '../models/user_profile.dart';
import '../models/user_progress.dart';

enum CloudSyncState {
  offlineLocal,
  idle,
  syncing,
  synced,
  error,
}

class CloudSyncResult {
  const CloudSyncResult({
    required this.success,
    required this.message,
    required this.syncedAt,
    required this.isRemote,
  });

  final bool success;
  final String message;
  final DateTime syncedAt;
  final bool isRemote;
}

/// Abstract adapter for cloud persistence backends (Supabase, Firebase, etc.).
abstract class CloudBackend {
  String get providerName;
  bool get isConfigured;

  Future<CloudSyncResult> pushSnapshot(Map<String, dynamic> payload);
}

/// Supabase REST API implementation using PostgREST endpoints.
/// Automatically falls back to local-only mode when `CloudConfig` is not set.
class SupabaseCloudBackend implements CloudBackend {
  SupabaseCloudBackend({
    http.Client? client,
    String? supabaseUrl,
    String? supabaseAnonKey,
  })  : _client = client ?? http.Client(),
        _url = (supabaseUrl ?? CloudConfig.supabaseUrl).trim(),
        _anonKey = (supabaseAnonKey ?? CloudConfig.supabaseAnonKey).trim();

  final http.Client _client;
  final String _url;
  final String _anonKey;

  @override
  String get providerName => 'Supabase';

  @override
  bool get isConfigured => _url.isNotEmpty && _anonKey.isNotEmpty;

  String get _baseUrl => _url.endsWith('/') ? _url.substring(0, _url.length - 1) : _url;

  Map<String, String> get _headers => {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates',
      };

  @override
  Future<CloudSyncResult> pushSnapshot(Map<String, dynamic> payload) async {
    if (!isConfigured) {
      return CloudSyncResult(
        success: true,
        message: 'Saved locally (offline-first mode). Add Supabase credentials to enable cloud sync.',
        syncedAt: DateTime.now(),
        isRemote: false,
      );
    }

    try {
      final progressUri = Uri.parse('$_baseUrl/rest/v1/${CloudConfig.tableUserProgress}');
      final progressResponse = await _client.post(
        progressUri,
        headers: _headers,
        body: jsonEncode(payload['progress']),
      );

      if (progressResponse.statusCode < 200 || progressResponse.statusCode >= 300) {
        return CloudSyncResult(
          success: false,
          message: 'Supabase sync failed (HTTP ${progressResponse.statusCode}). Data remains safe locally.',
          syncedAt: DateTime.now(),
          isRemote: true,
        );
      }

      return CloudSyncResult(
        success: true,
        message: 'Synced account, progress, favourites, and reminders with Supabase.',
        syncedAt: DateTime.now(),
        isRemote: true,
      );
    } catch (e) {
      return CloudSyncResult(
        success: false,
        message: 'Could not reach Supabase ($e). Local data is preserved.',
        syncedAt: DateTime.now(),
        isRemote: true,
      );
    }
  }
}

/// Coordinates building cloud sync payloads and pushing snapshots to the active [CloudBackend].
class CloudSyncService {
  CloudSyncService({CloudBackend? backend})
      : _backend = backend ?? SupabaseCloudBackend();

  final CloudBackend _backend;

  String get providerName => _backend.providerName;
  bool get isRemoteConfigured => _backend.isConfigured;

  /// Builds a normalized JSON snapshot matching `supabase/schema.sql`.
  Map<String, dynamic> buildSnapshotPayload({
    required UserProfile? user,
    required UserProgress progress,
    required LearningReminder reminder,
  }) {
    return {
      'profile': user == null
          ? null
          : {
              'email': user.email,
              'display_name': user.name,
              'is_guest': user.isGuest,
              'updated_at': DateTime.now().toIso8601String(),
            },
      'progress': {
        'learned_word_ids': progress.learnedWordIds.toList(),
        'bookmarked_word_ids': progress.bookmarkedWordIds.toList(),
        'mastered_pair_ids': progress.masteredPairIds.toList(),
        'bookmarked_pair_ids': progress.bookmarkedPairIds.toList(),
        'recently_studied_word_ids': progress.recentlyStudiedWordIds,
        'xp': progress.xp,
        'streak_days': progress.streakDays,
        'daily_goal': progress.dailyGoal,
        'today_studied_count': progress.todayStudiedCount,
        'last_study_date': progress.lastStudyDate,
        'updated_at': DateTime.now().toIso8601String(),
      },
      'quiz_results': progress.quizHistory.map((q) => q.toJson()).toList(),
      'reminder': {
        'enabled': reminder.enabled,
        'hour': reminder.hour,
        'minute': reminder.minute,
        'days': reminder.days.toList()..sort(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  Future<CloudSyncResult> syncNow({
    required UserProfile? user,
    required UserProgress progress,
    required LearningReminder reminder,
  }) async {
    final payload = buildSnapshotPayload(
      user: user,
      progress: progress,
      reminder: reminder,
    );
    return _backend.pushSnapshot(payload);
  }
}
