import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../providers/wordwise_controller.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.controller});

  final WordWiseController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizMode _selectedMode = QuizMode.mixed;
  List<QuizQuestion>? _questions;
  int _currentIndex = 0;
  int _correctCount = 0;
  String? _selectedOption;
  QuizResult? _completedResult;

  void _startQuiz(QuizMode mode) {
    setState(() {
      _selectedMode = mode;
      _questions = widget.controller.createQuiz(mode, count: 8);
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
        subtitle: 'Definitions, synonyms, and tricky word pairs together.',
        color: scheme.primary,
      ),
      (
        mode: QuizMode.vocabulary,
        icon: Icons.menu_book_rounded,
        title: 'Vocabulary Drill',
        subtitle: 'Test meanings and synonyms across curated English words.',
        color: const Color(0xFF0D9488),
      ),
      (
        mode: QuizMode.confused,
        icon: Icons.compare_arrows_rounded,
        title: 'Confused Words Check',
        subtitle: 'Pick the right word in real sentences (affect vs. effect).',
        color: const Color(0xFFD97706),
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
            'Short 8-question sessions with instant explanations and XP.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 22),
          for (final item in modes) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _startQuiz(item.mode),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(item.icon, color: item.color, size: 26),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.play_arrow_rounded, color: item.color),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_currentIndex + 1) / questions.length,
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_currentIndex + 1}/${questions.length}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  Text(
                    question.subtitle.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        question.prompt,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final option in question.options) ...[
                    _OptionButton(
                      label: option,
                      answered: answered,
                      isSelected: _selectedOption == option,
                      isCorrect: option == question.correctAnswer,
                      onTap: () => _selectOption(option),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (answered) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? const Color(0xFF0D9488).withValues(alpha: 0.12)
                            : scheme.errorContainer.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCorrect ? 'Correct! +10 XP' : 'Keep learning!',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isCorrect ? const Color(0xFF0D9488) : scheme.error,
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
                  ],
                ],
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
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: (greatScore ? scheme.secondary : scheme.primary).withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  greatScore ? Icons.emoji_events_rounded : Icons.trending_up_rounded,
                  size: 44,
                  color: greatScore ? scheme.secondary : scheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                greatScore ? 'Awesome work!' : 'Good practice!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'You scored ${result.correct} out of ${result.total} (${result.percentage}%)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              Chip(
                avatar: Icon(Icons.bolt_rounded, color: scheme.tertiary, size: 18),
                label: Text(
                  '+${result.xpEarned} XP earned',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _startQuiz(_selectedMode),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Try another round'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _exitQuiz,
                  child: const Text('Choose another mode'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.answered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color bg = Theme.of(context).cardTheme.color ?? scheme.surface;
    Color border = scheme.outlineVariant.withValues(alpha: 0.6);
    IconData? trailing;
    Color? trailingColor;

    if (answered) {
      if (isCorrect) {
        bg = const Color(0xFF0D9488).withValues(alpha: 0.14);
        border = const Color(0xFF0D9488);
        trailing = Icons.check_circle_rounded;
        trailingColor = const Color(0xFF0D9488);
      } else if (isSelected) {
        bg = scheme.errorContainer.withValues(alpha: 0.7);
        border = scheme.error;
        trailing = Icons.cancel_rounded;
        trailingColor = scheme.error;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: answered && (isCorrect || isSelected) ? 1.5 : 1),
          ),
          child: Row(
            children: [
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
      ),
    );
  }
}
