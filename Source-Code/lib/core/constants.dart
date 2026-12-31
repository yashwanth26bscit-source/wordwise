/// App-wide constants and storage keys for WordWise.
abstract final class AppConstants {
  static const String appName = 'WordWise';
  static const String appTagline = 'Master English vocabulary & tricky word pairs';
  static const String packageId = 'com.example.wordwise';

  // XP rewards
  static const int xpLearnWord = 15;
  static const int xpMasterPair = 20;
  static const int xpQuizCorrect = 10;
  static const int xpQuizPerfectBonus = 25;
  static const int xpPerLevel = 150;

  // Daily goal bounds
  static const int defaultDailyGoal = 5;
  static const int minDailyGoal = 3;
  static const int maxDailyGoal = 20;

  // Quiz defaults
  static const int defaultQuizLength = 8;

  // SharedPreferences keys
  static const String keyLearnedWords = 'ww_learned_words';
  static const String keyBookmarkedWords = 'ww_bookmarked_words';
  static const String keyMasteredPairs = 'ww_mastered_pairs';
  static const String keyBookmarkedPairs = 'ww_bookmarked_pairs';
  static const String keyXp = 'ww_xp';
  static const String keyStreak = 'ww_streak';
  static const String keyLastStudyDate = 'ww_last_study_date';
  static const String keyTodayStudiedCount = 'ww_today_studied_count';
  static const String keyTodayDate = 'ww_today_date';
  static const String keyDailyGoal = 'ww_daily_goal';
  static const String keyQuizHistory = 'ww_quiz_history';
  static const String keyThemeMode = 'ww_theme_mode';
  static const String keyUserProfile = 'ww_user_profile';
  static const String keyRegisteredAccounts = 'ww_registered_accounts';
  static const String keyRecentlyStudied = 'ww_recently_studied';
  static const String keyReminderEnabled = 'ww_reminder_enabled';
  static const String keyReminderHour = 'ww_reminder_hour';
  static const String keyReminderMinute = 'ww_reminder_minute';
  static const String keyReminderDays = 'ww_reminder_days';
}
