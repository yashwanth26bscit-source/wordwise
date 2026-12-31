import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Reusable vector-style WordWise brand mark with open-book + spark motif.
class WordWiseLogo extends StatelessWidget {
  const WordWiseLogo({
    super.key,
    this.size = 88,
    this.inverted = false,
  });

  final double size;

  /// When true, renders a white emblem surface (for dark/gradient backgrounds).
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : null,
        gradient: inverted ? null : AppColors.heroGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.indigo)
                .withValues(alpha: inverted ? 0.22 : 0.34),
            blurRadius: size * 0.30,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: size * 0.50,
            color: inverted ? AppColors.indigo : Colors.white,
          ),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: BoxDecoration(
                gradient: AppColors.amberGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: inverted ? Colors.white : AppColors.indigo,
                  width: size * 0.025,
                ),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: size * 0.12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
