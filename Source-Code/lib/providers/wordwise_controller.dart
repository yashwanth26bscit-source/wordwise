import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/confused_data.dart';
import '../data/grammar_data.dart';
import '../data/vocab_data.dart';
import '../models/confused_pair.dart';
import '../models/learning_reminder.dart';
import '../models/quiz_question.dart';
import '../models/user_profile.dart';
import '../models/user_progress.dart';
import '../models/vocab_word.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/quiz_generator.dart';
import '../services/storage_service.dart';
import '../utils/text_utils.dart';

class WordWiseController extends ChangeNotifier {
  WordWiseController({
    StorageService? storage,
    AuthService? authService,
    CloudSyncService? cloudSync,
    QuizGenerator? quizGenerator,
    List<VocabWord>? words,
    List<ConfusedPair>? pairs,
  })  : _storage = storage ?? StorageService(),
        _authService = authService ?? AuthService(),
        _cloudSync = cloudSync ?? CloudSyncService(),
        _quizGenerator = quizGenerator ?? QuizGenerator(),
        words = words ?? kVocabWords,
        pairs = pairs ?? kConfusedPairs;

  final StorageService _storage;
  final AuthService _authService;
  final CloudSyncService _cloudSync;
  final QuizGenerator _quizGenerator;
  final List<VocabWord> words;
  final List<ConfusedPair> pairs;

  UserProgress _progress = const UserProgress();
  UserProfile? _currentUser;
  LearningReminder _reminder = const LearningReminder();
  ThemeMode _themeMode = ThemeMode.system;
  CloudSyncState _syncState = CloudSyncState.offlineLocal;
  DateTime? _lastSyncedAt;
  String? _lastSyncMessage;
  bool _isLoaded = false;

  UserProgress get progress => _progress;
  UserProfile? get currentUser => _currentUser;
  LearningReminder get reminder => _reminder;
  CloudSyncService get cloudSync => _cloudSync;
  CloudSyncState get syncState => _syncState;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get lastSyncMessage => _lastSyncMessage;
  bool get isSignedIn => _currentUser != null;
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  /// Deterministic daily featured word for a given calendar [date].
  VocabWord wordForDate(DateTime date) {
    if (words.isEmpty) {
      throw StateError('Vocabulary list cannot be empty');
    }
    final daySeed = date.year * 372 + date.month * 31 + date.day;
    return words[daySeed % words.length];
  }

  /// Deterministic daily featured word based on today's calendar date.
  VocabWord get wordOfTheDay => wordForDate(DateTime.now());

  /// Returns the previous [days] calendar days paired with their daily word.
  List<({DateTime date, VocabWord word})> pastDailyWords({int days = 7}) {
    final today = DateTime.now();
    return List.generate(days, (i) {
      final date = DateTime(today.year, today.month, today.day - (i + 1));
      return (date: date, word: wordForDate(date));
    });
  }

  /// Deterministic list of 5 daily words for the Home Dashboard carousel.
  List<VocabWord> get dailyWords {
    if (words.isEmpty) return const [];
    final now = DateTime.now();
    final daySeed = now.year * 372 + now.month * 31 + now.day;
    final count = words.length < 5 ? words.length : 5;
    return List.generate(
      count,
      (i) => words[(daySeed + i * 3) % words.length],
    );
  }

  /// Most recently studied vocabulary words (most recent first).
  List<VocabWord> get recentlyStudiedWords {
    final map = {for (final w in words) w.id: w};
    return _progress.recentlyStudiedWordIds
        .map((id) => map[id])
        .whereType<VocabWord>()
        .toList(growable: false);
  }

  /// Deterministic featured confused pair based on calendar day.
  ConfusedPair get pairOfTheDay {
    final now = DateTime.now();
    final daySeed = now.year * 372 + now.month * 31 + now.day;
    return pairs[daySeed % pairs.length];
  }

