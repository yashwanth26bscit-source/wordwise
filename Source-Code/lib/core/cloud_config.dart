/// Configuration for connecting WordWise to a live Supabase backend.
///
/// Supply your project credentials at build/run time using `--dart-define`:
/// ```bash
/// flutter run \
///   --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
/// ```
/// Never commit real keys or service-role secrets to source control.
abstract final class CloudConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  // Table names matching supabase/schema.sql
  static const String tableProfiles = 'profiles';
  static const String tableUserProgress = 'user_progress';
  static const String tableQuizResults = 'quiz_results';
  static const String tableReminders = 'learning_reminders';

  /// True when both a Supabase URL and anon key have been provided.
  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static String get normalizedUrl {
    final trimmed = supabaseUrl.trim();
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }
}
