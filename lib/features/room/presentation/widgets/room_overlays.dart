import 'dart:math';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Overlay d'animation de cadeau 🎞️ — **proportionné à la valeur** :
/// petit prix = pop discret ; luxe = plein écran, halo, secousse.
class GiftAnimationOverlay extends StatelessWidget {
  /// Crée l'overlay pour [event].
  const GiftAnimationOverlay({required this.event, super.key});

  /// Événement de cadeau à rejouer.
  final GiftEvent event;

  /// Ampleur (0 = petit, 1 = moyen, 2 = spectaculaire).
  int get _magnitude => switch (event.priceCoins) {
        >= 1000 => 2,
        >= 100 => 1,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final size = switch (_magnitude) { 2 => 150.0, 1 => 110.0, _ => 80.0 };
    final duration = switch (_magnitude) { 2 => 2000, 1 => 1400, _ => 900 };

    Widget emoji = Text(
      event.emoji,
      style: TextStyle(fontSize: size),
    );

    emoji = emoji
        .animate(key: ValueKey('gift-${event.id}'))
        .scale(
          begin: const Offset(0.2, 0.2),
          end: const Offset(1, 1),
          duration: 450.ms,
          curve: Curves.easeOutBack,
        )
        .then(delay: (duration - 800).ms)
        .scale(
          end: const Offset(1.6, 1.6),
          duration: 350.ms,
        )
        .fadeOut(duration: 350.ms);

    if (_magnitude == 2) {
      // Le gros cadeau « claque » : halo tournant + secousse.
      emoji = Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  Color(0x00E6B450),
                  Color(0x59E6B450),
                  Color(0x00E6B450),
                  Color(0x59FF3D77),
                  Color(0x00E6B450),
                ],
              ),
            ),
          )
              .animate(key: ValueKey('halo-${event.id}'))
              .rotate(duration: duration.ms)
              .fadeOut(delay: (duration - 400).ms, duration: 400.ms),
          emoji.animate().shake(hz: 3, duration: 500.ms, delay: 450.ms),
        ],
      );
    }

    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            emoji,
            const SizedBox(height: AppSpacing.sm),
            // Compteur de combo ×N — **compteur serveur** (8.4b,
            // fenêtre 8 s) : toute la salle voit le même chiffre, qui
            // « pop » à chaque rafale (clé = valeur du combo).
            if (event.comboCount > 1)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppGradients.cp,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    '×${event.comboCount}',
                    style: AppTypography.h1
                        .copyWith(color: AppColors.textHigh),
                  ),
                ),
              )
                  .animate(
                    key: ValueKey('combo-${event.comboCount}'),
                  )
                  .scale(
                    begin: const Offset(0.3, 0.3),
                    duration: 400.ms,
                    delay: 250.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeOut(delay: (duration - 350).ms, duration: 300.ms),
          ],
        ),
      ),
    );
  }
}

/// Bannière d'entrée VIP 🎞️ qui traverse l'écran (véhicule/monture).
class EntryEffectOverlay extends StatelessWidget {
  /// Crée la bannière pour [event].
  const EntryEffectOverlay({required this.event, super.key});

  /// Événement d'entrée à rejouer.
  final EntryEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppGradients.vip,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: AppShadows.vipGlow,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.vehicle,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.vipEntry(event.userName, event.vipLevel),
                  style: AppTypography.bodyStrong,
                ),
              ],
            ),
          ),
        )
            .animate(key: ValueKey('entry-${event.id}'))
            .slideX(
              begin: -1.2,
              end: 0,
              duration: 600.ms,
              curve: Curves.easeOutCubic,
            )
            .then(delay: 1800.ms)
            .slideX(end: 1.2, duration: 500.ms, curve: Curves.easeInCubic)
            .fadeOut(duration: 400.ms),
      ),
    );
  }
}

/// Réaction emoji flottante : monte depuis la barre d'action et s'évanouit.
class FloatingReaction extends StatelessWidget {
  /// Crée une réaction (id unique pour rejouer l'animation).
  const FloatingReaction({
    required this.emoji,
    required this.id,
    super.key,
  });

  /// Emoji affiché.
  final String emoji;

  /// Identifiant unique de la réaction.
  final int id;

  @override
  Widget build(BuildContext context) {
    // Trajectoire légèrement aléatoire mais reproductible par id.
    final random = Random(id);
    final dx = 0.3 + random.nextDouble() * 0.4;
    final drift = (random.nextDouble() - 0.5) * 80;

    return IgnorePointer(
      child: Align(
        alignment: FractionalOffset(dx, 1),
        child: Text(emoji, style: const TextStyle(fontSize: 30))
            .animate(key: ValueKey('reaction-$id'))
            .moveY(begin: -40, end: -420, duration: 1800.ms)
            .moveX(end: drift, duration: 1800.ms, curve: Curves.easeInOut)
            .scaleXY(begin: 0.6, end: 1.2, duration: 500.ms)
            .fadeOut(delay: 1100.ms, duration: 700.ms),
      ),
    );
  }
}
