import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Barre de progression de niveau (richesse, charme, CP, VIP).
///
/// Gradient thématique + piste sombre ; la valeur est bornée 0..1.
class LevelProgressBar extends StatelessWidget {
  /// Crée la barre.
  const LevelProgressBar({
    required this.progress,
    this.gradient = AppGradients.gold,
    this.height = 10,
    super.key,
  });

  /// Progression 0..1.
  final double progress;

  /// Gradient de remplissage.
  final Gradient gradient;

  /// Hauteur de la barre.
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Container(color: AppColors.bg800),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * progress.clamp(0.0, 1.0),
                decoration: BoxDecoration(gradient: gradient),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
