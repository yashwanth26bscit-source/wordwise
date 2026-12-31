import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import 'practice_screen.dart';

class _AnsweredRecord {
  const _AnsweredRecord({
    required this.question,
    required this.selectedAnswer,
  });

  final QuizQuestion question;
  final String selectedAnswer;

  bool get isCorrect => selectedAnswer == question.correctAnswer;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.controller});

  final WordWiseController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizMode _selectedMode = QuizMode.mixed;
  int _questionCount = 8;
  List<QuizQuestion>? _questions;
  final List<_AnsweredRecord> _answers = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  String? _selectedOption;
  QuizResult? _completedResult;

  void _startQuiz(QuizMode mode) {
    setState(() {
      _selectedMode = mode;
      _questions = widget.controller.createQuiz(mode, count: _questionCount);
      _answers.clear();
      _currentIndex = 0;
      _correctCount = 0;
      _selectedOption = null;
      _completedResult = null;
    });
  }

  void _selectOption(String option) {
    if (_selectedOption != null || _questions == null) return;
    final question = _questions![_currentIndex];
    final correct = option == question.correctAnswer;
    setState(() {
      _selectedOption = option;
      _answers.add(_AnsweredRecord(question: question, selectedAnswer: option));
      if (correct) _correctCount++;
    });
  }

  Future<void> _nextQuestion() async {
    final questions = _questions;
    if (questions == null) return;
    if (_currentIndex + 1 < questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    } else {
      final result = await widget.controller.recordQuizResult(
        mode: _selectedMode,
        correct: _correctCount,
        total: questions.length,
      );
      if (mounted) {
        setState(() {
          _completedResult = result;
        });
      }
    }
  }

  void _exitQuiz() {
    setState(() {
      _questions = null;
      _answers.clear();
      _completedResult = null;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_completedResult != null) {
      return _buildSummary(context, _completedResult!);
    }
    if (_questions != null && _questions!.isNotEmpty) {
      return _buildActiveQuiz(context, _questions!);
    }
    return _buildModePicker(context);
  }

  Widget _buildModePicker(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final modes = [
      (
        mode: QuizMode.mixed,
        icon: Icons.auto_awesome_rounded,
        title: 'Mixed Challenge',
        subtitle: 'Vocabulary, synonyms, confused pairs & grammar together.',
        gradient: AppColors.heroGradient,
      ),
      (
        mode: QuizMode.vocabulary,
        icon: Icons.menu_book_rounded,
        title: 'Vocabulary Drill',
        subtitle: 'Multiple-choice meanings and synonyms across curated words.',
        gradient: AppColors.tealGradient,
      ),
      (
        mode: QuizMode.confused,
        icon: Icons.compare_arrows_rounded,
        title: 'Confused Words Check',
        subtitle: 'Pick the right word in real sentences (affect vs. effect).',
        gradient: AppColors.amberGradient,
      ),
      (
        mode: QuizMode.grammar,
        icon: Icons.spellcheck_rounded,
        title: 'Grammar Essentials',
        subtitle: 'Spot the grammatically accurate sentence across core rules.',
        gradient: AppColors.violetGradient,
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiz Arena',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Multiple-choice drills with instant explanations, review, and XP.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quiz length selector
          FadeSlideIn(
            delayMs: 40,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Text(
                      'Questions',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 8,
                      children: [5, 8, 12].map((count) {
                        return ChoiceChip(
                          label: Text('$count Qs'),
                          selected: _questionCount == count,
                          onSelected: (_) => setState(() => _questionCount = count),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          for (int i = 0; i < modes.length; i++) ...[
            FadeSlideIn(
              delayMs: 80 + i * 60,
              child: ScaleTap(
                onTap: () => _startQuiz(modes[i].mode),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: modes[i].gradient,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: modes[i].gradient.colors.first.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(modes[i].icon, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              modes[i].title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              modes[i].subtitle,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          FadeSlideIn(
            delayMs: 340,
            child: ScaleTap(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PracticeScreen(controller: widget.controller),
                  ),
                );
              },
              child: Card(
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.indigo.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.extension_rounded, color: AppColors.indigo),
                  ),
                  title: const Text(
                    'Practice Lab',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Fill in the Blank, Word Matching & Synonym Sprint'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveQuiz(BuildContext context, List<QuizQuestion> questions) {
    final scheme = Theme.of(context).colorScheme;
    final question = questions[_currentIndex];
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == question.correctAnswer;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: _exitQuiz,
                  icon: const Icon(Icons.close_rounded),
                ),
                Expanded(
                  child: AnimatedProgressBar(
                    value: (_currentIndex + 1) / questions.length,
                    height: 9,
                    color: AppColors.indigo,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$_correctCount/${_currentIndex + (answered ? 1 : 0)}',
                    style: const TextStyle(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_currentIndex + 1}/${questions.length}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: ListView(
                  key: ValueKey(question.id),
                  children: [
                    Text(
                      question.subtitle.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Text(
                          question.prompt,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.38,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (int i = 0; i < question.options.length; i++) ...[
                      _OptionButton(
                        letter: String.fromCharCode(65 + i),
                        label: question.options[i],
                        answered: answered,
                        isSelected: _selectedOption == question.options[i],
                        isCorrect: question.options[i] == question.correctAnswer,
                        onTap: () => _selectOption(question.options[i]),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (answered) ...[
                      const SizedBox(height: 8),
                      FadeSlideIn(
                        durationMs: 240,
                        offsetY: 8,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? AppColors.teal.withValues(alpha: 0.14)
                                : scheme.errorContainer.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCorrect ? 'Correct! +10 XP' : 'Keep learning!',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: isCorrect ? AppColors.teal : scheme.error,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                question.explanation,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (answered)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _nextQuestion,
                  child: Text(
                    _currentIndex + 1 < questions.length ? 'Next question' : 'See results',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, QuizResult result) {
    final scheme = Theme.of(context).colorScheme;
    final greatScore = result.percentage >= 75;
    final ringColor = greatScore ? AppColors.teal : AppColors.indigo;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
        children: [
          FadeSlideIn(
            child: Column(
              children: [
                AnimatedProgressRing(
                  progress: result.accuracy,
                  color: ringColor,
                  size: 112,
                  strokeWidth: 10,
                  center: Text(
                    '${result.percentage}%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: ringColor,
                        ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  greatScore ? 'Awesome work!' : 'Good practice!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'You scored ${result.correct} out of ${result.total}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: AppColors.amberGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '+${result.xpEarned} XP earned',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _exitQuiz,
                        child: const Text('Modes'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () => _startQuiz(_selectedMode),
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Play again'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Answer review',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < _answers.length; i++) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _answers[i].isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: _answers[i].isCorrect ? AppColors.teal : scheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Question ${i + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _answers[i].question.prompt,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your answer: ${_answers[i].selectedAnswer}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _answers[i].isCorrect ? AppColors.teal : scheme.error,
                      ),
                    ),
                    if (!_answers[i].isCorrect)
                      Text(
                        'Correct answer: ${_answers[i].question.correctAnswer}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.teal,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      _answers[i].question.explanation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.letter,
    required this.label,
    required this.answered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool answered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color bg = Theme.of(context).cardTheme.color ?? scheme.surface;
    Color border = scheme.outlineVariant.withValues(alpha: 0.45);
    IconData? trailing;
    Color? trailingColor;

    if (answered) {
      if (isCorrect) {
        bg = AppColors.teal.withValues(alpha: 0.14);
        border = AppColors.teal;
        trailing = Icons.check_circle_rounded;
        trailingColor = AppColors.teal;
      } else if (isSelected) {
        bg = scheme.errorContainer.withValues(alpha: 0.7);
        border = scheme.error;
        trailing = Icons.cancel_rounded;
        trailingColor = scheme.error;
      }
    }

    return ScaleTap(
      onTap: answered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: answered && (isCorrect || isSelected) ? 1.8 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (trailing != null) Icon(trailing, color: trailingColor, size: 22),
          ],
        ),
      ),
    );
  }
}
