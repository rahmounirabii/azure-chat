import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/messages/presentation/state/messages_providers.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Onglet Messages (D8-39/41) : Discussions / Interactions / Système.
class MessagesScreen extends StatelessWidget {
  /// Crée l'onglet Messages.
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: skin.pageBackground),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(l10n.navMessages, style: AppTypography.h1),
                ),
                TabBar(
                  tabs: [
                    Tab(text: l10n.chatsTab),
                    Tab(text: l10n.interactionsTab),
                    Tab(text: l10n.systemTab),
                  ],
                ),
                const Expanded(
                  child: TabBarView(
                    children: [
                      _ConversationsTab(),
                      _InteractionsTab(),
                      _SystemTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste des conversations (épinglées d'abord, non-lus en or).
class _ConversationsTab extends ConsumerWidget {
  const _ConversationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final conversations = ref.watch(conversationsProvider);
    // Pastilles vivantes : la présence temps réel prime sur la valeur
    // chargée avec la conversation.
    final presence = ref.watch(presenceProvider);

    return conversations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ErrorStateView(
        title: l10n.errorTitle,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(conversationsProvider),
      ),
      data: (list) => RefreshIndicator(
        // Best practice : tirer pour rafraîchir la liste (et lever tout
        // cache obsolète du FutureProvider).
        color: AppColors.gold400,
        onRefresh: () async => ref.invalidate(conversationsProvider),
        child: list.isEmpty
            ? ListView(
                // Doit défiler pour permettre le pull-to-refresh même vide.
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.3),
                  Center(
                    child: Text(
                      l10n.messagesEmpty,
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              )
            : ListView.separated(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) {
          final conversation = list[i];
          return Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: ListTile(
              onTap: () => unawaited(
                context.push(AppRoutes.dm, extra: conversation),
              ),
              leading: AppAvatar(
                initials: conversation.peer.initials,
                imageUrl: conversation.peer.avatarUrl,
                showOnlineDot: true,
                isOnline: presence[conversation.peer.id] ??
                    conversation.isOnline,
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      conversation.peer.name,
                      style: AppTypography.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (conversation.isPinned)
                    const Icon(
                      Icons.push_pin,
                      size: 14,
                      color: AppColors.gold400,
                    ),
                ],
              ),
              subtitle: Text(
                conversation.lastMessage,
                style: AppTypography.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    conversation.timeLabel,
                    style: AppTypography.overline,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (conversation.unreadCount > 0)
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.gold,
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: AppTypography.overline
                            .copyWith(color: const Color(0xFF231A05)),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}

/// Interactions (likes, commentaires, follows) — mock.
class _InteractionsTab extends StatelessWidget {
  const _InteractionsTab();

  @override
  Widget build(BuildContext context) {
    final interactions = <(int, String, IconData, Color)>[
      (0, 'أعجب بلحظتك ❤️', Icons.favorite, AppColors.cpMagenta),
      (3, 'علّق على لحظتك: « رهيب 🔥 »', Icons.mode_comment,
          AppColors.info),
      (5, 'بدأ بمتابعتك', Icons.person_add, AppColors.success),
      (7, 'أعجب بلحظتك ❤️', Icons.favorite, AppColors.cpMagenta),
      (9, 'شارك لحظتك', Icons.share, AppColors.premiumViolet),
    ];

    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      itemCount: interactions.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        final (userIndex, text, icon, color) = interactions[i];
        final user = MockUsers.all[userIndex];
        return Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              AppAvatar(
                initials: user.initials,
                imageUrl: user.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: AppTypography.bodyStrong),
                    Text(text, style: AppTypography.caption),
                  ],
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
        );
      },
    );
  }
}

/// Messages système / officiels — mock.
class _SystemTab extends StatelessWidget {
  const _SystemTab();

  @override
  Widget build(BuildContext context) {
    const notices = <(String, String, String)>[
      ('🎉', 'حدث الموسم الكبير', 'جوائز يومية بانتظارك — شارك الآن!'),
      ('🛡️', 'تنبيه أمان', 'لا تشارك كلمة مرورك مع أي شخص.'),
      ('🆙', 'تحديث جديد', 'نسخة جديدة من أزور شات متوفرة الآن.'),
      ('🌙', 'ثيم رمضان', 'جرّب الثيم الموسمي الجديد من الإعدادات.'),
    ];

    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      itemCount: notices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        final (emoji, title, body) = notices[i];
        return Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.bodyStrong),
                    Text(body, style: AppTypography.caption),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
