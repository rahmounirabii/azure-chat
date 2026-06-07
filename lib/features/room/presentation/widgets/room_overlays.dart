import 'dart:math';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:azure_chat/features/room/presentation/widgets/gift_spectacle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Overlay d'animation de cadeau 🎞️ — délègue au **spectacle signature**
/// « الانفجار السماوي » ([GiftSpectacle]) : trajectoire, ondes de choc,
/// gerbe or/azur, soleil tournant et pluie d'emojis pour le luxe.
class GiftAnimationOverlay extends StatelessWidget {
  /// Crée l'overlay pour [event].
  const GiftAnimationOverlay({required this.event, super.key});

  /// Événement de cadeau à rejouer.
  final GiftEvent event;

  @override
  Widget build(BuildContext context) => GiftSpectacle(event: event);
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
