import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:flutter/material.dart';

/// Action choisie sur la mini-carte.
enum MiniCardAction {
  /// Envoyer un cadeau à cet utilisateur.
  gift,

  /// Voir son profil complet.
  profile,

  /// 🔒 Couper/rétablir son micro.
  toggleMute,

  /// 🔒 L'expulser du salon.
  kick,

  /// Le signaler (Trust & Safety).
  report,
}

/// Ouvre la mini-carte d'un occupant de siège ; renvoie l'action choisie.
Future<MiniCardAction?> showUserMiniCard(
  BuildContext context, {
  required Seat seat,
}) {
  return showModalBottomSheet<MiniCardAction>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => _UserMiniCard(seat: seat),
  );
}

/// Mini-carte utilisateur (D4-13) : identité + niveaux + actions sociales
/// + contrôles hôte 🔒 (actifs en maquette : tu as le rôle hôte).
class _UserMiniCard extends StatelessWidget {
  const _UserMiniCard({required this.seat});

  final Seat seat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = seat.user!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Identité.
            AppAvatar(
              initials: user.initials,
              imageUrl: user.avatarUrl,
              size: 72,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(user.name, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                const VipBadge(level: 6),
                const WealthLevelBadge(level: 21),
                CharmLevelBadge(level: seat.charmLevel),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Actions sociales.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _CardAction(
                  icon: Icons.card_giftcard,
                  label: l10n.miniGift,
                  color: AppColors.gold400,
                  onTap: () =>
                      Navigator.of(context).pop(MiniCardAction.gift),
                ),
                _CardAction(
                  icon: Icons.person_add,
                  label: l10n.follow,
                  color: AppColors.cpMagenta,
                  onTap: () => Navigator.of(context).pop(),
                ),
                _CardAction(
                  icon: Icons.alternate_email,
                  label: l10n.miniMention,
                  color: AppColors.info,
                  onTap: () => Navigator.of(context).pop(),
                ),
                _CardAction(
                  icon: Icons.badge,
                  label: l10n.miniProfile,
                  color: AppColors.premiumViolet,
                  onTap: () =>
                      Navigator.of(context).pop(MiniCardAction.profile),
                ),
              ],
            ),
            const Divider(height: AppSpacing.xl),

            // Contrôles hôte 🔒.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _CardAction(
                  icon: seat.isMuted ? Icons.mic : Icons.mic_off,
                  label: seat.isMuted ? l10n.hostUnmute : l10n.hostMute,
                  color: AppColors.warning,
                  onTap: () =>
                      Navigator.of(context).pop(MiniCardAction.toggleMute),
                ),
                _CardAction(
                  icon: Icons.gavel,
                  label: l10n.hostKick,
                  color: AppColors.error,
                  onTap: () =>
                      Navigator.of(context).pop(MiniCardAction.kick),
                ),
                _CardAction(
                  icon: Icons.flag,
                  label: l10n.report,
                  color: AppColors.textMedium,
                  onTap: () =>
                      Navigator.of(context).pop(MiniCardAction.report),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton d'action de la mini-carte.
class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: AppSpacing.xs),
            Text(label, style: AppTypography.overline),
          ],
        ),
      ),
    );
  }
}
