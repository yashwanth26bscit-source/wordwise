/// Local configuration for a user's daily learning reminder.
class LearningReminder {
  const LearningReminder({
    this.enabled = false,
    this.hour = 20,
    this.minute = 0,
    this.days = const {1, 2, 3, 4, 5, 6, 7},
  });

  final bool enabled;
  final int hour;
  final int minute;

  /// ISO weekday numbers: 1 = Mon ... 7 = Sun.
  final Set<int> days;

  String get formattedTime {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  String get daysSummary {
    if (days.isEmpty) return 'No days selected';
    if (days.length == 7) return 'Every day';
    if (days.length == 5 && days.containsAll({1, 2, 3, 4, 5})) return 'Weekdays';
    if (days.length == 2 && days.containsAll({6, 7})) return 'Weekends';
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sorted = days.toList()..sort();
    return sorted.map((d) => labels[d - 1]).join(', ');
  }

  String get statusLabel => enabled ? '$formattedTime • $daysSummary' : 'Off';

  LearningReminder copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    Set<int>? days,
  }) {
    return LearningReminder(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      days: days ?? this.days,
    );
  }
}
