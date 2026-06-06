import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/features/auth/presentation/widgets/country_picker.dart';
import 'package:azure_chat/features/profile/presentation/state/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Édition du profil (D6-28) : avatar (placeholder), pseudo, bio, genre,
/// pays. L'album photos arrivera avec les Moments (D7).
class EditProfileScreen extends ConsumerStatefulWidget {
  /// Crée l'écran d'édition.
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late bool _isMale;
  late String _flag;

  @override
  void initState() {
    super.initState();
    final me = ref.read(myProfileProvider).value!;
    _name = TextEditingController(text: me.name);
    _bio = TextEditingController(text: me.bio);
    _isMale = me.isMale;
    _flag = me.countryFlag;
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final me = ref.watch(myProfileProvider).value!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            Center(
              child: Stack(
                children: [
                  AppAvatar(initials: me.initials, size: 92),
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
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.nicknameLabel, style: AppTypography.bodyStrong),
            const SizedBox(height: AppSpacing.xs),
            TextField(controller: _name, style: AppTypography.body),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.bioLabel, style: AppTypography.bodyStrong),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _bio,
              maxLines: 3,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.genderLabel, style: AppTypography.bodyStrong),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l10n.genderMale),
                  selected: _isMale,
                  onSelected: (_) => setState(() => _isMale = true),
                ),
                ChoiceChip(
                  label: Text(l10n.genderFemale),
                  selected: !_isMale,
                  onSelected: (_) => setState(() => _isMale = false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.countryLabel, style: AppTypography.bodyStrong),
            const SizedBox(height: AppSpacing.xs),
            InkWell(
              onTap: () async {
                final picked = await showCountryPicker(context);
                if (picked != null) setState(() => _flag = picked.flag);
              },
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
                    Text(_flag, style: const TextStyle(fontSize: 20)),
                    const Spacer(),
                    const Icon(
                      Icons.expand_more,
                      color: AppColors.textDisabled,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AzButton(
              label: l10n.save,
              expand: true,
              onPressed: () {
                ref.read(myProfileProvider.notifier).edit(
                      name: _name.text.trim().isEmpty
                          ? null
                          : _name.text.trim(),
                      bio: _bio.text.trim(),
                      isMale: _isMale,
                      countryFlag: _flag,
                    );
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Petit utilitaire : genre → enum UI (réutilisé par d'autres écrans).
Gender genderOf({required bool isMale}) =>
    isMale ? Gender.male : Gender.female;
