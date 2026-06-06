import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/features/room/presentation/widgets/room_message_composer.dart';
import 'package:flutter/material.dart';

/// Barre d'action du salon : déclencheur de message (le composer flottant
/// fait la vraie saisie), micro, réactions, jeux, cadeaux (or, mis en avant).
class RoomActionBar extends StatelessWidget {
  /// Crée la barre d'action.
  const RoomActionBar({
    required this.isMicOn,
    required this.onMicToggle,
    required this.onSendMessage,
    required this.onGift,
    required this.onEmoji,
    required this.onGames,
    super.key,
  });

  /// Mon micro est ouvert.
  final bool isMicOn;

  /// Bascule du micro.
  final VoidCallback onMicToggle;

  /// Envoi d'un message texte (depuis le composer flottant).
  final ValueChanged<String> onSendMessage;

  /// Ouvre le tiroir de cadeaux.
  final VoidCallback onGift;

  /// Ouvre la barre de réactions.
  final VoidCallback onEmoji;

  /// Ouvre les mini-jeux (placeholder).
  final VoidCallback onGames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          // Déclencheur : ouvre le composer flottant (cf. étude UX —
          // la saisie ne se fait jamais dans la barre elle-même).
          Expanded(
            child: InkWell(
              onTap: () => unawaited(
                showRoomMessageComposer(context, onSend: onSendMessage),
              ),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                height: 40,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bg800,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.outline, width: 0.5),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.chatHint,
                    style: AppTypography.caption
                        .copyWith(color: AppColors.textDisabled),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: isMicOn ? Icons.mic : Icons.mic_off,
            color: isMicOn ? AppColors.success : AppColors.textMedium,
            onTap: onMicToggle,
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: Icons.emoji_emotions,
            color: AppColors.warning,
            onTap: onEmoji,
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: Icons.sports_esports,
            color: AppColors.wealthCyan,
            onTap: onGames,
          ),
          const SizedBox(width: AppSpacing.sm),
          // Cadeaux : le bouton « star » de la barre, en or + glow.
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppGradients.gold,
              shape: BoxShape.circle,
              boxShadow: AppShadows.goldGlow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onGift,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.card_giftcard,
                    size: 22,
                    color: Color(0xFF231A05),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Petit bouton rond de la barre.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bg800,
        shape: BoxShape.circle,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}
