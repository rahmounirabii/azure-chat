import 'dart:async';
import 'dart:convert';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/core/utils/relative_time.dart';
import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/features/room/domain/seat.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Implémentation **réelle** de [ChatRepository] : messages persistés sur
/// l'API backend (Azure SQL) et **poussés en temps réel par Azure Web
/// PubSub** (WebSocket). Activée par `--dart-define=API_BASE_URL=…` ;
/// le mock reste le mode démo.
///
/// Convention : l'identifiant de conversation **est** l'identifiant de
/// l'interlocuteur (une conversation par paire d'utilisateurs).
class RemoteChatRepository implements ChatRepository {
  /// Crée le repository réel.
  RemoteChatRepository(this._client);

  final ApiClient _client;

  // Les deux flux (messages + présence) partagent UNE connexion WebSocket,
  // démarrée par le premier auditeur de l'un ou l'autre.
  late final StreamController<ChatEvent> _events =
      StreamController<ChatEvent>.broadcast(
    onListen: _ensureConnected,
    onCancel: _maybeDisconnect,
  );
  late final StreamController<PresenceEvent> _presence =
      StreamController<PresenceEvent>.broadcast(
    onListen: _ensureConnected,
    onCancel: _maybeDisconnect,
  );
  late final StreamController<RoomSeatsEvent> _seats =
      StreamController<RoomSeatsEvent>.broadcast(
    onListen: _ensureConnected,
    onCancel: _maybeDisconnect,
  );
  late final StreamController<RoomGiftEvent> _gifts =
      StreamController<RoomGiftEvent>.broadcast(
    onListen: _ensureConnected,
    onCancel: _maybeDisconnect,
  );
  WebSocketChannel? _channel;
  var _connecting = false;
  var _closed = false;

  bool get _hasListeners =>
      _events.hasListener ||
      _presence.hasListener ||
      _seats.hasListener ||
      _gifts.hasListener;

  void _ensureConnected() {
    if (_connecting) return;
    _connecting = true;
    _closed = false;
    unawaited(_connect());
  }

  void _maybeDisconnect() {
    if (!_hasListeners) _disconnect();
  }

  MiniUser _peer(String id, String name) {
    // Les interlocuteurs seedés (u1…) gardent leur avatar du vivier mock.
    final known = MockUsers.all.where((u) => u.id == id);
    return MiniUser(
      id: id,
      name: name,
      initials: name.isEmpty ? '؟' : name.substring(0, 1),
      avatarUrl: known.isEmpty ? null : known.first.avatarUrl,
    );
  }

