class ConfusedItem {
  const ConfusedItem({
    required this.word,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
  });

  final String word;
  final String partOfSpeech;
  final String meaning;
  final String example;
}

class ConfusedPair {
  const ConfusedPair({
    required this.id,
    required this.title,
    required this.items,
    required this.memoryTrick,
    required this.quickCheckSentence,
    required this.quickCheckAnswer,
    required this.quickCheckExplanation,
    required this.category,
  });

  final String id;
  final String title;
  final List<ConfusedItem> items;
  final String memoryTrick;
  final String quickCheckSentence;
  final String quickCheckAnswer;
  final String quickCheckExplanation;
  final String category;

  List<String> get options => items.map((item) => item.word).toList(growable: false);
}
