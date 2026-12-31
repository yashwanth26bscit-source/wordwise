enum QuizMode {
  mixed('Mixed Challenge'),
  vocabulary('Vocabulary'),
  confused('Confused Words'),
  grammar('Grammar');

  const QuizMode(this.label);
  final String label;
}

enum QuizQuestionType {
  definition,
  synonym,
  confusedFillBlank,
  grammarRule,
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.subtitle,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  final String id;
  final QuizQuestionType type;
  final String prompt;
  final String subtitle;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
}

class QuizResult {
  const QuizResult({
    required this.mode,
    required this.correct,
    required this.total,
    required this.xpEarned,
    required this.completedAt,
  });

  final QuizMode mode;
  final int correct;
  final int total;
  final int xpEarned;
  final DateTime completedAt;

  double get accuracy => total == 0 ? 0 : correct / total;

  int get percentage => (accuracy * 100).round();

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'correct': correct,
        'total': total,
        'xpEarned': xpEarned,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String? ?? QuizMode.mixed.name;
    return QuizResult(
      mode: QuizMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => QuizMode.mixed,
      ),
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
