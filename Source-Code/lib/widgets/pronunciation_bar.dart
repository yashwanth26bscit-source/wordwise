import 'package:material_ui/material_ui.dart';

import '../services/pronunciation_service.dart';
import '../theme/app_theme.dart';

/// Reusable audio pronunciation bar with Play and Replay buttons
/// and animated speaking feedback.
class PronunciationBar extends StatelessWidget {
  const PronunciationBar({
    super.key,
    required this.word,
    this.phonetic,
    this.inverted = false,
  });

  final String word;
  final String? phonetic;

  /// Use white/translucent styling when placed over dark gradient hero cards.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final service = PronunciationService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final isPlayingThis =
            service.isSpeaking && service.lastSpokenText?.toLowerCase() == word.toLowerCase();
        final primaryColor = inverted ? Colors.white : AppColors.indigo;
        final bgColor = inverted
            ? Colors.white.withValues(alpha: 0.18)
            : AppColors.indigo.withValues(alpha: 0.08);
        final replayBg = inverted
            ? Colors.white.withValues(alpha: 0.12)
            : AppColors.teal.withValues(alpha: 0.10);
        final replayColor = inverted ? Colors.white : AppColors.teal;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: inverted
                  ? Colors.white.withValues(alpha: 0.22)
                  : AppColors.indigo.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: [
              // Play button
              FilledButton.icon(
                onPressed: () => service.speak(word),
                style: FilledButton.styleFrom(
                  backgroundColor: inverted ? Colors.white : AppColors.indigo,
                  foregroundColor: inverted ? AppColors.indigo : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: Icon(
                  isPlayingThis ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                  size: 18,
                ),
                label: Text(
                  isPlayingThis ? 'Playing...' : 'Play',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              // Replay button (slower speed for clear pronunciation)
              TextButton.icon(
                onPressed: () => service.replay(word),
                style: TextButton.styleFrom(
                  backgroundColor: replayBg,
                  foregroundColor: replayColor,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.replay_rounded, size: 17),
                label: const Text(
                  'Replay',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              if (phonetic != null && phonetic!.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    phonetic!,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: primaryColor.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
