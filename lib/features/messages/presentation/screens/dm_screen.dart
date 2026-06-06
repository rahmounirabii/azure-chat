import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/sound_wave_bars.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/messages/presentation/state/messages_providers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Conversation privée (D8-40) : texte, vocal, image, cadeau — avec
/// réponse automatique simulée de l'interlocuteur.
class DmScreen extends ConsumerStatefulWidget {
  /// Crée l'écran pour [conversation].
  const DmScreen({required this.conversation, super.key});

  /// Conversation affichée.
  final Conversation conversation;

  @override
  ConsumerState<DmScreen> createState() => _DmScreenState();
}

class _DmScreenState extends ConsumerState<DmScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(
      ref.read(dmProvider.notifier).ensureLoaded(widget.conversation.id),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref
        .read(dmProvider.notifier)
        .send(widget.conversation.id, type: DmType.text, text: text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final messages =
        ref.watch(dmProvider)[widget.conversation.id] ?? const [];
    final notifier = ref.read(dmProvider.notifier);
    final peer = widget.conversation.peer;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAvatar(
              initials: peer.initials,
              imageUrl: peer.avatarUrl,
              size: 34,
              showOnlineDot: true,
              isOnline: widget.conversation.isOnline,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(peer.name, style: AppTypography.title),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                reverse: true,
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                itemCount: messages.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) =>
                    _DmBubble(message: messages[messages.length - 1 - i]),
              ),
            ),
            // Composer + pièces jointes.
            SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => notifier.send(
                        widget.conversation.id,
                        type: DmType.gift,
                        text: l10n.giftDmText,
                        giftEmoji: '🌹',
                      ),
                      icon: const Icon(
                        Icons.card_giftcard,
                        color: AppColors.gold400,
                      ),
                    ),
                    IconButton(
                      onPressed: () => notifier.send(
                        widget.conversation.id,
                        type: DmType.image,
                        text: l10n.imageMessage,
                        imageUrl:
                            'https://picsum.photos/seed/azdm${messages.length}/400/260',
                      ),
                      icon: const Icon(
                        Icons.image,
                        color: AppColors.wealthCyan,
                      ),
                    ),
                    IconButton(
                      onPressed: () => notifier.send(
                        widget.conversation.id,
                        type: DmType.voice,
                        voiceSeconds: 5 + messages.length % 20,
                      ),
                      icon: const Icon(
                        Icons.mic,
                        color: AppColors.cpMagenta,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: AppTypography.body,
                        decoration:
                            InputDecoration(hintText: l10n.chatHint),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendText(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: AppGradients.gold,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: _sendText,
                        icon: Transform.flip(
                          flipX: Directionality.of(context) ==
                              TextDirection.rtl,
                          child: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Color(0xFF231A05),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bulle d'un message privé, selon le type et l'émetteur.
class _DmBubble extends StatelessWidget {
  const _DmBubble({required this.message});

  final DmMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.fromMe;

    final content = switch (message.type) {
      DmType.text => Text(message.text, style: AppTypography.body),
      DmType.gift => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.giftEmoji ?? '🎁',
              style: const TextStyle(fontSize: 26),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(message.text, style: AppTypography.body),
          ],
        ),
      DmType.voice => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.play_circle,
              size: 22,
              color: AppColors.gold400,
            ),
            const SizedBox(width: AppSpacing.xs),
            const SoundWaveBars(size: 12),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '${message.voiceSeconds ?? 0}″ · ${l10n.voiceMessage}',
              style: AppTypography.caption,
            ),
          ],
        ),
      DmType.image => ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: CachedNetworkImage(
            imageUrl: message.imageUrl ?? '',
            width: 180,
            height: 120,
            fit: BoxFit.cover,
            placeholder: (_, _) =>
                const SkeletonBox(width: 180, height: 120),
            errorWidget: (_, _, _) => Container(
              width: 180,
              height: 120,
              color: AppColors.bg800,
              child: const Icon(
                Icons.image,
                color: AppColors.textDisabled,
              ),
            ),
          ),
        ),
    };

    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: mine ? null : AppColors.surface,
          gradient: mine
              ? const LinearGradient(
                  colors: [Color(0xFF3A2F12), Color(0xFF4A3C16)],
                )
              : null,
          border: mine
              ? Border.all(
                  color: AppColors.gold500.withValues(alpha: 0.5),
                  width: 0.6,
                )
              : null,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(AppRadius.lg),
            topEnd: const Radius.circular(AppRadius.lg),
            bottomStart: Radius.circular(mine ? AppRadius.lg : 4.0),
            bottomEnd: Radius.circular(mine ? 4.0 : AppRadius.lg),
          ),
        ),
        child: content,
      ),
    );
  }
}
