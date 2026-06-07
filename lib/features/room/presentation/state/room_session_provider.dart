import 'dart:async';
import 'dart:math';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/room/data/rooms_api.dart';
import 'package:azure_chat/features/room/domain/chat_message.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/features/room/domain/room.dart';
import 'package:azure_chat/features/room/domain/room_audio_service.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Événement « entrée VIP » (déclenche l'overlay d'entrée 🎞️).
class EntryEvent {
  /// Crée un événement d'entrée.
  const EntryEvent({
    required this.id,
    required this.userName,
    required this.vipLevel,
    required this.vehicle,
  });

  /// Identifiant croissant (chaque id ne se rejoue qu'une fois).
  final int id;

  /// Pseudo de l'arrivant.
  final String userName;

  /// Palier VIP.
  final int vipLevel;

  /// Emoji du véhicule/monture.
  final String vehicle;
}

/// Événement « cadeau envoyé » (déclenche l'overlay plein écran 🎞️).
class GiftEvent {
  /// Crée un événement de cadeau.
  const GiftEvent({
    required this.id,
    required this.emoji,
    required this.qty,
    required this.priceCoins,
    this.comboCount = 1,
  });

  /// Identifiant croissant.
  final int id;

  /// Emoji du cadeau.
  final String emoji;

  /// Quantité de CET envoi.
  final int qty;

  /// Prix unitaire — calibre l'ampleur de l'animation.
  final int priceCoins;

  /// Combo cumulé ×N (compteur **serveur**, fenêtre 8 s — 8.4b) :
  /// toute la salle voit le même chiffre.
  final int comboCount;
}

/// Sac de la chance largué dans le salon (distribution de coins).
class LuckyBagState {
  /// Crée l'état du sac.
  const LuckyBagState({
    required this.fromName,
    required this.totalCoins,
    required this.remainingClaims,
    required this.claimedByMe,
  });

  /// Qui l'a envoyé.
  final String fromName;

  /// Cagnotte totale.
  final int totalCoins;

  /// Réclamations restantes.
  final int remainingClaims;

  /// Je l'ai déjà réclamé.
  final bool claimedByMe;
}

/// Bataille PK (salon vs salon) en cours.
class PkState {
  /// Crée l'état PK.
  const PkState({
    required this.myScore,
    required this.rivalScore,
    required this.secondsLeft,
  });

  /// Score de notre salon.
  final int myScore;

  /// Score du salon adverse.
  final int rivalScore;

  /// Secondes restantes.
  final int secondsLeft;
}

/// État complet d'une session de salon.
class RoomSessionState {
  /// Crée l'état de session.
  const RoomSessionState({
    required this.room,
    required this.seats,
    required this.messages,
    required this.onlineCount,
    required this.isMicOn,
    required this.isFollowingHost,
    required this.announcement,
    this.isMicModeFree = true,
    this.currentTrack,
    this.luckyBag,
    this.pk,
    this.entryEvent,
    this.giftEvent,
  });

  /// Salon affiché.
  final Room room;

  /// Sièges (0 = hôte, 1..8 invités).
  final List<Seat> seats;

  /// Flux de chat (du plus ancien au plus récent).
  final List<ChatMessage> messages;

  /// Compteur d'auditeurs en ligne.
  final int onlineCount;

  /// Mon micro (barre d'action).
  final bool isMicOn;

  /// Est-ce que je suis l'hôte (bouton suivre du header).
  final bool isFollowingHost;

  /// Annonce épinglée en haut du chat.
  final String announcement;

  /// Mode micro : libre (vrai) ou sur invitation (faux).
  final bool isMicModeFree;

  /// Musique de fond en cours (`null` = silence).
  final String? currentTrack;

  /// Sac de la chance actif.
  final LuckyBagState? luckyBag;

  /// Bataille PK en cours.
  final PkState? pk;

  /// Dernière entrée VIP (l'UI ne rejoue chaque id qu'une fois).
  final EntryEvent? entryEvent;

  /// Dernier cadeau envoyé.
  final GiftEvent? giftEvent;

