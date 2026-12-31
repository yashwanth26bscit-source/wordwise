import 'package:material_ui/material_ui.dart';

import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import 'categories_screen.dart';
import 'confused_words_screen.dart';
import 'daily_vocabulary_screen.dart';
import 'difficulty_levels_screen.dart';
import 'favourites_screen.dart';
import 'vocabulary_screen.dart';
import 'word_search_screen.dart';

enum _ExploreTab { words, confused, hubs }

/// Unified Explore tab combining Vocabulary, Confused Words, and discovery hubs
/// (Search, Categories & Grammar, Difficulty Levels, Daily Word, Favourites).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  _ExploreTab _activeTab = _ExploreTab.words;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_ExploreTab>(
                segments: const [
                  ButtonSegment(
                    value: _ExploreTab.words,
                    icon: Icon(Icons.menu_book_rounded, size: 17),
                    label: Text('Words'),
                  ),
                  ButtonSegment(
                    value: _ExploreTab.confused,
                    icon: Icon(Icons.compare_arrows_rounded, size: 17),
                    label: Text('Confused'),
                  ),
                  ButtonSegment(
                    value: _ExploreTab.hubs,
                    icon: Icon(Icons.explore_rounded, size: 17),
                    label: Text('Topics'),
                  ),
                ],
                selected: {_activeTab},
                onSelectionChanged: (selection) {
                  setState(() => _activeTab = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: switch (_activeTab) {
              _ExploreTab.words => VocabularyScreen(controller: widget.controller),
              _ExploreTab.confused => ConfusedWordsScreen(controller: widget.controller),
              _ExploreTab.hubs => _buildTopicsHub(context),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsHub(BuildContext context) {
    final c = widget.controller;
    final items = [
      (
        icon: Icons.search_rounded,
        title: 'Word Search',
        subtitle: 'Search words, meanings, synonyms, A–Z filters & pairs',
        color: AppColors.indigo,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => WordSearchScreen(controller: c)),
        ),
      ),
      (
        icon: Icons.today_rounded,
        title: 'Daily Vocabulary',
        subtitle: 'Today’s featured word & 7-day archive',
        color: AppColors.violet,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => DailyVocabularyScreen(controller: c)),
        ),
      ),
      (
        icon: Icons.category_rounded,
        title: 'Categories & Grammar',
        subtitle: '5 topic lists & 8 grammar rules with simple tips',
        color: AppColors.cyan,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => CategoriesScreen(controller: c)),
        ),
      ),
      (
        icon: Icons.stairs_rounded,
        title: 'Difficulty Levels',
        subtitle: 'Beginner, Intermediate & Advanced learning paths',
        color: AppColors.teal,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => DifficultyLevelsScreen(controller: c)),
        ),
      ),
      (
        icon: Icons.bookmark_rounded,
        title: 'Favourite Words',
        subtitle: '${c.bookmarkedWords.length} words • ${c.bookmarkedPairs.length} pairs saved',
        color: AppColors.amber,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => FavouritesScreen(controller: c)),
        ),
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return FadeSlideIn(
          delayMs: index * 40,
          child: ScaleTap(
            onTap: item.onTap,
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(item.icon, color: item.color, size: 24),
                ),
                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
              ),
            ),
          ),
        );
      },
    );
  }
}
