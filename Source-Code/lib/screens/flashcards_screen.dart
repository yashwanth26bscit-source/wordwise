import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';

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
    });
  }

  void _goTo(int nextIndex) {
    setState(() {
      _index = (nextIndex + _deck.length) % _deck.length;
      _showBack = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final word = _deck[_index];
    final isLearned = widget.controller.isWordLearned(word.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards'),
        actions: [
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
                    Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(Icons.check_circle_rounded, size: 16, color: scheme.secondary),
                      label: const Text('Learned'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _deck.length,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showBack = !_showBack),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: _showBack
                        ? _CardBack(key: ValueKey('back_${word.id}'), word: word)
                        : _CardFront(key: ValueKey('front_${word.id}'), word: word),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _goTo(_index - 1),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        if (!isLearned) {
                          await widget.controller.toggleWordLearned(word.id);
                        }
                        if (mounted) _goTo(_index + 1);
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: Text(isLearned ? 'Next' : 'Got it!'),
                    ),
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

class _CardFront extends StatelessWidget {
  const _CardFront({super.key, required this.word});

  final VocabWord word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                word.category.label.toUpperCase(),
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              word.word,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '${word.pronunciation}  •  ${word.partOfSpeech}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app_rounded, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Tap card to reveal definition',
                  style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({super.key, required this.word});

  final VocabWord word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.35),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                word.word,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 14),
              Text('Definition', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(word.definition, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45)),
              const SizedBox(height: 16),
              Text('Example', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                '"${word.example}"',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              Text('Memory tip', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(word.memoryTip, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: word.synonyms.map((s) => Chip(label: Text(s))).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