  /// Copie modifiée. Les drapeaux `clear*` remettent les champs nuls.
  RoomSessionState copyWith({
    Room? room,
    List<Seat>? seats,
    List<ChatMessage>? messages,
    int? onlineCount,
    bool? isMicOn,
    bool? isFollowingHost,
    String? announcement,
    bool? isMicModeFree,
    String? currentTrack,
    bool clearTrack = false,
    LuckyBagState? luckyBag,
    bool clearLuckyBag = false,
    PkState? pk,
    bool clearPk = false,
    EntryEvent? entryEvent,
    GiftEvent? giftEvent,
  }) {
    return RoomSessionState(
      room: room ?? this.room,
      seats: seats ?? this.seats,
      messages: messages ?? this.messages,
      onlineCount: onlineCount ?? this.onlineCount,
      isMicOn: isMicOn ?? this.isMicOn,
      isFollowingHost: isFollowingHost ?? this.isFollowingHost,
      announcement: announcement ?? this.announcement,
      isMicModeFree: isMicModeFree ?? this.isMicModeFree,
      currentTrack: clearTrack ? null : (currentTrack ?? this.currentTrack),
      luckyBag: clearLuckyBag ? null : (luckyBag ?? this.luckyBag),
      pk: clearPk ? null : (pk ?? this.pk),
      entryEvent: entryEvent ?? this.entryEvent,
      giftEvent: giftEvent ?? this.giftEvent,
    );
  }
}

/// Session de salon **simulée** (phase maquette).
///
/// Fait vivre le salon : sièges qui parlent, messages qui tombent, entrées
/// VIP. Au câblage réel, l'intérieur de ce notifier sera remplacé par les
/// événements du SDK audio (ZEGOCLOUD/Agora) + le backend — l'UI, elle, ne
/// changera pas.
///
/// La maquette te donne le **rôle hôte** pour pouvoir tester tous les
/// contrôles (mute/kick/verrouillage) depuis la mini-carte utilisateur.
class RoomSessionNotifier extends Notifier<RoomSessionState?> {
  Timer? _speakTimer;
  Timer? _chatTimer;
  Timer? _eventTimer;
  Timer? _pkTimer;
  Timer? _bagTimer;
  StreamSubscription<Map<String, double>>? _levelsSub;
  StreamSubscription<RoomAudioUserEvent>? _audioUsersSub;
  StreamSubscription<RoomSeatsEvent>? _seatsSub;
  StreamSubscription<RoomGiftEvent>? _giftsSub;
  Timer? _liveRefreshTimer;

  /// Salon « live » courant (sièges autoritaires serveur en mode API).
  String? _liveRoomId;
  final _random = Random(7); // déterministe : démos reproductibles.
  var _messageId = 0;
  var _eventId = 0;

  static const _chatPool = <String>[
    'أهلاً بالجميع 🌹',
    'منوّر يا غالي ✨',
    'وين أهل المغرب؟ 🇲🇦',
    'صوتك رائع 🎶',
    'هاتوا الهدايا 🎁',
    '😂😂😂',
    'حياكم الله',
    'مين يلعب لودو؟ 🎲',
    'سلام من مصر 🇪🇬',
    'الجو حماس هنا 🔥',
  ];

  static const _vehicles = <String>['🏎️', '🦅', '🏇', '🛥️'];

  @override
  RoomSessionState? build() {
    ref.onDispose(_cancelTimers);
    return null;
  }

