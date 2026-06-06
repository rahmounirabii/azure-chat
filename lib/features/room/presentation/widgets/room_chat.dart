import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/room/domain/chat_message.dart';
import 'package:flutter/material.dart';

/// Flux de chat du salon : texte / système / cadeau, défilement auto
/// (liste inversée : le plus récent reste collé en bas).
class RoomChatList extends StatelessWidget {
  /// Crée le flux pour [messages] (du plus ancien au plus récent).
  const RoomChatList({required this.messages, super.key});

  /// Messages, ordre chronologique.
  final List<ChatMessage> messages;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      reverse: true,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      itemCount: messages.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, i) {
        // reverse:true → l'élément 0 est en bas : on lit la liste à l'envers.
        final message = messages[messages.length - 1 - i];
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: _ChatBubble(message: message),
        );
      },
    );
  }
}

/// Bulle d'un message selon son type.
class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return switch (message.type) {
      // Système : pilule discrète centrée sur la teinte info.
      ChatMessageType.system => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              message.text,
              style:
                  AppTypography.caption.copyWith(color: AppColors.info),
            ),
          ),
        ),
      // Cadeau : bulle dorée avec emoji + ×N.
      ChatMessageType.gift => DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppGradients.gold,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '${message.senderName} ${message.text}',
                    style: AppTypography.caption.copyWith(
                      color: const Color(0xFF231A05),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${message.giftEmoji} ×${message.giftQty}',
                  style: AppTypography.bodyStrong
                      .copyWith(color: const Color(0xFF231A05)),
                ),
              ],
            ),
          ),
        ),
      // Texte : badge VIP éventuel + pseudo doré + contenu.
      ChatMessageType.text => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bg800.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                if (message.vipLevel != null)
                  VipBadge(level: message.vipLevel!),
                Text(
                  '${message.senderName} :',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.gold400),
                ),
                Text(message.text, style: AppTypography.body),
              ],
            ),
          ),
        ),
    };
  }
}
