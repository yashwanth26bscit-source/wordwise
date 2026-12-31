import 'package:material_ui/material_ui.dart';

import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/pronunciation_bar.dart';
import 'word_detail_screen.dart';

/// Dedicated Daily Vocabulary screen showcasing today's new English word,
/// its meaning, simple definition, example, memory tip, and a 7-day archive.
class DailyVocabularyScreen extends StatelessWidget {
  const DailyVocabularyScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final today = DateTime.now();
        final word = controller.wordOfTheDay;
        final learned = controller.isWordLearned(word.id);
        final saved = controller.isWordBookmarked(word.id);
        final archive = controller.pastDailyWords(days: 7);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Vocabulary'),
            actions: [
              IconButton(
                tooltip: saved ? 'Remove favourite' : 'Save to favourites',
                onPressed: () => controller.toggleWordBookmark(word.id),
                icon: Icon(
                  saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: saved ? AppColors.amber : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // Today's Word Hero Card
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                "TODAY • ${TextUtils.shortDate(today).toUpperCase()}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                word.difficulty.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          word.word,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${word.pronunciation}  •  ${word.partOfSpeech}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 14),
                        PronunciationBar(
                          word: word.word,
                          inverted: true,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'MEANING',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          word.definition,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '"${word.example}"',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.94),
                              fontStyle: FontStyle.italic,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => controller.toggleWordLearned(word.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.indigo,
                            ),
                            icon: Icon(
                              learned ? Icons.check_circle_rounded : Icons.auto_awesome_rounded,
                            ),
                            label: Text(
                              learned ? 'Learned today!' : 'Mark today\'s word learned (+15 XP)',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Simple Meaning & Memory Tip Card
                FadeSlideIn(
                  delayMs: 70,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'IN SIMPLE WORDS',
                            style: TextStyle(
                              color: AppColors.teal,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            word.simpleMeaning,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                          ),
                          const Divider(height: 24),
                          const Text(
                            'MEMORY TIP',
                            style: TextStyle(
                              color: AppColors.amber,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            word.memoryTip,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FadeSlideIn(
                  delayMs: 120,
                  child: Text(
                    'Past 7 days',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                const SizedBox(height: 10),

                for (int i = 0; i < archive.length; i++) ...[
                  FadeSlideIn(
                    delayMs: 140 + i * 35,
                    child: ScaleTap(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WordDetailScreen(
                              controller: controller,
                              word: archive[i].word,
                              wordList: archive.map((e) => e.word).toList(),
                            ),
                          ),
                        );
                      },
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: Container(
                            width: 54,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.indigo.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Center(
                              child: Text(
                                i == 0 ? 'Yest.' : TextUtils.shortDate(archive[i].date),
                                style: const TextStyle(
                                  color: AppColors.indigo,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                archive[i].word.word,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                              if (controller.isWordLearned(archive[i].word.id)) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 16),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            archive[i].word.definition,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
