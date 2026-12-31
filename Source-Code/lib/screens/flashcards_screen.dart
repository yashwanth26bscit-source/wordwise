import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/pronunciation_bar.dart';

/// Interactive flashcard learning deck with 3D Y-axis card flip,
/// horizontal swipe gestures, bookmarking, "Still learning" vs. "Got it!"
/// session tracking, and an end-of-deck review summary.
class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({
    super.key,
    required this.controller,
    this.words,
  });

  final WordWiseController controller;
  final List<VocabWord>? words;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  late List<VocabWord> _deck;
  int _index = 0;
  bool _showBack = false;
  bool _sessionComplete = false;
  final Set<String> _gotItIds = {};
  final Set<String> _reviewLaterIds = {};

  @override
  void initState() {
    super.initState();
    _deck = List<VocabWord>.from(widget.words ?? widget.controller.words);
  }

  void _shuffle() {
    setState(() {
      _deck.shuffle(Random());
      _index = 0;
      _showBack = false;
      _sessionComplete = false;
      _gotItIds.clear();
      _reviewLaterIds.clear();
    });
  }

  void _goTo(int nextIndex) {
    if (nextIndex >= _deck.length) {
      setState(() {
        _sessionComplete = true;
        _showBack = false;
      });
      return;
    }
    setState(() {
      _index = nextIndex.clamp(0, _deck.length - 1);
      _showBack = false;
    });
  }

  Future<void> _markGotIt(VocabWord word) async {
    _reviewLaterIds.remove(word.id);
    _gotItIds.add(word.id);
    if (!widget.controller.isWordLearned(word.id)) {
      await widget.controller.toggleWordLearned(word.id);
    }
    if (mounted) _goTo(_index + 1);
  }

  void _markStillLearning(VocabWord word) {
    _gotItIds.remove(word.id);
    _reviewLaterIds.add(word.id);
    _goTo(_index + 1);
  }

  void _restartDeck([List<VocabWord>? customDeck]) {
    setState(() {
      _deck = customDeck ?? List<VocabWord>.from(widget.words ?? widget.controller.words);
      _index = 0;
      _showBack = false;
      _sessionComplete = false;
      _gotItIds.clear();
      _reviewLaterIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (_sessionComplete) {
          return _buildSessionSummary(context);
        }

        final scheme = Theme.of(context).colorScheme;
        final word = _deck[_index];
        final isLearned = widget.controller.isWordLearned(word.id);
        final isBookmarked = widget.controller.isWordBookmarked(word.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Flashcards'),
            actions: [
              IconButton(
                tooltip: isBookmarked ? 'Remove favourite' : 'Save to favourites',
                onPressed: () => widget.controller.toggleWordBookmark(word.id),
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked ? AppColors.amber : null,
                ),
              ),
              IconButton(
                tooltip: 'Shuffle deck',
                onPressed: _shuffle,
                icon: const Icon(Icons.shuffle_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Card ${_index + 1} of ${_deck.length}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const Spacer(),
                      if (isLearned)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 15, color: AppColors.teal),
                              SizedBox(width: 4),
                              Text(
                                'Learned',
                                style: TextStyle(
                                  color: AppColors.teal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedProgressBar(
                    value: (_index + 1) / _deck.length,
                    height: 8,
                    color: AppColors.indigo,
                  ),
                  const SizedBox(height: 22),

                  // Interactive 3D flip + horizontal swipe card
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showBack = !_showBack),
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity < -250) {
                          _markGotIt(word);
                        } else if (velocity > 250 && _index > 0) {
                          _goTo(_index - 1);
                        }
                      },
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(word.id),
                        tween: Tween(begin: 0, end: _showBack ? pi : 0),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, angle, _) {
                          final isBackVisible = angle >= pi / 2;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateY(angle),
                            child: isBackVisible
                                ? Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()..rotateY(pi),
                                    child: _CardBack(word: word),
                                  )
                                : _CardFront(word: word),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Previous card',
                        onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _showBack = !_showBack),
                        icon: const Icon(Icons.flip_rounded, size: 18),
                        label: Text(_showBack ? 'Show word' : 'Flip card'),
                      ),
                      IconButton(
                        tooltip: 'Next card',
                        onPressed: () => _goTo(_index + 1),
                        icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _markStillLearning(word),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Still learning'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _markGotIt(word),
                          style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Got it!'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSessionSummary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reviewWords = _deck.where((w) => _reviewLaterIds.contains(w.id)).toList();
    final accuracy = _deck.isEmpty ? 0.0 : _gotItIds.length / _deck.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Complete')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: FadeSlideIn(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedProgressRing(
                    progress: accuracy,
                    color: AppColors.teal,
                    size: 112,
                    strokeWidth: 10,
                    center: Text(
                      '${(accuracy * 100).round()}%',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.teal,
                          ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Deck finished!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_gotItIds.length} mastered  •  ${_reviewLaterIds.length} to review',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 28),
                  if (reviewWords.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _restartDeck(reviewWords),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.amber),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text('Review ${reviewWords.length} flagged card(s)'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _restartDeck(),
                      icon: const Icon(Icons.style_rounded),
                      label: const Text('Study full deck again'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.word});

  final VocabWord word;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  word.category.label.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                word.word,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${word.pronunciation}  •  ${word.partOfSpeech}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              PronunciationBar(
                word: word.word,
                inverted: true,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.touch_app_rounded, size: 17, color: Colors.white),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Tap to flip • Swipe left for next',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.word});

  final VocabWord word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF171A29) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.indigo.withValues(alpha: 0.28), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: isDark ? 0.22 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              word.word,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.indigo,
                  ),
            ),
            const SizedBox(height: 14),
            Text(
              'DEFINITION',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(word.definition, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Simple: ${word.simpleMeaning}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'EXAMPLE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '"${word.example}"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      word.memoryTip,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: word.synonyms.map((s) => Chip(label: Text(s))).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
