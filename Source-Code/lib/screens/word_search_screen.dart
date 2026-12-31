import 'package:material_ui/material_ui.dart';

import '../models/confused_pair.dart';
import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/confused_pair_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';

enum _SearchScope {
  all('All'),
  words('Words'),
  confused('Confused Pairs'),
  saved('Saved');

  const _SearchScope(this.label);
  final String label;
}

/// Dedicated search page that searches across English vocabulary words,
/// definitions, synonyms, antonyms, and commonly confused word pairs.
class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({
    super.key,
    required this.controller,
    this.initialQuery = '',
  });

  final WordWiseController controller;
  final String initialQuery;

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  late final TextEditingController _searchController;
  late String _query;
  _SearchScope _scope = _SearchScope.all;
  final List<String> _recentSearches = [];

  static const List<String> _suggestions = [
    'Eloquent',
    'Resilient',
    'Affect',
    'Principal',
    'Nuance',
    'Ephemeral',
    'Imply',
    'Serendipity',
  ];

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool saveRecent = false}) {
    final trimmed = value.trim();
    setState(() {
      _query = value;
      if (_searchController.text != value) {
        _searchController.text = value;
        _searchController.selection = TextSelection.collapsed(offset: value.length);
      }
      if (saveRecent && trimmed.isNotEmpty) {
        _recentSearches.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
        _recentSearches.insert(0, trimmed);
        if (_recentSearches.length > 6) {
          _recentSearches.removeLast();
        }
      }
    });
  }

  List<VocabWord> get _matchingWords {
    if (_scope == _SearchScope.confused) return const [];
    final q = _query.trim().toLowerCase();
    return widget.controller.words.where((word) {
      if (_scope == _SearchScope.saved && !widget.controller.isWordBookmarked(word.id)) {
        return false;
      }
      if (q.isEmpty) return _scope == _SearchScope.saved;
      return word.word.toLowerCase().contains(q) ||
          word.definition.toLowerCase().contains(q) ||
          word.category.label.toLowerCase().contains(q) ||
          word.synonyms.any((s) => s.toLowerCase().contains(q)) ||
          word.antonyms.any((a) => a.toLowerCase().contains(q));
    }).toList();
  }

  List<ConfusedPair> get _matchingPairs {
    if (_scope == _SearchScope.words) return const [];
    final q = _query.trim().toLowerCase();
    return widget.controller.pairs.where((pair) {
      if (_scope == _SearchScope.saved && !widget.controller.isPairBookmarked(pair.id)) {
        return false;
      }
      if (q.isEmpty) return _scope == _SearchScope.saved;
      return pair.title.toLowerCase().contains(q) ||
          pair.category.toLowerCase().contains(q) ||
          pair.memoryTrick.toLowerCase().contains(q) ||
          pair.items.any(
            (item) =>
                item.word.toLowerCase().contains(q) ||
                item.meaning.toLowerCase().contains(q),
          );
    }).toList();
  }

  void _showWordDetails(VocabWord word) {
    widget.controller.markWordViewed(word.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final scheme = Theme.of(context).colorScheme;
          final learned = widget.controller.isWordLearned(word.id);
          final saved = widget.controller.isWordBookmarked(word.id);

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          color: saved ? AppColors.amber : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(word.definition, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
                  const SizedBox(height: 12),
                  Text(
                    '"${word.example}"',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: word.synonyms.map((s) => Chip(label: Text(s))).toList(),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amber, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            word.memoryTip,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => widget.controller.toggleWordLearned(word.id),
                      icon: Icon(learned ? Icons.check_circle_rounded : Icons.verified_outlined),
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
    final scheme = Theme.of(context).colorScheme;
    final hasQuery = _query.trim().isNotEmpty;
    final showDiscovery = !hasQuery && _scope != _SearchScope.saved;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final matchedWords = _matchingWords;
        final matchedPairs = _matchingPairs;
        final totalMatches = matchedWords.length + matchedPairs.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Word Search'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onChanged: (value) => _applyQuery(value),
                        onSubmitted: (value) => _applyQuery(value, saveRecent: true),
                        decoration: InputDecoration(
                          hintText: 'Search words, meanings, synonyms, or pairs...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () => _applyQuery(''),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _SearchScope.values.map((scope) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(scope.label),
                                selected: _scope == scope,
                                onSelected: (_) => setState(() => _scope = scope),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: showDiscovery
                      ? _buildDiscovery(context)
                      : totalMatches == 0
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: _scope == _SearchScope.saved && !hasQuery
                                  ? 'No saved items yet'
                                  : 'No results for "${_query.trim()}"',
                              message: _scope == _SearchScope.saved && !hasQuery
                                  ? 'Bookmark vocabulary words or confused pairs to find them quickly here.'
                                  : 'Try checking the spelling, switching filter tabs, or searching a synonym.',
                              actionLabel: hasQuery ? 'Clear search' : null,
                              onAction: hasQuery ? () => _applyQuery('') : null,
                            )
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    '${matchedWords.length} word${matchedWords.length == 1 ? '' : 's'}  •  '
                                    '${matchedPairs.length} confused pair${matchedPairs.length == 1 ? '' : 's'}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                if (matchedWords.isNotEmpty) ...[
                                  Text(
                                    'Vocabulary matches',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  for (final word in matchedWords) ...[
                                    WordCard(
                                      word: word,
                                      isLearned: widget.controller.isWordLearned(word.id),
                                      isBookmarked: widget.controller.isWordBookmarked(word.id),
                                      onTap: () {
                                        _applyQuery(_query, saveRecent: true);
                                        _showWordDetails(word);
                                      },
                                      onToggleBookmark: () => widget.controller.toggleWordBookmark(word.id),
                                      onToggleLearned: () => widget.controller.toggleWordLearned(word.id),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ],
                                if (matchedPairs.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Confused pair matches',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  for (final pair in matchedPairs) ...[
                                    ConfusedPairCard(
                                      pair: pair,
                                      isMastered: widget.controller.isPairMastered(pair.id),
                                      isBookmarked: widget.controller.isPairBookmarked(pair.id),
                                      onToggleMastered: () => widget.controller.togglePairMastered(pair.id),
                                      onToggleBookmark: () => widget.controller.togglePairBookmark(pair.id),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ],
                              ],
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDiscovery(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Row(
            children: [
              Text(
                'Recent searches',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(_recentSearches.clear),
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((term) {
              return ActionChip(
                avatar: const Icon(Icons.history_rounded, size: 16),
                label: Text(term),
                onPressed: () => _applyQuery(term, saveRecent: true),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
        ],
        FadeSlideIn(
          child: Text(
            'Popular lookups',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          delayMs: 60,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions.map((term) {
              return ActionChip(
                avatar: Icon(Icons.trending_up_rounded, size: 16, color: scheme.primary),
                label: Text(term),
                onPressed: () => _applyQuery(term, saveRecent: true),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(
          delayMs: 120,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.indigo.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.tips_and_updates_rounded, color: AppColors.indigo),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can search by word, definition, synonym, antonym, or confused pair name.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
