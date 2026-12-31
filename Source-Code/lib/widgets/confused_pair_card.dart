import 'package:material_ui/material_ui.dart';

import '../models/confused_pair.dart';

class ConfusedPairCard extends StatefulWidget {
  const ConfusedPairCard({
    super.key,
    required this.pair,
    required this.isMastered,
    required this.isBookmarked,
    required this.onToggleMastered,
    required this.onToggleBookmark,
  });

  final ConfusedPair pair;
  final bool isMastered;
  final bool isBookmarked;
  final VoidCallback onToggleMastered;
  final VoidCallback onToggleBookmark;

  @override
  State<ConfusedPairCard> createState() => _ConfusedPairCardState();
}

class _ConfusedPairCardState extends State<ConfusedPairCard> {
  String? _selectedAnswer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pair = widget.pair;
    final answered = _selectedAnswer != null;
    final isCorrect = _selectedAnswer == pair.quickCheckAnswer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              pair.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          if (widget.isMastered) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.verified_rounded, color: scheme.secondary, size: 18),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pair.category,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: widget.isBookmarked ? 'Remove bookmark' : 'Bookmark pair',
                  onPressed: widget.onToggleBookmark,
                  icon: Icon(
                    widget.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: widget.isBookmarked ? scheme.tertiary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in pair.items) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.word,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.partOfSpeech,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item.meaning, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(
                      '"${item.example}"',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                ),
              ),
            ],
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, size: 18, color: scheme.tertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pair.memoryTrick,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'QUICK CHECK',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              pair.quickCheckSentence,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pair.options.map((option) {
                final selected = _selectedAnswer == option;
                final isRightOption = option == pair.quickCheckAnswer;
                Color? bg;
                if (answered) {
                  if (isRightOption) {
                    bg = const Color(0xFF0D9488).withValues(alpha: 0.18);
                  } else if (selected) {
                    bg = scheme.errorContainer;
                  }
                }
                return ChoiceChip(
                  label: Text(option),
                  selected: selected,
                  backgroundColor: bg,
                  selectedColor: bg ?? scheme.primaryContainer,
                  onSelected: (_) => setState(() => _selectedAnswer = option),
                );
              }).toList(),
            ),
            if (answered) ...[
              const SizedBox(height: 8),
              Text(
                isCorrect
                    ? 'Spot on! ${pair.quickCheckExplanation}'
                    : 'Not quite. ${pair.quickCheckExplanation}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isCorrect ? const Color(0xFF0D9488) : scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: widget.onToggleMastered,
                icon: Icon(
                  widget.isMastered ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                  size: 18,
                ),
                label: Text(widget.isMastered ? 'Mastered' : 'Mark mastered'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
