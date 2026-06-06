import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/auth/presentation/widgets/country_picker.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Ouvre la création de salon (bouton central « غرفة » de la nav, D4-22).
Future<void> showCreateRoomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _CreateRoomSheet(),
  );
}

/// Formulaire : nom, catégorie, pays, verrou + mot de passe.
/// À la création, **tu deviens l'hôte** de ton propre salon.
class _CreateRoomSheet extends ConsumerStatefulWidget {
  const _CreateRoomSheet();

  @override
  ConsumerState<_CreateRoomSheet> createState() => _CreateRoomSheetState();
}

class _CreateRoomSheetState extends ConsumerState<_CreateRoomSheet> {
  final _name = TextEditingController();
  final _password = TextEditingController();
  RoomCategory _category = RoomCategory.friends;
  Country _country = countries.first;
  var _locked = false;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  void _create() {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.roomNameRequired);
      return;
    }
    final room = Room(
      id: '${10000 + name.hashCode.abs() % 89999}',
      name: name,
      coverUrl: 'https://picsum.photos/seed/azmine$name/400/400',
      ownerId: 'me',
      countryCode: _country.code,
      countryFlag: _country.flag,
      category: _category,
      tier: RoomTier.gold,
      participantCount: 1,
      isLocked: _locked,
    );
    ref.read(roomSessionProvider.notifier).enter(room, asOwner: true);
    Navigator.of(context).pop();
    unawaited(GoRouter.of(context).push(AppRoutes.room));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    final categories = <(RoomCategory, String)>[
      (RoomCategory.friends, l10n.categoryFriends),
      (RoomCategory.party, l10n.categoryParty),
      (RoomCategory.music, l10n.categoryMusic),
      (RoomCategory.games, l10n.categoryGames),
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const Text('🎙️', style: TextStyle(fontSize: 36)),
                    Text(l10n.createRoomTitle, style: AppTypography.h2),
                    Text(
                      l10n.createRoomSubtitle,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.roomNameLabel, style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _name,
                style: AppTypography.body,
                decoration: InputDecoration(errorText: _nameError),
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.categoryLabel, style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final (category, label) in categories)
                    ChoiceChip(
                      label: Text(label),
                      selected: _category == category,
                      labelStyle: AppTypography.overline.copyWith(
                        color: _category == category
                            ? const Color(0xFF231A05)
                            : AppColors.textHigh,
                      ),
                      onSelected: (_) =>
                          setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.countryLabel, style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                onTap: () async {
                  final picked = await showCountryPicker(context);
                  if (picked != null) setState(() => _country = picked);
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.bg800,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border:
                        Border.all(color: AppColors.outline, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${_country.flag}  ${_country.nameFor(locale)}',
                        style: AppTypography.body,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.expand_more,
                        color: AppColors.textDisabled,
                      ),
                    ],
                  ),
                ),
              ),
              SwitchListTile(
                value: _locked,
                onChanged: (v) => setState(() => _locked = v),
                title:
                    Text(l10n.lockRoomLabel, style: AppTypography.body),
                contentPadding: EdgeInsets.zero,
                activeTrackColor: AppColors.gold500,
              ),
              if (_locked) ...[
                TextField(
                  controller: _password,
                  style: AppTypography.body,
                  obscureText: true,
                  decoration:
                      InputDecoration(hintText: l10n.passwordLabel),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.sm),
              AzButton(
                label: l10n.createRoom,
                icon: Icons.mic,
                expand: true,
                onPressed: _create,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
