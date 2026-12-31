import 'dart:math';

import '../models/confused_pair.dart';
import '../models/quiz_question.dart';
import '../models/vocab_word.dart';

class QuizGenerator {
  QuizGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<QuizQuestion> generate({
    required QuizMode mode,
    required List<VocabWord> words,
    required List<ConfusedPair> pairs,
    int count = 8,
  }) {
    final questions = <QuizQuestion>[];

    if (mode == QuizMode.vocabulary || mode == QuizMode.mixed) {
      final shuffledWords = List<VocabWord>.from(words)..shuffle(_random);
      for (final word in shuffledWords) {
        final useSynonym = _random.nextBool() && word.synonyms.isNotEmpty;
        if (useSynonym) {
          questions.add(_buildSynonymQuestion(word, words));
        } else {
          questions.add(_buildDefinitionQuestion(word, words));
        }
      }
    }

    if (mode == QuizMode.confused || mode == QuizMode.mixed) {
      final shuffledPairs = List<ConfusedPair>.from(pairs)..shuffle(_random);
      for (final pair in shuffledPairs) {
        questions.add(_buildConfusedQuestion(pair));
      }
    }

    questions.shuffle(_random);
    if (questions.length <= count) return questions;
    return questions.sublist(0, count);
  }

  QuizQuestion _buildDefinitionQuestion(VocabWord target, List<VocabWord> pool) {
    final distractors = pool
        .where((w) => w.id != target.id)
        .map((w) => w.word)
        .toList()
      ..shuffle(_random);
    final options = <String>[target.word, ...distractors.take(3)]..shuffle(_random);

    return QuizQuestion(
      id: 'def_${target.id}',
      type: QuizQuestionType.definition,
      prompt: target.definition,
      subtitle: 'Choose the matching word (${target.partOfSpeech})',
      options: options,
      correctAnswer: target.word,
      explanation: '"${target.word}" means: ${target.definition}',
    );
  }

  QuizQuestion _buildSynonymQuestion(VocabWord target, List<VocabWord> pool) {
    final answer = target.synonyms.first;
    final distractors = <String>[];
    final otherWords = List<VocabWord>.from(pool)..shuffle(_random);
    for (final w in otherWords) {
      if (w.id == target.id) continue;
      for (final syn in w.synonyms) {
        if (syn != answer && !distractors.contains(syn)) {
          distractors.add(syn);
          break;
        }
      }
      if (distractors.length == 3) break;
    }
    final options = <String>[answer, ...distractors.take(3)]..shuffle(_random);

    return QuizQuestion(
      id: 'syn_${target.id}',
      type: QuizQuestionType.synonym,
      prompt: 'Which word is closest in meaning to "${target.word}"?',
      subtitle: 'Synonym match • ${target.pronunciation}',
      options: options,
      correctAnswer: answer,
      explanation: '"${target.word}" is a synonym of "$answer". Example: ${target.example}',
    );
  }

  QuizQuestion _buildConfusedQuestion(ConfusedPair pair) {
    final options = List<String>.from(pair.options)..shuffle(_random);
    return QuizQuestion(
      id: 'cp_${pair.id}',
      type: QuizQuestionType.confusedFillBlank,
      prompt: pair.quickCheckSentence,
      subtitle: 'Confused pair: ${pair.title}',
      options: options,
      correctAnswer: pair.quickCheckAnswer,
      explanation: '${pair.quickCheckExplanation} Tip: ${pair.memoryTrick}',
    );
  }
}
