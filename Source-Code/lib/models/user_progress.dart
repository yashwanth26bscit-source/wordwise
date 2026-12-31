import '../core/constants.dart';
import 'quiz_question.dart';

class UserProgress {
  const UserProgress({
    this.learnedWordIds = const {},
    this.bookmarkedWordIds = const {},
    this.masteredPairIds = const {},
    this.bookmarkedPairIds = const {},
    this.recentlyStudiedWordIds = const [],
    this.xp = 0,
    this.streakDays = 0,
    this.lastStudyDate,
    this.todayStudiedCount = 0,
    this.dailyGoal = AppConstants.defaultDailyGoal,
    this.quizHistory = const [],
  });

  final Set<String> learnedWordIds;
  final Set<String> bookmarkedWordIds;
  final Set<String> masteredPairIds;
  final Set<String> bookmarkedPairIds;
  final List<String> recentlyStudiedWordIds;
  final int xp;
  final int streakDays;
  final String? lastStudyDate;
  final int todayStudiedCount;
  final int dailyGoal;
  final List<QuizResult> quizHistory;

  int get level => (xp ~/ AppConstants.xpPerLevel) + 1;

  int get xpIntoCurrentLevel => xp % AppConstants.xpPerLevel;

  double get levelProgress => xpIntoCurrentLevel / AppConstants.xpPerLevel;

  double get dailyGoalProgress =>
      dailyGoal <= 0 ? 1.0 : (todayStudiedCount / dailyGoal).clamp(0.0, 1.0);

  bool get dailyGoalMet => todayStudiedCount >= dailyGoal;

  int get totalMastered => learnedWordIds.length + masteredPairIds.length;

  double get averageQuizAccuracy {
    if (quizHistory.isEmpty) return 0;
    final sum = quizHistory.fold<double>(0, (acc, item) => acc + item.accuracy);
    return sum / quizHistory.length;
  }

  int get totalQuizzesTaken => quizHistory.length;

  int get bestQuizPercentage {
    if (quizHistory.isEmpty) return 0;
    var best = 0;
    for (final q in quizHistory) {
      if (q.percentage > best) best = q.percentage;
    }
    return best;
  }

  int get totalQuizCorrect =>
      quizHistory.fold<int>(0, (sum, item) => sum + item.correct);

  int get totalQuizQuestions =>
      quizHistory.fold<int>(0, (sum, item) => sum + item.total);

  UserProgress copyWith({
    Set<String>? learnedWordIds,
    Set<String>? bookmarkedWordIds,
    Set<String>? masteredPairIds,
    Set<String>? bookmarkedPairIds,
    List<String>? recentlyStudiedWordIds,
    int? xp,
    int? streakDays,
    String? lastStudyDate,
    int? todayStudiedCount,
    int? dailyGoal,
    List<QuizResult>? quizHistory,
  }) {
    return UserProgress(
      learnedWordIds: learnedWordIds ?? this.learnedWordIds,
      bookmarkedWordIds: bookmarkedWordIds ?? this.bookmarkedWordIds,
      masteredPairIds: masteredPairIds ?? this.masteredPairIds,
      bookmarkedPairIds: bookmarkedPairIds ?? this.bookmarkedPairIds,
      recentlyStudiedWordIds: recentlyStudiedWordIds ?? this.recentlyStudiedWordIds,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      todayStudiedCount: todayStudiedCount ?? this.todayStudiedCount,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      quizHistory: quizHistory ?? this.quizHistory,
    );
  }
}
