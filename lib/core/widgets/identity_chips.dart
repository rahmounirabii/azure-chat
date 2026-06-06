import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Genre affiché par [GenderAgeChip].
enum Gender {
  /// Homme (bleu).
  male,

  /// Femme (rose).
  female,
}

/// Chip genre + âge (bleu homme / rose femme), omniprésent sur les profils
/// et mini-cartes utilisateur du genre d'app de référence.
class GenderAgeChip extends StatelessWidget {
  /// Crée un chip pour [gender] et [age].
  const GenderAgeChip({required this.gender, required this.age, super.key});

  /// Genre (couleur + icône).
  final Gender gender;

  /// Âge affiché.
  final int age;

  @override
  Widget build(BuildContext context) {
    final color = gender == Gender.male ? AppColors.male : AppColors.female;
    final icon = gender == Gender.male ? Icons.male : Icons.female;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.textHigh),
            const SizedBox(width: 2),
            Text(
              '$age',
              style: AppTypography.overline
                  .copyWith(color: AppColors.textHigh),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip drapeau de pays (listes de salons, filtres, profils).
class CountryFlagChip extends StatelessWidget {
  /// Crée un chip avec l'emoji [flag] (ex. `🇸🇦`) et un [label] optionnel.
  const CountryFlagChip({required this.flag, this.label, super.key});

  /// Emoji du drapeau.
  final String flag;

  /// Libellé optionnel (nom ou code pays).
  final String? label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bg800,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(flag, style: const TextStyle(fontSize: 12)),
            if (label != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                label!,
                style: AppTypography.overline
                    .copyWith(color: AppColors.textHigh),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
