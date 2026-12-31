import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/learning_reminder.dart';
import '../models/quiz_question.dart';
import '../models/user_profile.dart';
import '../models/user_progress.dart';
import '../utils/text_utils.dart';

class StorageService {
  Future<UserProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final today = TextUtils.todayKey();
    final savedTodayDate = prefs.getString(AppConstants.keyTodayDate);
    final todayCount =
        savedTodayDate == today ? (prefs.getInt(AppConstants.keyTodayStudiedCount) ?? 0) : 0;

    final rawHistory = prefs.getStringList(AppConstants.keyQuizHistory) ?? const [];
    final history = <QuizResult>[];
    for (final entry in rawHistory) {
      try {
        final decoded = jsonDecode(entry) as Map<String, dynamic>;
        history.add(QuizResult.fromJson(decoded));
      } catch (_) {
        // Ignore malformed local entries safely.
      }
    }

    return UserProgress(
      learnedWordIds: (prefs.getStringList(AppConstants.keyLearnedWords) ?? const []).toSet(),
      bookmarkedWordIds: (prefs.getStringList(AppConstants.keyBookmarkedWords) ?? const []).toSet(),
      masteredPairIds: (prefs.getStringList(AppConstants.keyMasteredPairs) ?? const []).toSet(),
      bookmarkedPairIds: (prefs.getStringList(AppConstants.keyBookmarkedPairs) ?? const []).toSet(),
      recentlyStudiedWordIds: prefs.getStringList(AppConstants.keyRecentlyStudied) ?? const [],
      xp: prefs.getInt(AppConstants.keyXp) ?? 0,
      streakDays: prefs.getInt(AppConstants.keyStreak) ?? 0,
      lastStudyDate: prefs.getString(AppConstants.keyLastStudyDate),
      todayStudiedCount: todayCount,
      dailyGoal: (prefs.getInt(AppConstants.keyDailyGoal) ?? AppConstants.defaultDailyGoal)
          .clamp(AppConstants.minDailyGoal, AppConstants.maxDailyGoal),
      quizHistory: history,
    );
  }

  Future<void> saveProgress(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(AppConstants.keyLearnedWords, progress.learnedWordIds.toList());
    await prefs.setStringList(AppConstants.keyBookmarkedWords, progress.bookmarkedWordIds.toList());
    await prefs.setStringList(AppConstants.keyMasteredPairs, progress.masteredPairIds.toList());
    await prefs.setStringList(AppConstants.keyBookmarkedPairs, progress.bookmarkedPairIds.toList());
    await prefs.setStringList(
      AppConstants.keyRecentlyStudied,
      progress.recentlyStudiedWordIds.take(12).toList(),
    );
    await prefs.setInt(AppConstants.keyXp, progress.xp);
    await prefs.setInt(AppConstants.keyStreak, progress.streakDays);
    if (progress.lastStudyDate != null) {
      await prefs.setString(AppConstants.keyLastStudyDate, progress.lastStudyDate!);
    } else {
      await prefs.remove(AppConstants.keyLastStudyDate);
    }
    await prefs.setString(AppConstants.keyTodayDate, TextUtils.todayKey());
    await prefs.setInt(AppConstants.keyTodayStudiedCount, progress.todayStudiedCount);
    await prefs.setInt(AppConstants.keyDailyGoal, progress.dailyGoal);
    await prefs.setStringList(
      AppConstants.keyQuizHistory,
      progress.quizHistory.take(25).map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  Future<LearningReminder> loadReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(AppConstants.keyReminderEnabled) ?? false;
    final hour = (prefs.getInt(AppConstants.keyReminderHour) ?? 20).clamp(0, 23);
    final minute = (prefs.getInt(AppConstants.keyReminderMinute) ?? 0).clamp(0, 59);
    final rawDays = prefs.getStringList(AppConstants.keyReminderDays);
    final days = rawDays == null
        ? const {1, 2, 3, 4, 5, 6, 7}
        : rawDays.map(int.tryParse).whereType<int>().where((d) => d >= 1 && d <= 7).toSet();
    return LearningReminder(
      enabled: enabled,
      hour: hour,
      minute: minute,
      days: days,
    );
  }

  Future<void> saveReminder(LearningReminder reminder) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyReminderEnabled, reminder.enabled);
    await prefs.setInt(AppConstants.keyReminderHour, reminder.hour);
    await prefs.setInt(AppConstants.keyReminderMinute, reminder.minute);
    await prefs.setStringList(
      AppConstants.keyReminderDays,
      reminder.days.map((d) => d.toString()).toList(),
    );
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(AppConstants.keyThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyThemeMode, mode.name);
  }

  Future<UserProfile?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.keyUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserProfile, jsonEncode(profile.toJson()));
  }

  Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyUserProfile);
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyLearnedWords);
    await prefs.remove(AppConstants.keyBookmarkedWords);
    await prefs.remove(AppConstants.keyMasteredPairs);
    await prefs.remove(AppConstants.keyBookmarkedPairs);
    await prefs.remove(AppConstants.keyRecentlyStudied);
    await prefs.remove(AppConstants.keyXp);
    await prefs.remove(AppConstants.keyStreak);
    await prefs.remove(AppConstants.keyLastStudyDate);
    await prefs.remove(AppConstants.keyTodayStudiedCount);
    await prefs.remove(AppConstants.keyTodayDate);
    await prefs.remove(AppConstants.keyQuizHistory);
  }
}
