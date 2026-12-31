import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';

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
        gradient: AppColors.heroGradient,
      ),
      (
        mode: QuizMode.vocabulary,
        icon: Icons.menu_book_rounded,
        title: 'Vocabulary Drill',
        subtitle: 'Test meanings and synonyms across curated English words.',
        gradient: AppColors.tealGradient,
      ),
      (
        mode: QuizMode.confused,
        icon: Icons.compare_arrows_rounded,
        title: 'Confused Words Check',
        subtitle: 'Pick the right word in real sentences (affect vs. effect).',
        gradient: AppColors.amberGradient,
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
                  'Short 8-question sessions with instant explanations and XP.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          for (int i = 0; i < modes.length; i++) ...[
            FadeSlideIn(
              delayMs: 80 + i * 70,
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
                const SizedBox(width: 12),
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
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 110),
          child: FadeSlideIn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedProgressRing(
                  progress: result.accuracy,
                  color: ringColor,
                  size: 120,
                  strokeWidth: 10,
                  center: Text(
                    '${result.percentage}%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: ringColor,
                        ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  greatScore ? 'Awesome work!' : 'Good practice!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You scored ${result.correct} out of ${result.total}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: answered && (isCorrect || isSelected) ? 1.8 : 1),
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
    );
  }
}
