import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gère l'habillage saisonnier actif de l'application.
///
/// La bascule (réglages, événement saisonnier côté serveur plus tard) se fait
/// via [SeasonalSkinNotifier.set] ; le thème global se reconstruit à chaud.
class SeasonalSkinNotifier extends Notifier<SeasonalSkin> {
  @override
  SeasonalSkin build() => SeasonalSkin.royalNight;

  /// Active l'habillage [skin] (re-thème toute l'app).
  // ignore: use_setters_to_change_properties — API de Notifier, pas un setter.
  void set(SeasonalSkin skin) => state = skin;
}

/// Habillage saisonnier actif (par défaut : bleu nuit royal).
final seasonalSkinProvider =
    NotifierProvider<SeasonalSkinNotifier, SeasonalSkin>(
  SeasonalSkinNotifier.new,
);
