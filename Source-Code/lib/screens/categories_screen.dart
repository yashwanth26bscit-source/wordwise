import 'package:material_ui/material_ui.dart';

import '../data/grammar_data.dart';
import '../models/grammar_rule.dart';
import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

enum CategoriesTab { categories, grammar }

/// Hub for browsing Vocabulary Categories with simple definitions
/// and learning essential English Grammar rules.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.controller,
    this.initialTab = CategoriesTab.categories,
  });

  final WordWiseController controller;
  final CategoriesTab initialTab;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late CategoriesTab _activeTab;
  WordCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _selectedCategory != null
                  ? '${_selectedCategory!.label} Words'
                  : 'Categories & Grammar',
            ),
            leading: _selectedCategory != null
                ? IconButton(
                    tooltip: 'All categories',
                    onPressed: () => setState(() => _selectedCategory = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                : null,
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (_selectedCategory == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<CategoriesTab>(
                        segments: const [
                          ButtonSegment(
                            value: CategoriesTab.categories,
                            icon: Icon(Icons.category_rounded, size: 18),
                            label: Text('Vocabulary'),
                          ),
                          ButtonSegment(
                            value: CategoriesTab.grammar,
                            icon: Icon(Icons.spellcheck_rounded, size: 18),
                            label: Text('Grammar'),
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
                  child: _selectedCategory != null
                      ? _buildCategoryWords(context, _selectedCategory!)
                      : _activeTab == CategoriesTab.categories
                          ? _buildCategoriesList(context)
                          : _buildGrammarList(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoriesList(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categoryMeta = {
      WordCategory.academic: (
        icon: Icons.school_rounded,
        color: AppColors.indigo,
        desc: 'Essays, research, and analytical thinking.',
      ),
      WordCategory.everyday: (
        icon: Icons.wb_sunny_rounded,
        color: AppColors.teal,
        desc: 'Natural words for daily conversations.',
      ),
      WordCategory.business: (
        icon: Icons.work_outline_rounded,
        color: AppColors.cyan,
        desc: 'Clear workplace, strategy, and leadership terms.',
      ),
      WordCategory.literary: (
        icon: Icons.auto_stories_rounded,
        color: AppColors.violet,
        desc: 'Expressive, poetic, and descriptive language.',
      ),
      WordCategory.communication: (
        icon: Icons.forum_rounded,
        color: AppColors.amber,
        desc: 'Persuasive speaking and crisp writing.',
      ),
    };

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: WordCategory.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final category = WordCategory.values[index];
        final meta = categoryMeta[category]!;
        final wordsInCat = widget.controller.words
            .where((w) => w.category == category)
            .toList(growable: false);
        final mastery = widget.controller.categoryMastery(category);
        final preview = wordsInCat.take(3).map((w) => w.word).join(' • ');

        return FadeSlideIn(
          delayMs: index * 45,
          child: ScaleTap(
            onTap: () => setState(() => _selectedCategory = category),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: meta.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(meta.icon, color: meta.color, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.label,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              Text(
                                meta.desc,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: meta.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${wordsInCat.length} words',
                            style: TextStyle(
                              color: meta.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      preview,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedProgressBar(
                            value: mastery,
                            height: 6,
                            color: meta.color,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${(mastery * 100).round()}%',
                          style: TextStyle(
                            color: meta.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryWords(BuildContext context, WordCategory category) {
    final words = widget.controller.words
        .where((w) => w.category == category)
        .toList(growable: false);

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

  Widget _buildGrammarList(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: kGrammarRules.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final rule = kGrammarRules[index];
        return FadeSlideIn(
          delayMs: index * 40,
          child: _GrammarRuleCard(rule: rule),
        );
      },
    );
  }
}

class _GrammarRuleCard extends StatelessWidget {
  const _GrammarRuleCard({required this.rule});

  final GrammarRule rule;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    rule.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.indigo.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rule.topic,
                    style: const TextStyle(
                      color: AppColors.indigo,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                rule.simpleRule,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              rule.explanation,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    rule.correctExample,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cancel_rounded, color: scheme.error, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    rule.incorrectExample,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amber, size: 17),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      rule.quickTip,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
