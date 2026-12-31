import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/word_card.dart';
import 'flashcards_screen.dart';
import 'word_detail_screen.dart';

/// Dedicated screen for structured Beginner, Intermediate, and Advanced
/// English vocabulary learning levels with progress bars and deck shortcuts.
class DifficultyLevelsScreen extends StatefulWidget {
  const DifficultyLevelsScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<DifficultyLevelsScreen> createState() => _DifficultyLevelsScreenState();
}

class _DifficultyLevelsScreenState extends State<DifficultyLevelsScreen> {
  DifficultyLevel? _selectedLevel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final level = _selectedLevel;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              level != null ? '${level.label} Level' : 'Difficulty Levels',
            ),
            leading: level != null
                ? IconButton(
                    tooltip: 'All levels',
                    onPressed: () => setState(() => _selectedLevel = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                : null,
            actions: [
              if (level != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      final words = widget.controller.wordsForDifficulty(level);
                      if (words.isEmpty) return;
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FlashcardsScreen(
                            controller: widget.controller,
                            words: words,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.style_rounded, size: 18),
                    label: const Text('Study'),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: level != null
                ? _buildLevelWords(context, level)
                : _buildLevelsOverview(context),
          ),
        );
      },
    );
  }

  Widget _buildLevelsOverview(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = {
      DifficultyLevel.beginner: (
        icon: Icons.eco_rounded,
        gradient: AppColors.tealGradient,
        color: AppColors.teal,
        subtitle: 'Clear, practical words for everyday confidence.',
      ),
      DifficultyLevel.intermediate: (
        icon: Icons.trending_up_rounded,
        gradient: AppColors.heroGradient,
        color: AppColors.indigo,
        subtitle: 'Sharper academic, business, and expressive terms.',
      ),
      DifficultyLevel.advanced: (
        icon: Icons.workspace_premium_rounded,
        gradient: AppColors.amberGradient,
        color: AppColors.amber,
        subtitle: 'Nuanced, literary, and high-impact vocabulary.',
      ),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        FadeSlideIn(
          child: Text(
            'Choose a learning level that matches your pace and progress upward.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
        ),
        const SizedBox(height: 18),
        for (int i = 0; i < DifficultyLevel.values.length; i++) ...[
          Builder(
            builder: (context) {
              final level = DifficultyLevel.values[i];
              final info = meta[level]!;
              final words = widget.controller.wordsForDifficulty(level);
              final learned = widget.controller.learnedCountForDifficulty(level);
              final mastery = widget.controller.difficultyMastery(level);
              final sample = words.take(3).map((w) => w.word).join(' • ');

              return FadeSlideIn(
                delayMs: i * 70,
                child: ScaleTap(
                  onTap: () => setState(() => _selectedLevel = level),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: info.gradient,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: info.color.withValues(alpha: 0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(info.icon, color: Colors.white, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    level.label,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '$learned of ${words.length} words learned',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.88),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${(mastery * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          info.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          sample,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AnimatedProgressBar(
                          value: mastery,
                          height: 7,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.24),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () {
                                if (words.isEmpty) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FlashcardsScreen(
                                      controller: widget.controller,
                                      words: words,
                                    ),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: info.color,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                              icon: const Icon(Icons.style_rounded, size: 17),
                              label: const Text('Flashcards', style: TextStyle(fontSize: 13)),
                            ),
                            const Spacer(),
                            const Row(
                              children: [
                                Text(
                                  'Explore words',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildLevelWords(BuildContext context, DifficultyLevel level) {
    final words = widget.controller.wordsForDifficulty(level);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: words.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final word = words[index];
        return WordCard(
          word: word,
          isLearned: widget.controller.isWordLearned(word.id),
          isBookmarked: widget.controller.isWordBookmarked(word.id),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WordDetailScreen(
                  controller: widget.controller,
                  word: word,
                  wordList: words,
                ),
              ),
            );
          },
          onToggleBookmark: () => widget.controller.toggleWordBookmark(word.id),
          onToggleLearned: () => widget.controller.toggleWordLearned(word.id),
        );
      },
    );
  }
}
