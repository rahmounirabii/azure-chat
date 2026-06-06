import 'dart:async';
import 'dart:math';

import 'package:azure_chat/features/room/domain/chat_message.dart';
import 'package:azure_chat/features/room/domain/room.dart';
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
  });

  /// Identifiant croissant.
  final int id;

  /// Emoji du cadeau.
  final String emoji;

  /// Quantité (combo ×N).
  final int qty;

  /// Prix unitaire — calibre l'ampleur de l'animation.
  final int priceCoins;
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

  /// Dernière entrée VIP (l'UI ne rejoue chaque id qu'une fois).
  final EntryEvent? entryEvent;

  /// Dernier cadeau envoyé.
  final GiftEvent? giftEvent;

  /// Copie modifiée.
  RoomSessionState copyWith({
    List<Seat>? seats,
    List<ChatMessage>? messages,
    int? onlineCount,
    bool? isMicOn,
    bool? isFollowingHost,
    EntryEvent? entryEvent,
    GiftEvent? giftEvent,
  }) {
    return RoomSessionState(
      room: room,
      seats: seats ?? this.seats,
      messages: messages ?? this.messages,
      onlineCount: onlineCount ?? this.onlineCount,
      isMicOn: isMicOn ?? this.isMicOn,
      isFollowingHost: isFollowingHost ?? this.isFollowingHost,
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
  void enter(Room room) {
    _cancelTimers();
    final users = MockUsers.pick(room.name.hashCode.abs() % 10, 6);

    final seats = <Seat>[
      // Hôte (siège 0) — cadre du tier du salon.
      Seat(
        index: 0,
        user: users[0],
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
  }

  /// Quitte le salon (stoppe la simulation, masque le PiP).
  void leave() {
    _cancelTimers();
    state = null;
  }

  void _cancelTimers() {
    _speakTimer?.cancel();
    _chatTimer?.cancel();
    _eventTimer?.cancel();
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

  /// Bascule mon micro.
  void toggleMic() {
    final s = state;
    if (s != null) state = s.copyWith(isMicOn: !s.isMicOn);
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

  /// Envoie un cadeau : message + événement d'animation plein écran.
  void sendGift({
    required String emoji,
    required String giftName,
    required int qty,
    required int priceCoins,
    required String recipientName,
  }) {
    final s = state;
    if (s == null) return;
    _append(
      ChatMessage(
        id: _messageId++,
        type: ChatMessageType.gift,
        senderName: 'أنا',
        vipLevel: 8,
        text: 'أرسل $giftName إلى $recipientName',
        giftEmoji: emoji,
        giftQty: qty,
      ),
    );
    state = state!.copyWith(
      giftEvent: GiftEvent(
        id: _eventId++,
        emoji: emoji,
        qty: qty,
        priceCoins: priceCoins,
      ),
    );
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

  /// Coupe/rétablit le micro d'un siège.
  void hostToggleMute(int index) {
    _updateSeat(
      index,
      (seat) => seat.copyWith(isMuted: !seat.isMuted, isSpeaking: false),
    );
  }

  /// Expulse l'occupant d'un siège.
  void hostKick(int index) {
    final seat = _seatAt(index);
    final name = seat?.user?.name;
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
    _updateSeat(
      index,
      (seat) => seat.user == null
          ? seat.copyWith(isLocked: !seat.isLocked)
          : seat,
    );
  }
}

/// Session de salon en cours (`null` quand on n'écoute rien).
final roomSessionProvider =
    NotifierProvider<RoomSessionNotifier, RoomSessionState?>(
  RoomSessionNotifier.new,
);
