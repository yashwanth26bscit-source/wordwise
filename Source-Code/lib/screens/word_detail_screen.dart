import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/pronunciation_bar.dart';

/// Rich dictionary-style page displaying a word's meaning, simple definition,
/// highlighted usage example, synonyms, antonyms, memory tip, and quick navigation.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.controller,
    required this.word,
    this.wordList,
  });

  final WordWiseController controller;
  final VocabWord word;
  final List<VocabWord>? wordList;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late VocabWord _currentWord;
  late List<VocabWord> _list;

  @override
  void initState() {
    super.initState();
    _currentWord = widget.word;
    _list = widget.wordList ?? widget.controller.words;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.markWordViewed(_currentWord.id);
      }
    });
  }

  int get _currentIndex => _list.indexWhere((w) => w.id == _currentWord.id);

  void _navigateBy(int delta) {
    final idx = _currentIndex;
    if (idx < 0 || _list.length < 2) return;
    final nextIdx = (idx + delta + _list.length) % _list.length;
    setState(() {
      _currentWord = _list[nextIdx];
    });
    widget.controller.markWordViewed(_currentWord.id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final word = _currentWord;
        final learned = widget.controller.isWordLearned(word.id);
        final saved = widget.controller.isWordBookmarked(word.id);
        final canNavigate = _list.length > 1 && _currentIndex >= 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Word Details'),
            actions: [
              IconButton(
                tooltip: saved ? 'Remove bookmark' : 'Bookmark word',
                onPressed: () => widget.controller.toggleWordBookmark(word.id),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    key: ValueKey(saved),
                    color: saved ? AppColors.amber : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              child: ListView(
                key: ValueKey(word.id),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                children: [
                  // Gradient Word Hero Banner
                  FadeSlideIn(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.indigo.withValues(alpha: 0.28),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _HeroPill(label: word.category.label.toUpperCase()),
                              const SizedBox(width: 8),
                              _HeroPill(label: word.difficulty.label.toUpperCase()),
                              const Spacer(),
                              if (learned)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.teal,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_rounded, size: 14, color: Colors.white),
                                      SizedBox(width: 3),
                                      Text(
                                        'Learned',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            word.word,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.record_voice_over_rounded, size: 16, color: Colors.white70),
                              const SizedBox(width: 6),
                              Text(
                                '${word.pronunciation}  •  ${word.partOfSpeech}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          PronunciationBar(
                            word: word.word,
                            phonetic: word.pronunciation,
                            inverted: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Formal Meaning & Simple Definition Card
                  FadeSlideIn(
                    delayMs: 60,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CardLabel(
                              icon: Icons.menu_book_rounded,
                              label: 'MEANING',
                              color: AppColors.indigo,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              word.definition,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    height: 1.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.teal.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'In simple words',
                                    style: TextStyle(
                                      color: AppColors.teal,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    word.simpleMeaning,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Usage Example with Highlighted Word
                  FadeSlideIn(
                    delayMs: 110,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _CardLabel(
                              icon: Icons.format_quote_rounded,
                              label: 'EXAMPLE IN CONTEXT',
                              color: AppColors.violet,
                            ),
                            const SizedBox(height: 8),
                            _HighlightedExample(
                              sentence: word.example,
                              targetWord: word.word,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Synonyms & Antonyms
                  FadeSlideIn(
                    delayMs: 160,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _CardLabel(
                              icon: Icons.sync_alt_rounded,
                              label: 'SYNONYMS',
                              color: AppColors.teal,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: word.synonyms
                                  .map(
                                    (s) => _WordBadgeChip(
                                      label: s,
                                      color: AppColors.teal,
                                    ),
                                  )
                                  .toList(),
                            ),
                            const Divider(height: 28),
                            const _CardLabel(
                              icon: Icons.contrast_rounded,
                              label: 'ANTONYMS',
                              color: AppColors.coral,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: word.antonyms
                                  .map(
                                    (a) => _WordBadgeChip(
                                      label: a,
                                      color: AppColors.coral,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Memory Tip Card
                  FadeSlideIn(
                    delayMs: 210,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.amber.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.amber.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.lightbulb_rounded,
                              color: AppColors.amber,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MEMORY TIP',
                                  style: TextStyle(
                                    color: AppColors.amber,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  word.memoryTip,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (canNavigate) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _navigateBy(-1),
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _navigateBy(1),
                            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                            label: const Text('Next word'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => widget.controller.toggleWordLearned(word.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: learned ? AppColors.teal : AppColors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: Icon(
                    learned ? Icons.check_circle_rounded : Icons.verified_outlined,
                  ),
                  label: Text(
                    learned ? 'Learned — Tap to undo' : 'Mark as learned (+15 XP)',
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
      ],
    );
  }
}

class _WordBadgeChip extends StatelessWidget {
  const _WordBadgeChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HighlightedExample extends StatelessWidget {
  const _HighlightedExample({
    required this.sentence,
    required this.targetWord,
  });

  final String sentence;
  final String targetWord;

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontStyle: FontStyle.italic,
          height: 1.5,
        );
    final matchRegex = RegExp(RegExp.escape(targetWord), caseSensitive: false);
    final match = matchRegex.firstMatch(sentence);

    if (match == null) {
      return Text('"$sentence"', style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: '"${sentence.substring(0, match.start)}'),
          TextSpan(
            text: sentence.substring(match.start, match.end),
            style: TextStyle(
              color: AppColors.indigo,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.normal,
              backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
            ),
          ),
          TextSpan(text: '${sentence.substring(match.end)}"'),
        ],
      ),
    );
  }
}
