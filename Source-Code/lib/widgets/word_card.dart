import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';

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
    final difficultyColor = switch (word.difficulty) {
      DifficultyLevel.beginner => const Color(0xFF0D9488),
      DifficultyLevel.intermediate => const Color(0xFF4F46E5),
      DifficultyLevel.advanced => const Color(0xFFD97706),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            if (isLearned) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.check_circle_rounded,
                                color: scheme.secondary,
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
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isBookmarked ? scheme.tertiary : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                word.definition,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _TagChip(
                    label: word.difficulty.label,
                    color: difficultyColor,
                  ),
                  const SizedBox(width: 8),
                  _TagChip(
                    label: word.category.label,
                    color: scheme.primary,
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: onToggleLearned,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: isLearned ? scheme.secondary : scheme.primary,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
