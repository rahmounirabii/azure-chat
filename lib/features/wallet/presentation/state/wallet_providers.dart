import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Solde de **coins** affiché (mock).
///
/// ⚠️ Principe de sécurité (docs/ARCHITECTURE.md) : le client n'a JAMAIS
/// autorité sur la valeur — ce notifier n'est qu'un affichage de maquette ;
/// la source de vérité sera le grand livre côté serveur.
class CoinsBalanceNotifier extends Notifier<int> {
  @override
  int build() => 66455;

  /// Tente de dépenser [amount]. Renvoie `false` si solde insuffisant.
  bool spend(int amount) {
    if (amount > state) return false;
    state -= amount;
    return true;
  }

  /// Crédite [amount] (recharge mock).
  void add(int amount) => state += amount;
}

/// Solde de coins (mock).
final coinsBalanceProvider = NotifierProvider<CoinsBalanceNotifier, int>(
  CoinsBalanceNotifier.new,
);
