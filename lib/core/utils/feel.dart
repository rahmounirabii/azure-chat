import 'dart:async';

import 'package:flutter/services.dart';

/// Retours haptiques + sonores centralisés 🎞️.
///
/// Règle (UX_UI_SPEC §A) : **chaque action a un retour visuel + sonore +
/// haptique**. Le son utilise le clic système (zéro asset) ; le vrai sound
/// design (assets dédiés) viendra avec les assets finaux.
abstract final class Feel {
  /// Tap standard (boutons, tuiles) : impact léger + clic.
  static void tap() {
    unawaited(HapticFeedback.lightImpact());
    unawaited(SystemSound.play(SystemSoundType.click));
  }

  /// Sélection (onglets, chips, sièges) : tick discret.
  static void select() {
    unawaited(HapticFeedback.selectionClick());
  }

  /// Réussite (réclamation, achat, like) : impact moyen.
  static void success() {
    unawaited(HapticFeedback.mediumImpact());
  }

  /// Événement spectaculaire (gros cadeau, jackpot) : impact lourd.
  static void heavy() {
    unawaited(HapticFeedback.heavyImpact());
  }
}
