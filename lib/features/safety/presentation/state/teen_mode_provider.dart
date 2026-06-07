import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mode mineurs (9.4 — docs/TRUST_SAFETY.md) : quand il est actif, les
/// **fonctionnalités sensibles sont bloquées** — recharge, boutique et
/// envoi de cadeaux (aucune dépense possible).
///
/// Portée session pour l'instant ; sera persisté avec le profil serveur
/// (et verrouillé par l'âge déclaré) quand le backend de profils
/// arrivera — l'app est par ailleurs **18+ à l'inscription**.
class TeenMode extends Notifier<bool> {
  @override
  bool build() => false;

  /// Active/désactive le mode.
  // ignore: avoid_positional_boolean_parameters, use_setters_to_change_properties
  void set(bool value) => state = value;
}

/// Vrai quand le mode mineurs est actif.
final teenModeProvider = NotifierProvider<TeenMode, bool>(TeenMode.new);
