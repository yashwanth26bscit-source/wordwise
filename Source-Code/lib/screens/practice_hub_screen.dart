import 'package:material_ui/material_ui.dart';

import '../providers/wordwise_controller.dart';
import 'flashcards_screen.dart';
import 'practice_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';

enum _PracticeTab { quiz, lab, progress }

/// Unified Practice tab combining Quiz Arena, Practice Lab (Fill in the Blank,
/// Matching, Sprint), 3D Flashcards, and Learning Progress.
class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  _PracticeTab _activeTab = _PracticeTab.quiz;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<_PracticeTab>(
                    segments: const [
                      ButtonSegment(
                        value: _PracticeTab.quiz,
                        icon: Icon(Icons.quiz_rounded, size: 17),
                        label: Text('Quiz'),
                      ),
                      ButtonSegment(
                        value: _PracticeTab.lab,
                        icon: Icon(Icons.extension_rounded, size: 17),
                        label: Text('Lab'),
                      ),
                      ButtonSegment(
                        value: _PracticeTab.progress,
                        icon: Icon(Icons.insights_rounded, size: 17),
                        label: Text('Progress'),
                      ),
                    ],
                    selected: {_activeTab},
                    onSelectionChanged: (selection) {
                      setState(() => _activeTab = selection.first);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: '3D Flashcards',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FlashcardsScreen(controller: widget.controller),
                      ),
                    );
                  },
                  icon: const Icon(Icons.style_rounded, size: 20),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (_activeTab) {
              _PracticeTab.quiz => QuizScreen(controller: widget.controller),
              _PracticeTab.lab => PracticeScreen(controller: widget.controller),
              _PracticeTab.progress => ProgressScreen(controller: widget.controller),
            },
          ),
        ],
      ),
    );
  }
}
