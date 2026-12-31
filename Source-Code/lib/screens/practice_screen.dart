import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/vocab_word.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';

enum _PracticeMode { picker, fillBlank, matching, sprint }

/// Interactive Practice Lab featuring Fill in the Blank, Word–Meaning Matching,
/// and Synonym / Antonym Sprint activities.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  _PracticeMode _mode = _PracticeMode.picker;

  void _openMode(_PracticeMode mode) {
    setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (_mode) {
          _PracticeMode.picker => 'Practice Lab',
          _PracticeMode.fillBlank => 'Fill in the Blank',
          _PracticeMode.matching => 'Word Matching',
          _PracticeMode.sprint => 'Synonym & Antonym Sprint',
        }),
        leading: _mode == _PracticeMode.picker
            ? null
            : IconButton(
                tooltip: 'All activities',
                onPressed: () => setState(() => _mode = _PracticeMode.picker),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
      ),
      body: SafeArea(
        child: switch (_mode) {
          _PracticeMode.picker => _buildPicker(context),
          _PracticeMode.fillBlank => _FillInBlankActivity(
              controller: widget.controller,
              onDone: () => setState(() => _mode = _PracticeMode.picker),
            ),
          _PracticeMode.matching => _MatchingActivity(
              controller: widget.controller,
              onDone: () => setState(() => _mode = _PracticeMode.picker),
            ),
          _PracticeMode.sprint => _WordRelationActivity(
              controller: widget.controller,
              onDone: () => setState(() => _mode = _PracticeMode.picker),
            ),
        },
      ),
    );
  }

  Widget _buildPicker(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activities = [
      (
        mode: _PracticeMode.fillBlank,
        icon: Icons.edit_note_rounded,
        title: 'Fill in the Blank',
        subtitle: 'Complete real sentences with the exact vocabulary word or confused pair.',
        gradient: AppColors.heroGradient,
      ),
      (
        mode: _PracticeMode.matching,
        icon: Icons.join_inner_rounded,
        title: 'Word–Meaning Matching',
        subtitle: 'Pair 5 English words with their matching definitions on the board.',
        gradient: AppColors.tealGradient,
      ),
      (
        mode: _PracticeMode.sprint,
        icon: Icons.bolt_rounded,
        title: 'Synonym & Antonym Sprint',
        subtitle: 'Sharpen nuance by spotting closest synonyms and opposites.',
        gradient: AppColors.amberGradient,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        FadeSlideIn(
          child: Text(
            'Hands-on activities to lock new words into memory.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: 18),
        for (int i = 0; i < activities.length; i++) ...[
          FadeSlideIn(
            delayMs: i * 60,
            child: ScaleTap(
              onTap: () => _openMode(activities[i].mode),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: activities[i].gradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: activities[i].gradient.colors.first.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(activities[i].icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activities[i].title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activities[i].subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _BlankItem {
  const _BlankItem({
    required this.sentenceWithBlank,
    required this.answer,
    required this.options,
    required this.hint,
  });

  final String sentenceWithBlank;
  final String answer;
  final List<String> options;
  final String hint;
}

class _FillInBlankActivity extends StatefulWidget {
  const _FillInBlankActivity({
    required this.controller,
    required this.onDone,
  });

  final WordWiseController controller;
  final VoidCallback onDone;

  @override
  State<_FillInBlankActivity> createState() => _FillInBlankActivityState();
}

class _FillInBlankActivityState extends State<_FillInBlankActivity> {
  final _random = Random();
  late List<_BlankItem> _items;
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _items = _buildItems();
  }

  List<_BlankItem> _buildItems() {
    final items = <_BlankItem>[];
    final words = List<VocabWord>.from(widget.controller.words)..shuffle(_random);

    for (final w in words) {
      final regex = RegExp(RegExp.escape(w.word), caseSensitive: false);
      if (regex.hasMatch(w.example)) {
        final blanked = w.example.replaceFirst(regex, '_____');
        final distractors = widget.controller.words
            .where((other) => other.id != w.id && other.partOfSpeech == w.partOfSpeech)
            .map((other) => other.word)
            .toList()
          ..shuffle(_random);
        if (distractors.length < 3) {
          for (final other in widget.controller.words) {
            if (other.id != w.id && !distractors.contains(other.word)) {
              distractors.add(other.word);
            }
            if (distractors.length >= 3) break;
          }
        }
        final options = [w.word, ...distractors.take(3)]..shuffle(_random);
        items.add(
          _BlankItem(
            sentenceWithBlank: blanked,
            answer: w.word,
            options: options,
            hint: w.simpleMeaning,
          ),
        );
      }
      if (items.length >= 6) break;
    }
    return items;
  }

  void _choose(String option) {
    if (_selected != null) return;
    setState(() {
      _selected = option;
      if (option == _items[_index].answer) {
        _score++;
      }
    });
  }

  void _next() {
    if (_index + 1 < _items.length) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_finished) {
      return _ActivitySummary(
        score: _score,
        total: _items.length,
        onReplay: () => setState(() {
          _items = _buildItems();
          _index = 0;
          _score = 0;
          _selected = null;
          _finished = false;
        }),
        onBack: widget.onDone,
      );
    }

    final item = _items[_index];
    final answered = _selected != null;
    final isCorrect = _selected == item.answer;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Blank ${_index + 1} of ${_items.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                'Score: $_score',
                style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedProgressBar(value: (_index + 1) / _items.length, color: AppColors.indigo),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TAP THE WORD THAT FITS',
                    style: TextStyle(
                      color: AppColors.indigo,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.sentenceWithBlank.replaceFirst(
                      '_____',
                      _selected ?? '_____',
                    ),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hint: ${item.hint}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: item.options.map((option) {
              final selected = _selected == option;
              final right = option == item.answer;
              Color? bg;
              if (answered) {
                if (right) {
                  bg = AppColors.teal.withValues(alpha: 0.18);
                } else if (selected) {
                  bg = scheme.errorContainer;
                }
              }
              return ChoiceChip(
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(option, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                selected: selected,
                backgroundColor: bg,
                selectedColor: bg ?? scheme.primaryContainer,
                onSelected: (_) => _choose(option),
              );
            }).toList(),
          ),
          if (answered) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (isCorrect ? AppColors.teal : scheme.error).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isCorrect
                    ? 'Great fit! "${item.answer}" completes the sentence.'
                    : 'The best fit is "${item.answer}".',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isCorrect ? AppColors.teal : scheme.error,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (answered)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _next,
                child: Text(_index + 1 < _items.length ? 'Next sentence' : 'Finish'),
              ),
            ),
        ],
      ),
    );
  }
}

class _MatchingActivity extends StatefulWidget {
  const _MatchingActivity({
    required this.controller,
    required this.onDone,
  });

  final WordWiseController controller;
  final VoidCallback onDone;

  @override
  State<_MatchingActivity> createState() => _MatchingActivityState();
}

class _MatchingActivityState extends State<_MatchingActivity> {
  final _random = Random();
  late List<VocabWord> _leftWords;
  late List<VocabWord> _rightMeanings;
  final Set<String> _matchedIds = {};
  String? _selectedWordId;
  String? _feedback;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _setupBoard();
  }

  void _setupBoard() {
    final pool = List<VocabWord>.from(widget.controller.words)..shuffle(_random);
    _leftWords = pool.take(5).toList();
    _rightMeanings = List<VocabWord>.from(_leftWords)..shuffle(_random);
    _matchedIds.clear();
    _selectedWordId = null;
    _feedback = null;
    _attempts = 0;
  }

  void _onTapMeaning(VocabWord target) {
    if (_selectedWordId == null || _matchedIds.contains(target.id)) return;
    setState(() {
      _attempts++;
      if (_selectedWordId == target.id) {
        _matchedIds.add(target.id);
        _feedback = 'Matched "${target.word}"!';
        _selectedWordId = null;
      } else {
        _feedback = 'Not a match — try another meaning.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_matchedIds.length == _leftWords.length) {
      return _ActivitySummary(
        score: _leftWords.length,
        total: _attempts < _leftWords.length ? _leftWords.length : _attempts,
        customSubtitle: 'Matched all ${_leftWords.length} pairs in $_attempts tries!',
        onReplay: () => setState(_setupBoard),
        onBack: widget.onDone,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Matched ${_matchedIds.length} of ${_leftWords.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                'Tries: $_attempts',
                style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedProgressBar(
            value: _matchedIds.length / _leftWords.length,
            color: AppColors.teal,
          ),
          const SizedBox(height: 12),
          Text(
            _feedback ?? '1. Tap a word on the left  •  2. Tap its meaning on the right',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _feedback != null && _feedback!.startsWith('Matched')
                      ? AppColors.teal
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              children: [
                // Words column
                Expanded(
                  flex: 4,
                  child: ListView.separated(
                    itemCount: _leftWords.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final w = _leftWords[index];
                      final matched = _matchedIds.contains(w.id);
                      final selected = _selectedWordId == w.id;
                      return GestureDetector(
                        onTap: matched ? null : () => setState(() => _selectedWordId = w.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            color: matched
                                ? AppColors.teal.withValues(alpha: 0.14)
                                : selected
                                    ? AppColors.indigo.withValues(alpha: 0.16)
                                    : Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: matched
                                  ? AppColors.teal
                                  : selected
                                      ? AppColors.indigo
                                      : scheme.outlineVariant.withValues(alpha: 0.45),
                              width: (matched || selected) ? 1.8 : 1,
                            ),
                          ),
                          child: Text(
                            w.word,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: matched ? AppColors.teal : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                // Meanings column
                Expanded(
                  flex: 6,
                  child: ListView.separated(
                    itemCount: _rightMeanings.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final w = _rightMeanings[index];
                      final matched = _matchedIds.contains(w.id);
                      return GestureDetector(
                        onTap: matched ? null : () => _onTapMeaning(w),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: matched
                                ? AppColors.teal.withValues(alpha: 0.14)
                                : Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: matched
                                  ? AppColors.teal
                                  : scheme.outlineVariant.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            w.definition,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: matched ? AppColors.teal : null,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WordRelationActivity extends StatefulWidget {
  const _WordRelationActivity({
    required this.controller,
    required this.onDone,
  });

  final WordWiseController controller;
  final VoidCallback onDone;

  @override
  State<_WordRelationActivity> createState() => _WordRelationActivityState();
}

class _WordRelationActivityState extends State<_WordRelationActivity> {
  final _random = Random();
  late List<({VocabWord word, bool askSynonym, String answer, List<String> options})> _rounds;
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _rounds = _buildRounds();
  }

  List<({VocabWord word, bool askSynonym, String answer, List<String> options})> _buildRounds() {
    final pool = List<VocabWord>.from(widget.controller.words)..shuffle(_random);
    final rounds = <({VocabWord word, bool askSynonym, String answer, List<String> options})>[];
    for (final w in pool.take(6)) {
      final askSynonym = _random.nextBool();
      final answer = askSynonym ? w.synonyms.first : w.antonyms.first;
      final distractors = <String>[];
      for (final other in widget.controller.words) {
        if (other.id == w.id) continue;
        final candidate = askSynonym ? other.antonyms.first : other.synonyms.first;
        if (candidate != answer && !distractors.contains(candidate)) {
          distractors.add(candidate);
        }
        if (distractors.length >= 3) break;
      }
      final options = [answer, ...distractors]..shuffle(_random);
      rounds.add((word: w, askSynonym: askSynonym, answer: answer, options: options));
    }
    return rounds;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_finished) {
      return _ActivitySummary(
        score: _score,
        total: _rounds.length,
        onReplay: () => setState(() {
          _rounds = _buildRounds();
          _index = 0;
          _score = 0;
          _selected = null;
          _finished = false;
        }),
        onBack: widget.onDone,
      );
    }

    final round = _rounds[_index];
    final answered = _selected != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Sprint ${_index + 1} of ${_rounds.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                'Score: $_score',
                style: const TextStyle(color: AppColors.amber, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedProgressBar(value: (_index + 1) / _rounds.length, color: AppColors.amber),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    round.askSynonym ? 'PICK A SYNONYM FOR' : 'PICK AN ANTONYM FOR',
                    style: TextStyle(
                      color: round.askSynonym ? AppColors.teal : AppColors.coral,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    round.word.word,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    round.word.definition,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (final opt in round.options) ...[
            ScaleTap(
              onTap: answered
                  ? null
                  : () {
                      setState(() {
                        _selected = opt;
                        if (opt == round.answer) _score++;
                      });
                    },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                decoration: BoxDecoration(
                  color: answered && opt == round.answer
                      ? AppColors.teal.withValues(alpha: 0.14)
                      : answered && _selected == opt
                          ? scheme.errorContainer
                          : Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: answered && opt == round.answer
                        ? AppColors.teal
                        : scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(opt, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const Spacer(),
          if (answered)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (_index + 1 < _rounds.length) {
                    setState(() {
                      _index++;
                      _selected = null;
                    });
                  } else {
                    setState(() => _finished = true);
                  }
                },
                child: Text(_index + 1 < _rounds.length ? 'Next word' : 'See score'),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivitySummary extends StatelessWidget {
  const _ActivitySummary({
    required this.score,
    required this.total,
    required this.onReplay,
    required this.onBack,
    this.customSubtitle,
  });

  final int score;
  final int total;
  final VoidCallback onReplay;
  final VoidCallback onBack;
  final String? customSubtitle;

  @override
  Widget build(BuildContext context) {
    final accuracy = total == 0 ? 0.0 : (score / total).clamp(0.0, 1.0);
    return Center(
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
                'Practice complete!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                customSubtitle ?? 'You got $score out of $total right!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onReplay,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Practice again'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onBack,
                  child: const Text('All activities'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