  DmMessage _message(Map<String, dynamic> json) {
    return DmMessage(
      id: (json['id'] as num).toInt(),
      fromMe: json['fromMe'] as bool,
      type: DmType.values.byName(json['type'] as String),
      text: (json['text'] as String?) ?? '',
      giftEmoji: json['giftEmoji'] as String?,
      voiceSeconds: (json['voiceSeconds'] as num?)?.toInt(),
      voiceUrl: json['voiceUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)?.toLocal()
          : null,
    );
  }

  @override
  Future<List<Conversation>> fetchConversations() async {
    // Au démarrage à froid, la 1ʳᵉ requête part pendant que l'app
    // charge tout (moteur, .so audio, négociation WebSocket) et peut
    // dépasser le timeout. Un re-essai unique évite à l'utilisateur de
    // tomber sur une liste en erreur (le pull-to-refresh reste le filet).
    List<dynamic> json;
    try {
      json = await _client.getList('/chat/conversations');
    } on Exception {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      json = await _client.getList('/chat/conversations');
    }
    return [
      for (final item in json.cast<Map<String, dynamic>>())
        Conversation(
          id: item['peerId'] as String,
          peer: _peer(
            item['peerId'] as String,
            item['peerName'] as String,
          ),
          lastMessage: (item['lastMessage'] as String?) ?? '',
          timeLabel: relativeTimeLabel(
            DateTime.parse(item['updatedAt'] as String),
          ),
          unreadCount: (item['unreadCount'] as num?)?.toInt() ?? 0,
          isOnline: item['isOnline'] as bool? ?? false,
        ),
    ];
  }

  @override
  Future<List<DmMessage>> fetchMessages(String conversationId) async {
    final json = await _client.getList('/chat/$conversationId/messages');
    return [
      for (final item in json.cast<Map<String, dynamic>>()) _message(item),
    ];
  }

  @override
  Future<void> send(String conversationId, DmMessage message) async {
    final (status, json) =
        await _client.postJson(
      '/chat/$conversationId/messages'
      '?userName=${Uri.encodeComponent(AppConfig.devUserName)}',
      {
      'type': message.type.name,
      'text': message.text,
      if (message.giftEmoji != null) 'giftEmoji': message.giftEmoji,
      if (message.voiceSeconds != null)
        'voiceSeconds': message.voiceSeconds,
      if (message.voiceUrl != null) 'voiceUrl': message.voiceUrl,
      if (message.imageUrl != null) 'imageUrl': message.imageUrl,
    });
    if (status != 200 && status != 201) {
      throw StateError('chat → HTTP $status : ${json['message']}');
    }
  }

  @override
  Stream<ChatEvent> incoming() => _events.stream;

  @override
  Stream<PresenceEvent> presence() => _presence.stream;

  @override
  Stream<RoomSeatsEvent> roomSeats() => _seats.stream;

  @override
  Stream<RoomGiftEvent> roomGifts() => _gifts.stream;

  /// Négocie l'URL d'accès Web PubSub puis ouvre le WebSocket ; reconnexion
  /// automatique (3 s) tant qu'un des flux a des auditeurs.
  Future<void> _connect() async {
    while (!_closed && _hasListeners) {
      try {
        final negotiation = await _client.getJson('/chat/negotiate');
        final channel = WebSocketChannel.connect(
          Uri.parse(negotiation['url'] as String),
        );
        _channel = channel;
        await for (final frame in channel.stream) {
          final json = jsonDecode(frame as String) as Map<String, dynamic>;
          // Une seule connexion, deux types de trames.
          switch (json['type']) {
            case 'dm':
              _events.add(
                (
                  conversationId: json['peerId'] as String,
                  message:
                      _message(json['message'] as Map<String, dynamic>),
                ),
              );
            case 'presence':
              _presence.add(
                (
                  userId: json['userId'] as String,
                  online: json['online'] as bool,
                ),
              );
            case 'seats':
              _seats.add(
                (
                  roomId: json['roomId'] as String,
                  seats: [
                    for (final item in (json['seats'] as List<dynamic>)
                        .cast<Map<String, dynamic>>())
                      RemoteSeatState.fromJson(item),
                  ],
                ),
              );
            case 'gift':
              final from = json['from'] as Map<String, dynamic>;
              final gift = json['gift'] as Map<String, dynamic>;
              _gifts.add(
                (
                  roomId: json['roomId'] as String,
                  fromUserId: from['id'] as String,
                  fromName: from['name'] as String? ?? '',
                  toUserId: json['toUserId'] as String? ?? '',
                  giftId: gift['id'] as String,
                  giftName: gift['name'] as String? ?? '',
                  emoji: gift['emoji'] as String? ?? '🎁',
                  priceCoins: (gift['priceCoins'] as num?)?.toInt() ?? 0,
                  qty: (json['qty'] as num?)?.toInt() ?? 1,
                  comboCount:
                      (json['comboCount'] as num?)?.toInt() ?? 1,
                ),
              );
          }
        }
      } on Exception {
        // Réseau coupé / négociation refusée → on retentera.
      }
      if (_closed) return;
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }

  void _disconnect() {
    _closed = true;
    _connecting = false;
    unawaited(_channel?.sink.close());
    _channel = null;
  }
}