  /// Entre dans [room] : construit les sièges mock et lance la simulation.
  ///
  /// [asOwner] : vrai quand c'est **mon** salon (création) — je prends le
  /// siège d'hôte.
  void enter(Room room, {bool asOwner = false}) {
    _cancelTimers();
    final users = MockUsers.pick(room.name.hashCode.abs() % 10, 6);
    final host = asOwner
        ? const MiniUser(id: 'me', name: 'أنا', initials: 'أ')
        : users[0];

    final seats = <Seat>[
      // Hôte (siège 0) — cadre du tier du salon.
      Seat(
        index: 0,
        user: host,
        frameTier:
            room.tier == RoomTier.none ? RoomTier.gold : room.tier,
        charmLevel: 28,
        isSpeaking: true,
      ),
      Seat(index: 1, user: users[1], charmLevel: 12),
      Seat(index: 2, user: users[2], charmLevel: 7, isMuted: true),
      const Seat(index: 3),
      Seat(
        index: 4,
        user: users[3],
        charmLevel: 19,
        frameTier: RoomTier.silver,
      ),
      const Seat(index: 5, isLocked: true),
      Seat(index: 6, user: users[4], charmLevel: 4),
      const Seat(index: 7),
      Seat(
        index: 8,
        user: users[5],
        charmLevel: 33,
        frameTier: RoomTier.diamond,
      ),
    ];

    state = RoomSessionState(
      room: room,
      seats: seats,
      messages: [
        ChatMessage(
          id: _messageId++,
          type: ChatMessageType.system,
          text: 'مرحباً بك في ${room.name} — نتمنى لك وقتاً ممتعاً 🌙',
        ),
      ],
      onlineCount: room.participantCount,
      isMicOn: false,
      isFollowingHost: false,
      announcement: 'أهلاً وسهلاً في ${room.name} — احترم الجميع واستمتع 🌙',
    );

    // Qui parle : bascule aléatoire toutes les 1,2 s.
    _speakTimer = Timer.periodic(
      const Duration(milliseconds: 1200),
      (_) => _toggleRandomSpeaker(),
    );
    // Chat : un message toutes les ~2,8 s.
    _chatTimer = Timer.periodic(
      const Duration(milliseconds: 2800),
      (_) => _pushRandomChat(),
    );
    // Entrée VIP toutes les ~9 s.
    _eventTimer = Timer.periodic(
      const Duration(seconds: 9),
      (_) => _pushVipEntry(),
    );

    // ─── Sièges autoritaires (backend) quand l'API est configurée ───
    // La simulation construit le décor ; la VÉRITÉ des sièges arrive du
    // serveur (snapshot au join + push Web PubSub à chaque changement).
    final roomsApi = ref.read(roomsApiProvider);
    if (roomsApi != null) {
      _liveRoomId = room.id;
      _seatsSub = ref
          .read(chatRepositoryProvider)
          .roomSeats()
          .listen((event) {
        if (event.roomId == _liveRoomId) _applyServerSeats(event.seats);
      });
      // Cadeaux de la salle (8.4) : tout le monde rejoue l'événement
      // serveur ; l'envoyeur l'ignore (il a déjà joué l'optimiste).
      _giftsSub = ref
          .read(chatRepositoryProvider)
          .roomGifts()
          .listen((event) {
        if (event.roomId == _liveRoomId &&
            event.fromUserId != AppConfig.devUserId) {
          _displayGift(
            senderName: event.fromName,
            emoji: event.emoji,
            giftName: event.giftName,
            qty: event.qty,
            priceCoins: event.priceCoins,
            recipientName: _nameOf(event.toUserId),
            comboCount: event.comboCount,
          );
        }
      });
      unawaited(_joinLive(roomsApi, room.id, asOwner: asOwner));
      // Re-join périodique : ré-abonne la connexion WebSocket au groupe
      // (elle peut s'ouvrir APRÈS le premier join, ou se reconnecter) et
      // ré-applique le snapshot — l'état converge toujours.
      _liveRefreshTimer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => unawaited(_refreshLive()),
      );
    }

