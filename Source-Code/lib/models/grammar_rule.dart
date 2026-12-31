class GrammarRule {
  const GrammarRule({
    required this.id,
    required this.title,
    required this.topic,
    required this.simpleRule,
    required this.explanation,
    required this.correctExample,
    required this.incorrectExample,
    required this.quickTip,
  });

  final String id;
  final String title;
  final String topic;
  final String simpleRule;
  final String explanation;
  final String correctExample;
  final String incorrectExample;
  final String quickTip;
}
