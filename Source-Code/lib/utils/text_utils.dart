abstract final class TextUtils {
  /// Returns a YYYY-MM-DD key for local calendar date comparison.
  static String todayKey([DateTime? now]) {
    final date = now ?? DateTime.now();
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// True if [previousKey] is the calendar day immediately before [todayKey].
  static bool isYesterday(String? previousKey, String currentKey) {
    if (previousKey == null || previousKey.isEmpty) return false;
    final prev = DateTime.tryParse(previousKey);
    final curr = DateTime.tryParse(currentKey);
    if (prev == null || curr == null) return false;
    final diff = DateTime(curr.year, curr.month, curr.day)
        .difference(DateTime(prev.year, prev.month, prev.day))
        .inDays;
    return diff == 1;
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String shortDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  static String levelTitle(int level) {
    if (level >= 10) return 'Lexicon Master';
    if (level >= 7) return 'Wordsmith';
    if (level >= 5) return 'Eloquent Scholar';
    if (level >= 3) return 'Sharp Communicator';
    return 'Curious Reader';
  }
}