    // ─── Audio réel (ZEGOCLOUD) quand configuré ───
    final audio = ref.read(roomAudioServiceProvider);
    unawaited(
      audio.join(
        roomId: room.id,
        userId: AppConfig.devUserId,
        userName: AppConfig.devUserName,
      ),
    );
    // Mon vrai niveau de voix anime mon siège (remplace la simulation
    // pour MOI ; les utilisateurs fictifs gardent leurs timers).
    _levelsSub = audio.soundLevels.listen((levels) {
      final myLevel = levels['me'];
      if (myLevel == null) return;
      final s = state;
      if (s == null) return;
      state = s.copyWith(
        seats: [
          for (final seat in s.seats)
            if (seat.user?.id == 'me' && !seat.isMuted)
              seat.copyWith(isSpeaking: myLevel > 8)
            else
              seat,
        ],
      );
    });
    // Présence réelle d'autres devices dans le canal.
    _audioUsersSub = audio.userEvents.listen((event) {
      _system(
        event.joined
            ? '${event.userName} انضم إلى الغرفة (صوت مباشر) 🎧'
            : '${event.userName} غادر الغرفة 🎧',
      );
    });
  }

  /// Quitte le salon (stoppe la simulation et l'audio, masque le PiP).
  void leave() {
    _cancelTimers();
    final liveId = _liveRoomId;
    if (liveId != null) {
      _liveRoomId = null;
      unawaited(ref.read(roomsApiProvider)?.leave(liveId));
    }
    unawaited(ref.read(roomAudioServiceProvider).leave());
    state = null;
  }

  /// Rejoint le salon côté serveur : snapshot + (hôte) prise du siège 0.
  Future<void> _joinLive(
    RoomsApi api,
    String roomId, {
    required bool asOwner,
  }) async {
    try {
      final seats = await api.join(roomId);
      _applyServerSeats(seats);
      if (asOwner) {
        // Mon salon : je réclame le siège d'hôte — le serveur tranche et
        // le snapshot diffusé fera foi.
        await api.takeSeat(roomId, 0, AppConfig.devUserName);
      }
      // Le WebSocket peut s'être ouvert pendant le join : un second join
      // rapide garantit l'abonnement au groupe dès le départ.
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      await _refreshLive();
    } on Exception {
      _system('تعذّر الاتصال بمقاعد الخادم — وضع العرض فقط ⚠️');
    }
  }

  /// Re-join silencieux : ré-abonnement au groupe + snapshot frais.
  Future<void> _refreshLive() async {
    final api = ref.read(roomsApiProvider);
    final roomId = _liveRoomId;
    if (api == null || roomId == null) return;
    try {
      _applyServerSeats(await api.join(roomId));
    } on Exception {
      // Réseau : le prochain tick réessaiera.
    }
  }

  /// Applique le snapshot serveur : la vérité remplace la simulation.
  void _applyServerSeats(List<RemoteSeatState> server) {
    final s = state;
    if (s == null) return;
    final previous = {
      for (final seat in s.seats)
        if (seat.user != null) seat.user!.id: seat,
    };
    state = s.copyWith(
      seats: [
        for (final remote in server)
          Seat(
            index: remote.index,
            user: remote.userId == null
                ? null
                : _resolveUser(remote.userId!, remote.userName ?? ''),
            isLocked: remote.isLocked,
            isMuted: remote.isMuted,
            // L'anneau de voix suit l'occupant s'il était déjà là.
            isSpeaking: remote.userId != null &&
                (previous[remote.userId]?.isSpeaking ?? false),
            charmLevel: remote.userId == 'me'
                ? 24
                : previous[remote.userId]?.charmLevel ?? 0,
            frameTier: remote.index == 0 && remote.userId != null
                ? (s.room.tier == RoomTier.none
                    ? RoomTier.gold
                    : s.room.tier)
                : previous[remote.userId]?.frameTier ?? RoomTier.none,
          ),
      ],
    );
  }

  MiniUser _resolveUser(String id, String name) {
    if (id == 'me') {
      return const MiniUser(id: 'me', name: 'أنا', initials: 'أ');
    }
    final known = MockUsers.all.where((u) => u.id == id);
    if (known.isNotEmpty) return known.first;
    return MiniUser(
      id: id,
      name: name.isEmpty ? 'مستخدم' : name,
      initials: name.isEmpty ? '؟' : name.substring(0, 1),
    );
  }

  void _cancelTimers() {
    _speakTimer?.cancel();
    _chatTimer?.cancel();
    _eventTimer?.cancel();
    _pkTimer?.cancel();
    _bagTimer?.cancel();
    unawaited(_levelsSub?.cancel());
    unawaited(_audioUsersSub?.cancel());
    unawaited(_seatsSub?.cancel());
    _seatsSub = null;
    unawaited(_giftsSub?.cancel());
    _giftsSub = null;
    _liveRefreshTimer?.cancel();
    _liveRefreshTimer = null;
  }

  void _toggleRandomSpeaker() {
    final s = state;
    if (s == null) return;
    final occupied = s.seats
        .where((seat) => seat.user != null && !seat.isMuted)
        .toList();
    if (occupied.isEmpty) return;
    final target = occupied[_random.nextInt(occupied.length)];
    state = s.copyWith(
      seats: [
        for (final seat in s.seats)
          if (seat.index == target.index)
            seat.copyWith(isSpeaking: !seat.isSpeaking)
          else
            seat,
      ],
    );
  }

  void _pushRandomChat() {
    final s = state;
    if (s == null) return;
    final sender = MockUsers.all[_random.nextInt(MockUsers.all.length)];
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.text,
        senderName: sender.name,
        vipLevel: _random.nextInt(10) > 6 ? 2 + _random.nextInt(8) : null,
        text: _chatPool[_random.nextInt(_chatPool.length)],
      ),
      onlineDelta: _random.nextInt(3) - 1,
    );
  }

  void _pushVipEntry() {
    final s = state;
    if (s == null) return;
    final user = MockUsers.all[_random.nextInt(MockUsers.all.length)];
    final level = 4 + _random.nextInt(9);
    state = s.copyWith(
      entryEvent: EntryEvent(
        id: _eventId++,
        userName: user.name,
        vipLevel: level,
        vehicle: _vehicles[_random.nextInt(_vehicles.length)],
      ),
    );
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.system,
        text: '${user.name} انضم إلى الغرفة 👋',
      ),
      onlineDelta: 1,
    );
  }

  void _append(ChatMessage message, {int onlineDelta = 0}) {
    final s = state;
    if (s == null) return;
    // Garde une fenêtre raisonnable de 80 messages.
    final next = [...s.messages, message];
    state = s.copyWith(
      messages: next.length > 80 ? next.sublist(next.length - 80) : next,
      onlineCount: (s.onlineCount + onlineDelta).clamp(0, 999999),
    );
  }

  // ─── Actions utilisateur ───

  /// Bascule mon micro (publie/arrête réellement le flux quand l'audio
  /// ZEGOCLOUD est actif).
  void toggleMic() {
    final s = state;
    if (s == null) return;
    final on = !s.isMicOn;
    state = s.copyWith(isMicOn: on);
    unawaited(ref.read(roomAudioServiceProvider).setMicOn(on: on));
  }

  /// Suivre / ne plus suivre l'hôte.
  void toggleFollowHost() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(isFollowingHost: !s.isFollowingHost);
    if (!s.isFollowingHost) {
      _append(
        ChatMessage(
          id: _messageId++,
          type: ChatMessageType.system,
          text: 'بدأت بمتابعة المضيف ❤️',
        ),
      );
    }
  }

  /// Envoie mon message texte.
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.text,
        senderName: 'أنا',
        vipLevel: 8,
        text: text.trim(),
      ),
    );
  }

  /// Fenêtre de combo locale (mode démo, et repli si le serveur ne
  /// fournit pas le compteur) — même règle que le serveur : 8 s.
  final _localCombos = <String, ({int count, DateTime at})>{};

  int _bumpLocalCombo(String key, int qty) {
    final now = DateTime.now();
    final current = _localCombos[key];
    final count = current != null &&
            now.difference(current.at).inMilliseconds <= 8000
        ? current.count + qty
        : qty;
    _localCombos[key] = (count: count, at: now);
    return count;
  }

  /// Envoie un cadeau (moi) : affichage optimiste immédiat — la salle
  /// recevra le même événement via le frame serveur (8.4) et moi je
  /// l'ignorerai (déjà joué). [comboCount] vient de la réponse serveur
  /// (vérité commune) ; `null` = mode démo → fenêtre locale.
  void sendGift({
    required String emoji,
    required String giftName,
    required int qty,
    required int priceCoins,
    required String recipientName,
    int? comboCount,
  }) {
    _displayGift(
      senderName: 'أنا',
      emoji: emoji,
      giftName: giftName,
      qty: qty,
      priceCoins: priceCoins,
      recipientName: recipientName,
      comboCount:
          comboCount ?? _bumpLocalCombo('me|$emoji|$recipientName', qty),
    );
  }

  /// Affichage unifié d'un cadeau (envoi local optimiste OU événement
  /// serveur d'un autre membre) : ligne de chat 🎁 + animation de salon
  /// + score PK. **Aucune valeur** ne se règle ici (ledger serveur).
  void _displayGift({
    required String senderName,
    required String emoji,
    required String giftName,
    required int qty,
    required int priceCoins,
    required String recipientName,
    int comboCount = 1,
  }) {
    final s = state;
    if (s == null) return;
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.gift,
        senderName: senderName,
        vipLevel: 8,
        text: 'أرسل $giftName إلى $recipientName',
        giftEmoji: emoji,
        giftQty: qty,
      ),
    );
    final pk = state!.pk;
    state = state!.copyWith(
      giftEvent: GiftEvent(
        id: _eventId++,
        emoji: emoji,
        qty: qty,
        priceCoins: priceCoins,
        comboCount: comboCount,
      ),
      // En PK, chaque cadeau soutient notre salon.
      pk: pk == null
          ? null
          : PkState(
              myScore: pk.myScore + (priceCoins * qty) ~/ 10,
              rivalScore: pk.rivalScore,
              secondsLeft: pk.secondsLeft,
            ),
    );
  }

  /// Nom affichable d'un membre : occupant de siège connu, sinon vivier
  /// mock, sinon « المضيف » (receveur par défaut des cadeaux).
  String _nameOf(String userId) {
    final s = state;
    if (s != null) {
      for (final seat in s.seats) {
        if (seat.user?.id == userId) return seat.user!.name;
      }
    }
    final known = MockUsers.all.where((u) => u.id == userId);
    if (known.isNotEmpty) return known.first.name;
    return 'المضيف';
  }

  // ─── Contrôles hôte 🔒 (la maquette te donne le rôle hôte) ───

  Seat? _seatAt(int index) {
    final s = state;
    if (s == null) return null;
    return s.seats.firstWhere((seat) => seat.index == index);
  }

  void _updateSeat(int index, Seat Function(Seat) update) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(
      seats: [
        for (final seat in s.seats)
          if (seat.index == index) update(seat) else seat,
      ],
    );
  }

  /// Vrai si les sièges sont pilotés par le serveur (mode API).
  bool get _live => _liveRoomId != null;

  /// Envoie une action d'hôte au serveur (le push mettra l'état à jour).
  void _hostActionLive(int index, String action) {
    final api = ref.read(roomsApiProvider);
    final roomId = _liveRoomId;
    if (api == null || roomId == null) return;
    unawaited(() async {
      final ok = await api.hostAction(roomId, index, action);
      if (!ok) _system('هذا الإجراء للمضيف فقط ✋');
    }());
  }

  /// Coupe/rétablit le micro d'un siège.
  void hostToggleMute(int index) {
    if (_live) {
      final muted = _seatAt(index)?.isMuted ?? false;
      _hostActionLive(index, muted ? 'unmute' : 'mute');
      return;
    }
    _updateSeat(
      index,
      (seat) => seat.copyWith(isMuted: !seat.isMuted, isSpeaking: false),
    );
  }

  /// Expulse l'occupant d'un siège.
  void hostKick(int index) {
    final seat = _seatAt(index);
    final name = seat?.user?.name;
    if (_live) {
      _hostActionLive(index, 'kick');
      return;
    }
    _updateSeat(
      index,
      (s) => Seat(index: s.index),
    );
    if (name != null) {
      _append(
        ChatMessage(
          id: _messageId++,
          type: ChatMessageType.system,
          text: 'تم طرد $name من الغرفة 🔨',
        ),
      );
    }
  }

  /// Verrouille/déverrouille un siège vide.
  void hostToggleLock(int index) {
    if (_live) {
      final locked = _seatAt(index)?.isLocked ?? false;
      _hostActionLive(index, locked ? 'unlock' : 'lock');
      return;
    }
    _updateSeat(
      index,
      (seat) => seat.user == null
          ? seat.copyWith(isLocked: !seat.isLocked)
          : seat,
    );
  }

  /// Monter sur scène 🎤 : je m'assois sur un siège vide non verrouillé.
  void takeSeat(int index) {
    final seat = _seatAt(index);
    if (seat == null || seat.user != null || seat.isLocked) return;
    if (_live) {
      // Le serveur tranche (transaction) ; le push appliquera l'état.
      final api = ref.read(roomsApiProvider)!;
      final roomId = _liveRoomId!;
      unawaited(() async {
        final ok =
          await api.takeSeat(roomId, index, AppConfig.devUserName);
        _system(
          ok ? 'أنا صعد إلى المسرح 🎤' : 'المقعد غير متاح — سبقك أحدهم ✋',
        );
      }());
      return;
    }
    _updateSeat(
      index,
      (s) => s.copyWith(
        user: const MiniUser(id: 'me', name: 'أنا', initials: 'أ'),
        charmLevel: 24,
        isSpeaking: true,
      ),
    );
    _system('أنا صعد إلى المسرح 🎤');
  }

  /// Coupe le micro de tous les sièges occupés (sauf l'hôte).
  void hostMuteAll() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(
      seats: [
        for (final seat in s.seats)
          if (seat.index > 0 && seat.user != null)
            seat.copyWith(isMuted: true, isSpeaking: false)
          else
            seat,
      ],
    );
    _system('قام المضيف بكتم جميع المقاعد 🔇');
  }

  /// Bascule le mode micro : libre ⇆ sur invitation.
  void hostToggleMicMode() {
    final s = state;
    if (s == null) return;
    final free = !s.isMicModeFree;
    state = s.copyWith(isMicModeFree: free);
    _system(free ? 'المايك أصبح حراً للجميع 🎙️' : 'المايك أصبح بدعوة فقط ✋');
  }

  /// Met à jour les paramètres du salon (nom, annonce, bienvenue, verrou…).
  void hostUpdateSettings({
    String? name,
    String? announcement,
    bool? isLocked,
    List<String>? tags,
  }) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(
      room: s.room.copyWith(
        name: name ?? s.room.name,
        isLocked: isLocked ?? s.room.isLocked,
        tags: tags ?? s.room.tags,
      ),
      announcement: announcement,
    );
    _system('تم تحديث إعدادات الغرفة ⚙️');
  }

  /// Lance/change la musique de fond.
  void setTrack(String track) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(currentTrack: track);
    _system('المضيف شغّل « $track » 🎵');
  }

  /// Coupe la musique.
  void stopMusic() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(clearTrack: true);
  }

  /// Largue un sac de la chance ([totalCoins] répartis sur [claims] parts).
  void dropLuckyBag({required int totalCoins, required int claims}) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(
      luckyBag: LuckyBagState(
        fromName: 'أنا',
        totalCoins: totalCoins,
        remainingClaims: claims,
        claimedByMe: false,
      ),
    );
    _system('أنا أرسل حقيبة حظ بقيمة $totalCoins 🧧 — اضغطوا بسرعة!');
    // Le sac expire après 45 s.
    _bagTimer?.cancel();
    _bagTimer = Timer(const Duration(seconds: 45), () {
      final cur = state;
      if (cur?.luckyBag != null) {
        state = cur!.copyWith(clearLuckyBag: true);
      }
    });
  }

  /// Réclame ma part du sac. Renvoie le gain (0 si déjà pris/épuisé).
  int claimLuckyBag() {
    final s = state;
    final bag = s?.luckyBag;
    if (s == null || bag == null) return 0;
    if (bag.claimedByMe || bag.remainingClaims <= 0) return 0;
    final share = bag.totalCoins ~/ (bag.remainingClaims + 1);
    final gain = share + _random.nextInt(share + 1);
    final remaining = bag.remainingClaims - 1;
    state = s.copyWith(
      luckyBag: remaining <= 0
          ? null
          : LuckyBagState(
              fromName: bag.fromName,
              totalCoins: bag.totalCoins - gain,
              remainingClaims: remaining,
              claimedByMe: true,
            ),
      clearLuckyBag: remaining <= 0,
    );
    _system('ربحت $gain 🪙 من حقيبة ${bag.fromName} 🎉');
    return gain;
  }

  /// Démarre une bataille PK de [durationSeconds].
  void startPk({int durationSeconds = 180}) {
    final s = state;
    if (s == null) return;
    state = s.copyWith(
      pk: PkState(myScore: 0, rivalScore: 0, secondsLeft: durationSeconds),
    );
    _system('بدأت معركة PK ⚔️ — ادعموا غرفتكم بالهدايا!');
    _pkTimer?.cancel();
    _pkTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final cur = state;
      final pk = cur?.pk;
      if (cur == null || pk == null) return;
      if (pk.secondsLeft <= 1) {
        _pkTimer?.cancel();
        final won = pk.myScore >= pk.rivalScore;
        state = cur.copyWith(clearPk: true);
        _system(
          won ? 'فزنا بالـ PK! 🏆🎉' : 'خسرنا هذه الجولة 😤 — الثأر قريب',
        );
        return;
      }
      // L'adversaire marque aléatoirement.
      final rivalGain =
          _random.nextInt(10) > 6 ? _random.nextInt(60) : 0;
      state = cur.copyWith(
        pk: PkState(
          myScore: pk.myScore,
          rivalScore: pk.rivalScore + rivalGain,
          secondsLeft: pk.secondsLeft - 1,
        ),
      );
    });
  }

  /// Arrête la bataille PK.
  void stopPk() {
    final s = state;
    if (s == null) return;
    _pkTimer?.cancel();
    state = s.copyWith(clearPk: true);
  }

  /// Message système utilitaire.
  /// Annonce système publique (lancement de jeu, événements de salon).
  void announce(String text) => _system(text);

  void _system(String text) {
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.system,
        text: text,
      ),
    );
  }
}

/// Session de salon en cours (`null` quand on n'écoute rien).
final roomSessionProvider =
    NotifierProvider<RoomSessionNotifier, RoomSessionState?>(
  RoomSessionNotifier.new,
);
