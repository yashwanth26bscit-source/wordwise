import 'package:material_ui/material_ui.dart';

import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/confused_pair_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';
import 'flashcards_screen.dart';
import 'word_detail_screen.dart';

enum _FavTab { words, pairs }

/// Dedicated screen for viewing, studying, and managing saved favourite
/// vocabulary words and commonly confused word pairs.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  _FavTab _activeTab = _FavTab.words;

  void _openFlashcards() {
    final words = widget.controller.bookmarkedWords;
    if (words.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FlashcardsScreen(
          controller: widget.controller,
          words: words,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final favWords = widget.controller.bookmarkedWords;
        final favPairs = widget.controller.bookmarkedPairs;
        final totalSaved = favWords.length + favPairs.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Favourite Words'),
            actions: [
              if (favWords.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton.tonalIcon(
                    onPressed: _openFlashcards,
                    icon: const Icon(Icons.style_rounded, size: 18),
                    label: const Text('Study'),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                  child: Column(
                    children: [
                      // Summary banner
                      FadeSlideIn(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: AppColors.amberGradient,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.amber.withValues(alpha: 0.26),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.bookmark_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$totalSaved saved item${totalSaved == 1 ? '' : 's'}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${favWords.length} word${favWords.length == 1 ? '' : 's'}  •  '
                                      '${favPairs.length} confused pair${favPairs.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<_FavTab>(
                          segments: [
                            ButtonSegment(
                              value: _FavTab.words,
                              icon: const Icon(Icons.menu_book_rounded, size: 18),
                              label: Text('Words (${favWords.length})'),
                            ),
                            ButtonSegment(
                              value: _FavTab.pairs,
                              icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                              label: Text('Pairs (${favPairs.length})'),
                            ),
                          ],
                          selected: {_activeTab},
                          onSelectionChanged: (selection) {
                            setState(() => _activeTab = selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _activeTab == _FavTab.words
                      ? (favWords.isEmpty
                          ? EmptyState(
                              icon: Icons.bookmark_border_rounded,
                              title: 'No favourite words yet',
                              message:
                                  'Tap the bookmark icon on any vocabulary word to save it here for quick review.',
                              actionLabel: 'Back to browsing',
                              onAction: () => Navigator.of(context).pop(),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                              itemCount: favWords.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final word = favWords[index];
                                return WordCard(
                                  word: word,
                                  isLearned: widget.controller.isWordLearned(word.id),
                                  isBookmarked: true,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => WordDetailScreen(
                                          controller: widget.controller,
                                          word: word,
                                          wordList: favWords,
                                        ),
                                      ),
                                    );
                                  },
                                  onToggleBookmark: () {
                                    widget.controller.toggleWordBookmark(word.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Removed "${word.word}" from favourites'),
                                        duration: const Duration(seconds: 2),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  onToggleLearned: () => widget.controller.toggleWordLearned(word.id),
                                );
                              },
                            ))
                      : (favPairs.isEmpty
                          ? EmptyState(
                              icon: Icons.compare_arrows_rounded,
                              title: 'No favourite pairs yet',
                              message:
                                  'Bookmark any commonly confused word pair to keep it handy here.',
                              actionLabel: 'Back to browsing',
                              onAction: () => Navigator.of(context).pop(),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                              itemCount: favPairs.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final pair = favPairs[index];
                                return ConfusedPairCard(
                                  pair: pair,
                                  isMastered: widget.controller.isPairMastered(pair.id),
                                  isBookmarked: true,
                                  onToggleMastered: () => widget.controller.togglePairMastered(pair.id),
                                  onToggleBookmark: () {
                                    widget.controller.togglePairBookmark(pair.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Removed "${pair.title}" from favourites'),
                                        duration: const Duration(seconds: 2),
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: scheme.inverseSurface,
                                      ),
                                    );
                                  },
                                );
                              },
                            )),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
