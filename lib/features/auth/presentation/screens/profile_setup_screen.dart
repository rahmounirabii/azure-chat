import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_providers.dart';
import 'package:azure_chat/features/auth/presentation/widgets/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Création de profil (D1-7) : avatar (placeholder picker), pseudo, genre,
/// date de naissance (contrôle d'âge), pays.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  /// Crée l'écran de création de profil.
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nicknameController = TextEditingController();
  String? _nicknameError;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      // Vérification d'âge (9.4) : l'app est 18+ (économie de cadeaux,
      // salons vocaux publics — docs/TRUST_SAFETY.md) ; le sélecteur ne
      // peut tout simplement pas désigner un mineur.
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(now.year - 90),
      lastDate: DateTime(now.year - 18, now.month, now.day),
    );
    if (picked != null) {
      ref.read(profileDraftProvider.notifier).update(birthDate: picked);
    }
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      setState(() => _nicknameError = l10n.nicknameRequired);
      return;
    }
    ref.read(profileDraftProvider.notifier).update(nickname: nickname);
    context.go(AppRoutes.authPermissions);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final draft = ref.watch(profileDraftProvider);
    final country = countryByCode(draft.countryCode);
    final locale = Localizations.localeOf(context);

    return Scaffold(
      appBar: AppBar(),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.profileSetupTitle, style: AppTypography.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.profileSetupSubtitle, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.xl),

                // Avatar : placeholder picker (la vraie galerie + recadrage
                // viendront avec la feature profil).
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.outline,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 44,
                          color: AppColors.textDisabled,
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 0,
                        end: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            gradient: AppGradients.gold,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_a_photo,
                            size: 16,
                            color: Color(0xFF231A05),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Pseudo.
                Text(l10n.nicknameLabel, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _nicknameController,
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    hintText: l10n.nicknameHint,
                    errorText: _nicknameError,
                  ),
                  onChanged: (_) {
                    if (_nicknameError != null) {
                      setState(() => _nicknameError = null);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // Genre.
                Text(l10n.genderLabel, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _GenderCard(
                        label: l10n.genderMale,
                        icon: Icons.male,
                        color: AppColors.male,
                        selected: draft.gender == Gender.male,
                        onTap: () => ref
                            .read(profileDraftProvider.notifier)
                            .update(gender: Gender.male),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _GenderCard(
                        label: l10n.genderFemale,
                        icon: Icons.female,
                        color: AppColors.female,
                        selected: draft.gender == Gender.female,
                        onTap: () => ref
                            .read(profileDraftProvider.notifier)
                            .update(gender: Gender.female),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Date de naissance.
                Text(l10n.birthDateLabel, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.sm),
                _PickerTile(
                  icon: Icons.cake,
                  label: draft.birthDate != null
                      ? DateFormat.yMMMMd(locale.toString())
                          .format(draft.birthDate!)
                      : l10n.birthDatePick,
                  onTap: () => unawaited(_pickBirthDate()),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Politique d'âge affichée, pas seulement appliquée.
                Text(l10n.adultOnlyNote, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.lg),

                // Pays.
                Text(l10n.countryLabel, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.sm),
                _PickerTile(
                  icon: Icons.public,
                  label: '${country.flag}  ${country.nameFor(locale)}',
                  onTap: () => unawaited(() async {
                    final picked = await showCountryPicker(context);
                    if (picked != null) {
                      ref
                          .read(profileDraftProvider.notifier)
                          .update(countryCode: picked.code);
                    }
                  }()),
                ),
                const SizedBox(height: AppSpacing.xxl),

                AzButton(
                  label: l10n.continueLabel,
                  expand: true,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte de sélection de genre.
class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.18) : AppColors.bg800,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? color : AppColors.outline,
              width: selected ? 1.5 : 0.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? color : AppColors.textMedium),
              const SizedBox(width: AppSpacing.sm),
              Text(label, style: AppTypography.bodyStrong),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tuile ouvrant un sélecteur (date, pays).
class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.bg800,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.outline, width: 0.5),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textMedium),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: AppTypography.body)),
              // Chevron bas : neutre en RTL/LTR (ouvre un sélecteur).
              const Icon(
                Icons.expand_more,
                color: AppColors.textDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
