import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/features/home/domain/home_models.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter/material.dart';

/// Rangée des 3 cartes de classement (CP / Club / Wealth) — chaque carte a
/// sa couleur joaillerie et incruste le top 3 (cf. captures).
class RankingCardsRow extends StatelessWidget {
  /// Crée la rangée pour [summaries].
  const RankingCardsRow({required this.summaries, this.onTap, super.key});

  /// Les 3 résumés (CP, Club, Wealth).
  final List<RankingSummary> summaries;

  /// Callback au tap d'une carte (écran classements, D10).
  final ValueChanged<RankingType>? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
      ),
      child: Row(
        children: [
          for (final summary in summaries) ...[
            Expanded(child: _RankingCard(summary: summary, onTap: onTap)),
            if (summary != summaries.last)
              const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.summary, this.onTap});

  final RankingSummary summary;
  final ValueChanged<RankingType>? onTap;

  Gradient get _gradient => switch (summary.type) {
        RankingType.cp => AppGradients.cp,
        RankingType.club => AppGradients.gold,
        RankingType.wealth => AppGradients.wealth,
      };

  String _label(AppLocalizations l10n) => switch (summary.type) {
        RankingType.cp => l10n.rankingCp,
        RankingType.club => l10n.rankingClub,
        RankingType.wealth => l10n.rankingWealth,
      };

  IconData get _icon => switch (summary.type) {
        RankingType.cp => Icons.favorite,
        RankingType.club => Icons.shield,
        RankingType.wealth => Icons.workspace_premium,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(summary.type),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 98,
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_icon, size: 14, color: AppColors.textHigh),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _label(l10n),
                    style: AppTypography.bodyStrong
                        .copyWith(color: AppColors.textHigh),
                  ),
                ],
              ),
              // Podium : le n°1 au centre, légèrement plus grand.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (summary.topUsers.length > 1)
                    _podiumAvatar(summary.topUsers[1], 24),
                  if (summary.topUsers.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.xs),
                    _podiumAvatar(summary.topUsers[0], 32, crowned: true),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  if (summary.topUsers.length > 2)
                    _podiumAvatar(summary.topUsers[2], 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _podiumAvatar(MiniUser user, double size, {bool crowned = false}) {
    final avatar = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: crowned ? AppColors.gold400 : AppColors.textHigh,
          width: 1.5,
        ),
      ),
      child: AppAvatar(
        initials: user.initials,
        imageUrl: user.avatarUrl,
        size: size,
      ),
    );
    if (!crowned) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        const PositionedDirectional(
          top: -10,
          start: 0,
          end: 0,
          child: Text('👑', textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
