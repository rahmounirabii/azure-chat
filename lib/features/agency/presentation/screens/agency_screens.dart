import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/level_progress_bar.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:azure_chat/mock/mock_rooms.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Page d'agence (D11-48) : bannière, stats, hôtes, rejoindre, gestion.
///
/// KYC / payouts réels = phase backend (`MONETIZATION_COMPLIANCE.md`) ;
/// en maquette tu es **propriétaire** de l'agence pour tout tester.
class AgencyScreen extends StatelessWidget {
  /// Crée la page d'agence.
  const AgencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final hosts = MockUsers.pick(1, 8);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.agencyTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // Bannière d'agence.
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppGradients.vip,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  const Text('🛡️', style: TextStyle(fontSize: 44)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'وكالة الاصدقاء F₁₆',
                          style: AppTypography.h2,
                        ),
                        Text(
                          '${l10n.roomIdLabel('66400')} · 🇸🇦',
                          style: AppTypography.overline
                              .copyWith(color: AppColors.textHigh),
                        ),
                      ],
                    ),
                  ),
                  const RankBadge(rank: 1),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Stats.
            Row(
              children: [
                _Stat(label: l10n.agencyHosts, value: '8'),
                _Stat(label: '💎', value: formatCompact(2400000)),
                _Stat(label: l10n.rankingsTitle, value: '#1'),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Hôtes.
            Text(l10n.agencyHosts, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final host in hosts)
                  SizedBox(
                    width: 70,
                    child: Column(
                      children: [
                        AppAvatar(
                          initials: host.initials,
                          imageUrl: host.avatarUrl,
                          size: 54,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          host.name,
                          style: AppTypography.overline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            AzButton(
              label: l10n.agencyJoin,
              icon: Icons.mic,
              expand: true,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.agencyJoined)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AzButton(
              label: l10n.agencyManage,
              icon: Icons.manage_accounts,
              variant: AzButtonVariant.secondary,
              expand: true,
              onPressed: () =>
                  unawaited(context.push(AppRoutes.hostsManagement)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stat d'agence (compteur).
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          children: [
            Text(value, style: AppTypography.title),
            Text(label, style: AppTypography.overline),
          ],
        ),
      ),
    );
  }
}

/// Gestion des hôtes (D11-49) 🔒 : performances et revenus (mock).
class HostsManagementScreen extends StatelessWidget {
  /// Crée l'écran de gestion.
  const HostsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final hosts = MockUsers.pick(1, 8);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.agencyManage)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // Revenus du mois.
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppGradients.gold,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.agencyRevenue,
                    style: AppTypography.overline
                        .copyWith(color: const Color(0xB3231A05)),
                  ),
                  Text(
                    '💎 ${formatCompact(2400000)}',
                    style: AppTypography.h1
                        .copyWith(color: const Color(0xFF231A05)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            for (var i = 0; i < hosts.length; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      AppAvatar(
                        initials: hosts[i].initials,
                        imageUrl: hosts[i].avatarUrl,
                        size: 44,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hosts[i].name,
                              style: AppTypography.bodyStrong,
                            ),
                            Text(
                              '${l10n.agencyHours(20 + i * 7)} · '
                              '💎 ${formatCompact(40000 + i * 35000)}',
                              style: AppTypography.overline,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        i.isEven ? Icons.trending_up : Icons.trending_flat,
                        color: i.isEven
                            ? AppColors.success
                            : AppColors.textMedium,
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

/// Page de club (D11-50) : niveau, membres, salon du club.
class ClubScreen extends ConsumerWidget {
  /// Crée la page de club.
  const ClubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final members = MockUsers.pick(4, 12);
    final clubRoom = MockRooms.all[2];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.clubTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // Bannière du club + niveau.
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppGradients.wealth,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('🏆', style: TextStyle(fontSize: 40)),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'نادي نجوم الخليج',
                          style: AppTypography.h2,
                        ),
                      ),
                      RankBadge(rank: 2),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${l10n.levelN(12)} · ${members.length} '
                    '${l10n.clubMembers}',
                    style: AppTypography.overline
                        .copyWith(color: AppColors.textHigh),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const LevelProgressBar(progress: 0.7),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Salon du club.
            Text(l10n.clubRoom, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  Text(
                    clubRoom.countryFlag,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      clubRoom.name,
                      style: AppTypography.bodyStrong,
                    ),
                  ),
                  AzButton(
                    label: l10n.clubJoinRoom,
                    dense: true,
                    onPressed: () {
                      ref
                          .read(roomSessionProvider.notifier)
                          .enter(clubRoom);
                      unawaited(context.push(AppRoutes.room));
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Membres.
            Text(l10n.clubMembers, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final member in members)
                  SizedBox(
                    width: 70,
                    child: Column(
                      children: [
                        AppAvatar(
                          initials: member.initials,
                          imageUrl: member.avatarUrl,
                          size: 54,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          member.name,
                          style: AppTypography.overline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