  Future<void> initialize() async {
    _progress = await _storage.loadProgress();
    _currentUser = await _storage.loadUserProfile();
    _reminder = await _storage.loadReminder();
    _themeMode = await _storage.loadThemeMode();
    _syncState = _cloudSync.isRemoteConfigured
        ? CloudSyncState.idle
        : CloudSyncState.offlineLocal;
    _isLoaded = true;
    notifyListeners();
  }

  Future<CloudSyncResult> syncWithCloud() async {
    _syncState = CloudSyncState.syncing;
    notifyListeners();

    final result = await _cloudSync.syncNow(
      user: _currentUser,
      progress: _progress,
      reminder: _reminder,
    );
    _lastSyncedAt = result.syncedAt;
    _lastSyncMessage = result.message;
    _syncState = result.success
        ? (result.isRemote ? CloudSyncState.synced : CloudSyncState.offlineLocal)
        : CloudSyncState.error;
    notifyListeners();
    return result;
  }

  Future<void> updateReminder(LearningReminder reminder) async {
    _reminder = reminder;
    notifyListeners();
    await _storage.saveReminder(reminder);
  }

  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    if (result.success && result.profile != null) {
      _currentUser = result.profile;
      notifyListeners();
      await _storage.saveUserProfile(result.profile!);
    }
    return result;
  }

  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _authService.login(
      email: email,
      password: password,
    );
    if (result.success && result.profile != null) {
      _currentUser = result.profile;
      notifyListeners();
      await _storage.saveUserProfile(result.profile!);
    }
    return result;
  }

  Future<void> continueAsGuest() async {
    final profile = UserProfile(
      name: 'Guest Learner',
      email: 'Offline guest session',
      isGuest: true,
      signedInAt: DateTime.now(),
    );
    _currentUser = profile;
    notifyListeners();
    await _storage.saveUserProfile(profile);
  }

  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
    await _storage.clearUserProfile();
  }

  Future<void> updateProfileName(String name) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) return;
    final base = _currentUser ??
        UserProfile(
          name: trimmed,
          email: 'Offline guest session',
          isGuest: true,
          signedInAt: DateTime.now(),
        );
    final updated = UserProfile(
      name: trimmed,
      email: base.email,
      isGuest: base.isGuest,
      signedInAt: base.signedInAt,
    );
    _currentUser = updated;
    notifyListeners();
    await _storage.saveUserProfile(updated);
  }

  bool isWordLearned(String wordId) => _progress.learnedWordIds.contains(wordId);
  bool isWordBookmarked(String wordId) => _progress.bookmarkedWordIds.contains(wordId);
  bool isPairMastered(String pairId) => _progress.masteredPairIds.contains(pairId);
  bool isPairBookmarked(String pairId) => _progress.bookmarkedPairIds.contains(pairId);

  List<VocabWord> get bookmarkedWords =>
      words.where((w) => _progress.bookmarkedWordIds.contains(w.id)).toList(growable: false);

  List<ConfusedPair> get bookmarkedPairs =>
      pairs.where((p) => _progress.bookmarkedPairIds.contains(p.id)).toList(growable: false);

  Future<void> toggleWordLearned(String wordId) async {
    final learned = Set<String>.from(_progress.learnedWordIds);
    final adding = !learned.contains(wordId);
    if (adding) {
      learned.add(wordId);
      final recent = [
        wordId,
        ..._progress.recentlyStudiedWordIds.where((id) => id != wordId),
      ].take(12).toList();
      _progress = _recordStudyAction(
        _progress.copyWith(
          learnedWordIds: learned,
          recentlyStudiedWordIds: recent,
          xp: _progress.xp + AppConstants.xpLearnWord,
        ),
      );
    } else {
      learned.remove(wordId);
      _progress = _progress.copyWith(learnedWordIds: learned);
    }
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> markWordViewed(String wordId) async {
    final recent = [
      wordId,
      ..._progress.recentlyStudiedWordIds.where((id) => id != wordId),
    ].take(12).toList();
    _progress = _progress.copyWith(recentlyStudiedWordIds: recent);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> toggleWordBookmark(String wordId) async {
    final bookmarks = Set<String>.from(_progress.bookmarkedWordIds);
    if (bookmarks.contains(wordId)) {
      bookmarks.remove(wordId);
    } else {
      bookmarks.add(wordId);
    }
    _progress = _progress.copyWith(bookmarkedWordIds: bookmarks);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> togglePairMastered(String pairId) async {
    final mastered = Set<String>.from(_progress.masteredPairIds);
    final adding = !mastered.contains(pairId);
    if (adding) {
      mastered.add(pairId);
      _progress = _recordStudyAction(
        _progress.copyWith(
          masteredPairIds: mastered,
          xp: _progress.xp + AppConstants.xpMasterPair,
        ),
      );
    } else {
      mastered.remove(pairId);
      _progress = _progress.copyWith(masteredPairIds: mastered);
    }
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> togglePairBookmark(String pairId) async {
    final bookmarks = Set<String>.from(_progress.bookmarkedPairIds);
    if (bookmarks.contains(pairId)) {
      bookmarks.remove(pairId);
    } else {
      bookmarks.add(pairId);
    }
    _progress = _progress.copyWith(bookmarkedPairIds: bookmarks);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  List<QuizQuestion> createQuiz(QuizMode mode, {int count = AppConstants.defaultQuizLength}) {
    return _quizGenerator.generate(
      mode: mode,
      words: words,
      pairs: pairs,
      grammarRules: kGrammarRules,
      count: count,
    );
  }

  Future<QuizResult> recordQuizResult({
    required QuizMode mode,
    required int correct,
    required int total,
  }) async {
    final isPerfect = total > 0 && correct == total;
    final xpEarned = (correct * AppConstants.xpQuizCorrect) +
        (isPerfect ? AppConstants.xpQuizPerfectBonus : 0);
    final result = QuizResult(
      mode: mode,
      correct: correct,
      total: total,
      xpEarned: xpEarned,
      completedAt: DateTime.now(),
    );
    final updatedHistory = [result, ..._progress.quizHistory].take(25).toList();
    _progress = _recordStudyAction(
      _progress.copyWith(
        xp: _progress.xp + xpEarned,
        quizHistory: updatedHistory,
      ),
    );
    notifyListeners();
    await _storage.saveProgress(_progress);
    return result;
  }

  Future<void> updateDailyGoal(int goal) async {
    final clamped = goal.clamp(AppConstants.minDailyGoal, AppConstants.maxDailyGoal);
    _progress = _progress.copyWith(dailyGoal: clamped);
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> resetProgress() async {
    await _storage.clearProgress();
    _progress = UserProgress(dailyGoal: _progress.dailyGoal);
    notifyListeners();
  }

  UserProgress _recordStudyAction(UserProgress base) {
    final today = TextUtils.todayKey();
    int nextStreak = base.streakDays;
    if (base.lastStudyDate == today) {
      nextStreak = nextStreak == 0 ? 1 : nextStreak;
    } else if (TextUtils.isYesterday(base.lastStudyDate, today)) {
      nextStreak = nextStreak + 1;
    } else {
      nextStreak = 1;
    }
    return base.copyWith(
      streakDays: nextStreak,
      lastStudyDate: today,
      todayStudiedCount: base.todayStudiedCount + 1,
    );
  }

  double categoryMastery(WordCategory category) {
    final inCategory = words.where((w) => w.category == category).toList();
    if (inCategory.isEmpty) return 0;
    final learned = inCategory.where((w) => _progress.learnedWordIds.contains(w.id)).length;
    return learned / inCategory.length;
  }

  List<VocabWord> wordsForDifficulty(DifficultyLevel level) =>
      words.where((w) => w.difficulty == level).toList(growable: false);

  int learnedCountForDifficulty(DifficultyLevel level) => words
      .where((w) => w.difficulty == level && _progress.learnedWordIds.contains(w.id))
      .length;

  double difficultyMastery(DifficultyLevel level) {
    final inLevel = wordsForDifficulty(level);
    if (inLevel.isEmpty) return 0;
    return learnedCountForDifficulty(level) / inLevel.length;
  }
}
