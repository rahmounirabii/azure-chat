import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Barre d'action du salon : champ message, micro, cadeaux (or, mise en
/// avant), réactions emoji, jeux, plus.
class RoomActionBar extends StatefulWidget {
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

  /// Envoi d'un message texte.
  final ValueChanged<String> onSendMessage;

  /// Ouvre le tiroir de cadeaux.
  final VoidCallback onGift;

  /// Ouvre la barre de réactions.
  final VoidCallback onEmoji;

  /// Ouvre les mini-jeux (placeholder).
  final VoidCallback onGames;

  @override
  State<RoomActionBar> createState() => _RoomActionBarState();
}

class _RoomActionBarState extends State<RoomActionBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    widget.onSendMessage(_controller.text);
    _controller.clear();
  }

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
          // Champ message compact.
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _controller,
                style: AppTypography.caption
                    .copyWith(color: AppColors.textHigh),
                decoration: InputDecoration(
                  hintText: l10n.chatHint,
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: widget.isMicOn ? Icons.mic : Icons.mic_off,
            color: widget.isMicOn ? AppColors.success : AppColors.textMedium,
            onTap: widget.onMicToggle,
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: Icons.emoji_emotions,
            color: AppColors.warning,
            onTap: widget.onEmoji,
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoundAction(
            icon: Icons.sports_esports,
            color: AppColors.wealthCyan,
            onTap: widget.onGames,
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
                onTap: widget.onGift,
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
