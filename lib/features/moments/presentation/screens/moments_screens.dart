import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/activities/presentation/screens/activities_screens.dart';
import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:azure_chat/features/moments/presentation/state/moments_providers.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Onglet 2 de la coquille : sous-onglets **لحظات** (D7) | **النشاطات** (D9).
class MomentsTabScreen extends ConsumerWidget {
  /// Crée l'onglet social.
  const MomentsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final feed = ref.watch(momentsFeedProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => unawaited(_showCreateSheet(context, ref)),
          backgroundColor: AppColors.gold500,
          foregroundColor: const Color(0xFF231A05),
          tooltip: l10n.newMoment,
          child: const Icon(Icons.add),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: skin.pageBackground),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabBar(
                  tabs: [
                    Tab(text: l10n.momentsTab),
                    Tab(text: l10n.navActivities),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _MomentsFeed(feed: feed),
                      const ActivitiesTab(),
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

  Future<void> _showCreateSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    var withImage = false;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceElevated,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(l10n.newMoment, style: AppTypography.h2),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    maxLines: 4,
                    style: AppTypography.body,
                    decoration: InputDecoration(hintText: l10n.momentHint),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SwitchListTile(
                    value: withImage,
                    onChanged: (v) => setState(() => withImage = v),
                    title: Text(
                      '🖼️ ${l10n.attachPhoto}',
                      style: AppTypography.body,
                    ),
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.gold500,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AzButton(
                    label: l10n.publish,
                    expand: true,
                    onPressed: () {
                      unawaited(
                        ref.read(momentsFeedProvider.notifier).publish(
                              text: controller.text,
                              withImage: withImage,
                            ),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fil Moments (chargement / erreur / liste).
class _MomentsFeed extends ConsumerWidget {
  const _MomentsFeed({required this.feed});

  final AsyncValue<List<Moment>> feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return feed.when(
      loading: () => ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        children: const [
          SkeletonBox(
            width: double.infinity,
            height: 180,
            radius: AppRadius.lg,
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(
            width: double.infinity,
            height: 180,
            radius: AppRadius.lg,
          ),
        ],
      ),
      error: (_, _) => ErrorStateView(
        title: l10n.errorTitle,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(momentsFeedProvider),
      ),
      data: (moments) => RefreshIndicator(
        color: AppColors.gold500,
        onRefresh: () async {
          ref.invalidate(momentsFeedProvider);
          await ref.read(momentsFeedProvider.future);
        },
        child: ListView.separated(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          itemCount: moments.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, i) => MomentCard(moment: moments[i]),
        ),
      ),
    );
  }
}

/// Carte d'un moment : auteur, texte, image, actions (like 🎞️, commentaires,
/// partage).
class MomentCard extends ConsumerWidget {
  /// Crée la carte pour [moment].
  const MomentCard({required this.moment, this.inDetail = false, super.key});

  /// Moment affiché.
  final Moment moment;

  /// Vrai dans l'écran détail (désactive l'ouverture du détail).
  final bool inDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Auteur.
          Row(
            children: [
              AppAvatar(
                initials: moment.author.initials,
                imageUrl: moment.author.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moment.author.name,
                      style: AppTypography.bodyStrong,
                    ),
                    Text(
                      moment.timeLabel,
                      style: AppTypography.overline,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(moment.text, style: AppTypography.body),
          if (moment.imageUrl != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: CachedNetworkImage(
                imageUrl: moment.imageUrl!,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => const SkeletonBox(
                  width: double.infinity,
                  height: 170,
                ),
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          // Actions.
          Row(
            children: [
              _ActionChip(
                icon: moment.likedByMe ? Icons.favorite : Icons.favorite_border,
                color: moment.likedByMe
                    ? AppColors.cpMagenta
                    : AppColors.textMedium,
                label: formatCompact(moment.likesCount),
                animated: moment.likedByMe,
                onTap: () {
                  Feel.success();
                  ref
                      .read(momentsFeedProvider.notifier)
                      .toggleLike(moment.id);
                },
              ),
              const SizedBox(width: AppSpacing.lg),
              _ActionChip(
                icon: Icons.mode_comment_outlined,
                color: AppColors.textMedium,
                label: formatCompact(moment.commentsCount),
                onTap: inDetail
                    ? null
                    : () => unawaited(
                        context.push(
                          AppRoutes.momentDetail,
                          extra: moment,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.lg),
              _ActionChip(
                icon: Icons.share_outlined,
                color: AppColors.textMedium,
                label: l10n.shareAction,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.sharedToast)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Action du bas de carte (like/commentaire/partage).
class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.animated = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = Icon(icon, size: 18, color: color);
    if (animated) {
      // Pop du cœur au like 🎞️.
      iconWidget = iconWidget
          .animate(key: ValueKey(animated))
          .scale(
            begin: const Offset(0.4, 0.4),
            duration: 350.ms,
            curve: Curves.elasticOut,
          );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Row(
        children: [
          iconWidget,
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.overline.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Détail d'un moment (D7-38) : publication + commentaires + composer.
class MomentDetailScreen extends ConsumerStatefulWidget {
  /// Crée le détail pour [moment].
  const MomentDetailScreen({required this.moment, super.key});

  /// Moment affiché.
  final Moment moment;

  @override
  ConsumerState<MomentDetailScreen> createState() => _MomentDetailScreenState();
}

class _MomentDetailScreenState extends ConsumerState<MomentDetailScreen> {
  final _controller = TextEditingController();
  final _extraComments = <MomentComment>[];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _comment() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _extraComments.add(
        MomentComment(
          author: const MiniUser(id: 'me', name: 'أنا', initials: 'أ'),
          text: text,
          timeLabel: 'الآن',
        ),
      );
    });
    ref
        .read(momentsFeedProvider.notifier)
        .comment(widget.moment.id, text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final comments = ref.watch(_commentsProvider(widget.moment.id));
    // Le moment à jour (likes) depuis le fil.
    final live =
        ref
            .watch(momentsFeedProvider)
            .value
            ?.firstWhere(
              (m) => m.id == widget.moment.id,
              orElse: () => widget.moment,
            ) ??
        widget.moment;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.commentsTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                children: [
                  MomentCard(moment: live, inDetail: true),
                  const SizedBox(height: AppSpacing.lg),
                  ...comments.when(
                    loading: () => const [
                      Center(child: CircularProgressIndicator()),
                    ],
                    error: (_, _) => const [SizedBox.shrink()],
                    data: (list) => [
                      for (final comment in [...list, ..._extraComments])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            bottom: AppSpacing.md,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppAvatar(
                                initials: comment.author.initials,
                                imageUrl: comment.author.avatarUrl,
                                size: 34,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${comment.author.name} · '
                                      '${comment.timeLabel}',
                                      style: AppTypography.overline,
                                    ),
                                    Text(
                                      comment.text,
                                      style: AppTypography.body,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Composer de commentaire.
            SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: AppTypography.body,
                        decoration: InputDecoration(
                          hintText: l10n.writeComment,
                        ),
                        onSubmitted: (_) => _comment(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AzIconButton(
                      icon: Icons.send_rounded,
                      color: AppColors.gold400,
                      onPressed: _comment,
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

/// Commentaires d'un moment.
// ignore: specify_nonobvious_property_types — type interne de Riverpod.
final _commentsProvider = FutureProvider.family<List<MomentComment>, String>((
  ref,
  momentId,
) {
  return ref.watch(momentsRepositoryProvider).fetchComments(momentId);
});
