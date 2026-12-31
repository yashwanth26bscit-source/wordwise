import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wordwise/data/confused_data.dart';
import 'package:wordwise/data/vocab_data.dart';
import 'package:wordwise/models/quiz_question.dart';
import 'package:wordwise/services/quiz_generator.dart';
import 'package:wordwise/utils/text_utils.dart';

void main() {
  group('QuizGenerator', () {
    final generator = QuizGenerator(random: Random(42));

    test('generates requested number of mixed quiz questions', () {
      final questions = generator.generate(
        mode: QuizMode.mixed,
        words: kVocabWords,
        pairs: kConfusedPairs,
        count: 8,
      );
      expect(questions.length, 8);
      for (final q in questions) {
        expect(q.options.contains(q.correctAnswer), isTrue);
        expect(q.options.length, greaterThanOrEqualTo(2));
      }
    });

    test('generates only confused word questions in confused mode', () {
      final questions = generator.generate(
        mode: QuizMode.confused,
        words: kVocabWords,
        pairs: kConfusedPairs,
        count: 6,
      );
      expect(questions.length, 6);
      expect(
        questions.every((q) => q.type == QuizQuestionType.confusedFillBlank),
        isTrue,
      );
    });

    test('generates 4-option multiple-choice grammar questions in grammar mode', () {
      final questions = generator.generate(
        mode: QuizMode.grammar,
        words: kVocabWords,
        pairs: kConfusedPairs,
        count: 5,
      );
      expect(questions.length, 5);
      for (final q in questions) {
        expect(q.type, QuizQuestionType.grammarRule);
        expect(q.options.length, 4);
        expect(q.options.contains(q.correctAnswer), isTrue);
      }
    });
  });

  group('TextUtils', () {
    test('isYesterday detects consecutive dates', () {
      expect(TextUtils.isYesterday('2026-12-30', '2026-12-31'), isTrue);
      expect(TextUtils.isYesterday('2026-12-29', '2026-12-31'), isFalse);
      expect(TextUtils.isYesterday(null, '2026-12-31'), isFalse);
    });
  });
}
