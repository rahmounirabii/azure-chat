import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/sound_wave_bars.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:flutter/material.dart';

/// Mini-lecteur « salon en cours » (type PiP), affiché au-dessus de la barre
/// de navigation quand on écoute un salon en arrière-plan.
class RoomPipBar extends StatelessWidget {
  /// Crée le mini-lecteur pour [room].
  const RoomPipBar({
    required this.room,
    required this.onTap,
    required this.onClose,
    super.key,
  });

  /// Salon en cours.
  final Room room;

  /// Ouvre le salon en plein écran.
  final VoidCallback onTap;

  /// Quitte le salon.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: AppColors.surfaceElevated,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
          ),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.outline, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              AppAvatar(
                initials: room.name.substring(0, 1),
                imageUrl: room.coverUrl,
                size: 34,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: AppTypography.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(l10n.pipListening, style: AppTypography.overline),
                  ],
                ),
              ),
              const SoundWaveBars(),
              const SizedBox(width: AppSpacing.md),
              IconButton(
                onPressed: onClose,
                icon: const Icon(
                  Icons.close,
                  size: 20,
                  color: AppColors.textMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
