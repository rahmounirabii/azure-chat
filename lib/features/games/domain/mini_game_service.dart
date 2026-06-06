import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Mini-jeu du catalogue SDK (Ludo, UNO… — jamais développés sur mesure,
/// décision du cahier des charges).
class MiniGame {
  /// Crée la fiche du jeu.
  const MiniGame({
    required this.id,
    required this.name,
    required this.emoji,
    required this.minPlayers,
    required this.maxPlayers,
  });

  /// Identifiant SDK.
  final String id;

  /// Nom affiché.
  final String name;

  /// Emoji vitrine.
  final String emoji;

  /// Joueurs minimum.
  final int minPlayers;

  /// Joueurs maximum.
  final int maxPlayers;
}

/// Nature d'un événement de session.
enum GameEventType {
  /// Un joueur a rejoint la table.
  playerJoined,

  /// La partie démarre.
  started,

  /// À tel joueur de jouer.
  turn,

  /// Action de jeu (dé lancé, carte posée…) — texte du SDK.
  action,

  /// Partie terminée (le gagnant est dans [GameSessionEvent.player]).
  ended,
}

/// Événement poussé par la session de jeu (flux du SDK).
class GameSessionEvent {
  /// Crée l'événement.
  const GameSessionEvent({
    required this.type,
    this.player,
    this.text = '',
  });

  /// Nature.
  final GameEventType type;

  /// Joueur concerné (selon le type).
  final MiniUser? player;

  /// Détail affichable (action, annonce).
  final String text;
}

/// Session de jeu en cours dans un salon.
abstract interface class MiniGameSession {
  /// Jeu joué.
  MiniGame get game;

  /// Joueurs à table (mis à jour au fil des événements).
  List<MiniUser> get players;

  /// Flux des événements (rejoint / tour / action / fin).
  Stream<GameSessionEvent> get events;

  /// Quitte / termine la session (libère la surface du SDK).
  Future<void> quit();
}

/// Mini-jeux — **interface** dont dépend l'UI.
///
/// Implémentations : `MockMiniGameService` (session simulée — la scène de
/// jeu vit en démo) ; l'adaptateur réel (SUD MGP / ZEGO MiniGame) viendra
/// **sans toucher l'UI** dès les identifiants SDK fournis (bloquant
/// externe) — le jeton de session est déjà servi par `/games/token`.
abstract interface class MiniGameService {
  /// Catalogue des jeux disponibles.
  Future<List<MiniGame>> listGames();

  /// Démarre une session dans [roomId] avec les joueurs présents.
  Future<MiniGameSession> start({
    required String roomId,
    required String gameId,
    required List<MiniUser> candidates,
  });
}
