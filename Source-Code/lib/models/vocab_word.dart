enum DifficultyLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const DifficultyLevel(this.label);
  final String label;
}

enum WordCategory {
  academic('Academic'),
  everyday('Everyday'),
  business('Business'),
  literary('Literary'),
  communication('Communication');

  const WordCategory(this.label);
  final String label;
}

class VocabWord {
  const VocabWord({
    required this.id,
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    required this.synonyms,
    required this.antonyms,
    required this.memoryTip,
    required this.category,
    required this.difficulty,
  });

  final String id;
  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String definition;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
  final String memoryTip;
  final WordCategory category;
  final DifficultyLevel difficulty;

  /// Short, beginner-friendly explanation derived from the word's synonyms or definition.
  String get simpleMeaning {
    if (synonyms.isNotEmpty) {
      final joined = synonyms.take(2).join(' or ');
      return 'Basically means "$joined" — used as a $partOfSpeech.';
    }
    return definition;
  }
}
