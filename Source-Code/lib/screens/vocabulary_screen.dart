import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';
import 'flashcards_screen.dart';
import 'word_search_screen.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key, required this.controller});

  final WordWiseController controller;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  WordCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VocabWord> get _filteredWords {
    final q = _query.trim().toLowerCase();
    return widget.controller.words.where((word) {
      if (_selectedCategory != null && word.category != _selectedCategory) return false;
      if (_selectedDifficulty != null && word.difficulty != _selectedDifficulty) return false;
      if (_savedOnly && !widget.controller.isWordBookmarked(word.id)) return false;
      if (q.isEmpty) return true;
      return word.word.toLowerCase().contains(q) ||
          word.definition.toLowerCase().contains(q) ||
          word.synonyms.any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  void _showWordDetails(VocabWord word) {
    widget.controller.markWordViewed(word.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final scheme = Theme.of(context).colorScheme;
          final learned = widget.controller.isWordLearned(word.id);
          final saved = widget.controller.isWordBookmarked(word.id);

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              word.word,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            Text(
                              '${word.pronunciation}  •  ${word.partOfSpeech}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => widget.controller.toggleWordBookmark(word.id),
                        icon: Icon(
                          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: saved ? scheme.tertiary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Definition', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(word.definition, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
                  const SizedBox(height: 14),
                  Text('Example', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    '"${word.example}"',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Text('Synonyms', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: word.synonyms.map((s) => Chip(label: Text(s))).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text('Antonyms', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: word.antonyms.map((a) => Chip(label: Text(a))).toList(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, color: scheme.tertiary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            word.memoryTip,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => widget.controller.toggleWordLearned(word.id),
                      icon: Icon(
                        learned ? Icons.check_circle_rounded : Icons.verified_outlined,
                      ),
                      label: Text(learned ? 'Learned — Tap to undo' : 'Mark as learned (+15 XP)'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = _filteredWords;
    final learnedCount = widget.controller.progress.learnedWordIds.length;
    final totalCount = widget.controller.words.length;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Vocabulary',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                          ),
                          Text(
                            '$learnedCount of $totalCount words learned',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Full Word Search',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WordSearchScreen(controller: widget.controller),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search_rounded),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FlashcardsScreen(
                              controller: widget.controller,
                              words: words.isNotEmpty ? words : widget.controller.words,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.style_rounded, size: 18),
                      label: const Text('Study'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search words, definitions, synonyms...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Saved'),
                        selected: _savedOnly,
                        avatar: const Icon(Icons.bookmark_rounded, size: 16),
                        onSelected: (v) => setState(() => _savedOnly = v),
                      ),
                      const SizedBox(width: 8),
                      ...DifficultyLevel.values.map(
                        (level) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(level.label),
                            selected: _selectedDifficulty == level,
                            onSelected: (selected) {
                              setState(() => _selectedDifficulty = selected ? level : null);
                            },
                          ),
                        ),
                      ),
                      ...WordCategory.values.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(cat.label),
                            selected: _selectedCategory == cat,
                            onSelected: (selected) {
                              setState(() => _selectedCategory = selected ? cat : null);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: words.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching words',
                    message: 'Try clearing a filter or searching for a different term.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedCategory = null;
                        _selectedDifficulty = null;
                        _savedOnly = false;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 110),
                    itemCount: words.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final word = words[index];
                      return WordCard(
                        word: word,
                        isLearned: widget.controller.isWordLearned(word.id),
                        isBookmarked: widget.controller.isWordBookmarked(word.id),
                        onTap: () => _showWordDetails(word),
                        onToggleBookmark: () => widget.controller.toggleWordBookmark(word.id),
                        onToggleLearned: () => widget.controller.toggleWordLearned(word.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
