import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';

/// Barre de bataille PK ⚔️ : notre score vs l'adversaire + minuteur.
///
/// La part dorée (notre camp) grandit avec les cadeaux envoyés ; le camp
/// adverse marque tout seul (simulation).
class PkBattleBar extends StatelessWidget {
  /// Crée la barre pour [pk].
  const PkBattleBar({required this.pk, super.key});

  /// État de la bataille.
  final PkState pk;

  String get _timer {
    final m = (pk.secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (pk.secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = pk.myScore + pk.rivalScore;
    // Part de notre camp (0,5 quand 0-0).
    final myShare = total == 0 ? 0.5 : pk.myScore / total;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '⚔️ ${l10n.pkOurRoom} ${formatCompact(pk.myScore)}',
                style: AppTypography.overline
                    .copyWith(color: AppColors.gold400),
              ),
              const Spacer(),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bg800,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(_timer, style: AppTypography.overline),
                ),
              ),
              const Spacer(),
              Text(
                '${formatCompact(pk.rivalScore)} ${l10n.pkRivalRoom} 😈',
                style: AppTypography.overline
                    .copyWith(color: AppColors.wealthCyan),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Jauge or vs cyan.
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: (myShare * 1000).round().clamp(1, 999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration:
                          const BoxDecoration(gradient: AppGradients.gold),
                    ),
                  ),
                  Expanded(
                    flex: ((1 - myShare) * 1000).round().clamp(1, 999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: const BoxDecoration(
                        gradient: AppGradients.wealth,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
