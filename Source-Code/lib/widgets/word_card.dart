import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../services/pronunciation_service.dart';
import '../theme/app_theme.dart';
import 'animated_widgets.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.isLearned,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
    required this.onToggleLearned,
  });

  final VocabWord word;
  final bool isLearned;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleLearned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final difficultyColor = switch (word.difficulty) {
      DifficultyLevel.beginner => AppColors.teal,
      DifficultyLevel.intermediate => AppColors.indigo,
      DifficultyLevel.advanced => AppColors.amber,
    };

    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF171A29) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isLearned
                ? AppColors.teal.withValues(alpha: 0.45)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : scheme.outlineVariant.withValues(alpha: 0.3)),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.25)
                  : scheme.primary.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              word.word,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                            ),
                          ),
                          if (isLearned) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.teal,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${word.pronunciation}  •  ${word.partOfSpeech}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Pronounce word',
                  onPressed: () => PronunciationService.instance.speak(word.word),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.indigo,
                    size: 21,
                  ),
                ),
                IconButton(
                  tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
                  onPressed: onToggleBookmark,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      key: ValueKey(isBookmarked),
                      color: isBookmarked ? AppColors.amber : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              word.definition,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Simple: ${word.simpleMeaning}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _TagChip(label: word.difficulty.label, color: difficultyColor),
                const SizedBox(width: 8),
                _TagChip(label: word.category.label, color: AppColors.violet),
                const Spacer(),
                TextButton.icon(
                  onPressed: onToggleLearned,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: isLearned ? AppColors.teal : scheme.primary,
                  ),
                  icon: Icon(
                    isLearned ? Icons.verified_rounded : Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: Text(isLearned ? 'Learned' : 'Mark learned'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
