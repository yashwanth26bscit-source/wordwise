import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';
import 'categories_screen.dart';
import 'difficulty_levels_screen.dart';
import 'favourites_screen.dart';
import 'flashcards_screen.dart';
import 'word_detail_screen.dart';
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
  int _alphaSort = 0; // 0 = default, 1 = A → Z, 2 = Z → A

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VocabWord> get _filteredWords {
    final q = _query.trim().toLowerCase();
    final results = widget.controller.words.where((word) {
      if (_selectedCategory != null && word.category != _selectedCategory) return false;
      if (_selectedDifficulty != null && word.difficulty != _selectedDifficulty) return false;
      if (_savedOnly && !widget.controller.isWordBookmarked(word.id)) return false;
      if (q.isEmpty) return true;
      return word.word.toLowerCase().contains(q) ||
          word.definition.toLowerCase().contains(q) ||
          word.synonyms.any((s) => s.toLowerCase().contains(q));
    }).toList();

    if (_alphaSort == 1) {
      results.sort((a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()));
    } else if (_alphaSort == 2) {
      results.sort((a, b) => b.word.toLowerCase().compareTo(a.word.toLowerCase()));
    }
    return results;
  }

  void _showWordDetails(VocabWord word) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          controller: widget.controller,
          word: word,
          wordList: _filteredWords,
        ),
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
                      tooltip: 'Difficulty Levels',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DifficultyLevelsScreen(controller: widget.controller),
                          ),
                        );
                      },
                      icon: const Icon(Icons.stairs_rounded),
                    ),
                    IconButton(
                      tooltip: 'Categories & Grammar',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CategoriesScreen(controller: widget.controller),
                          ),
                        );
                      },
                      icon: const Icon(Icons.category_outlined),
                    ),
                    IconButton(
                      tooltip: 'Favourite Words',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FavouritesScreen(controller: widget.controller),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bookmarks_outlined),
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
                        label: Text(switch (_alphaSort) {
                          1 => 'A → Z',
                          2 => 'Z → A',
                          _ => 'Sort A–Z',
                        }),
                        selected: _alphaSort != 0,
                        avatar: const Icon(Icons.sort_by_alpha_rounded, size: 16),
                        onSelected: (_) => setState(() => _alphaSort = (_alphaSort + 1) % 3),
                      ),
                      const SizedBox(width: 8),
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
