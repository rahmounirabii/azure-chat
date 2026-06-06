import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Tableaux des classements (D10-47, ordre des onglets).
enum RankingBoard {
  /// Couples (CP).
  cp,

  /// Richesse (coins offerts).
  wealth,

  /// Charme (diamants reçus).
  charm,

  /// Salons.
  rooms,

  /// Donateurs.
  donors,

  /// Receveurs.
  receivers,

  /// Étoiles montantes.
  stars,

  /// Agences.
  agencies,
}

/// Portée temporelle d'un classement.
enum RankingScope {
  /// Aujourd'hui.
  day,

  /// Cette semaine.
  week,

  /// Ce mois.
  month,

  /// Depuis toujours.
  all,
}

/// Ligne d'un classement : utilisateur + score.
typedef RankingEntry = ({MiniUser user, int score});

/// Classements — **interface** dont dépend l'UI. Contrat de repository
/// (mock ⇄ API) ; d'autres méthodes arriveront (page suivante, mon rang…).
// ignore: one_member_abstracts
abstract interface class RankingsRepository {
  /// Top 10 du tableau [board] sur la portée [scope].
  Future<List<RankingEntry>> fetchBoard(
    RankingBoard board,
    RankingScope scope,
  );
}
