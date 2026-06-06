import 'dart:async';
import 'dart:convert';

import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/core/utils/relative_time.dart';
import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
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

  StreamController<ChatEvent>? _events;
  WebSocketChannel? _channel;
  var _closed = false;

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
      imageUrl: json['imageUrl'] as String?,
    );
  }

  @override
  Future<List<Conversation>> fetchConversations() async {
    final json = await _client.getList('/chat/conversations');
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
        await _client.postJson('/chat/$conversationId/messages', {
      'type': message.type.name,
      'text': message.text,
      if (message.giftEmoji != null) 'giftEmoji': message.giftEmoji,
      if (message.voiceSeconds != null)
        'voiceSeconds': message.voiceSeconds,
      if (message.imageUrl != null) 'imageUrl': message.imageUrl,
    });
    if (status != 200 && status != 201) {
      throw StateError('chat → HTTP $status : ${json['message']}');
    }
  }

  @override
  Stream<ChatEvent> incoming() {
    _events ??= StreamController<ChatEvent>.broadcast(
      onListen: () => unawaited(_connect()),
      onCancel: _disconnect,
    );
    return _events!.stream;
  }

  /// Négocie l'URL d'accès Web PubSub puis ouvre le WebSocket ; reconnexion
  /// automatique (3 s) tant que le flux a des auditeurs.
  Future<void> _connect() async {
    _closed = false;
    while (!_closed && (_events?.hasListener ?? false)) {
      try {
        final negotiation = await _client.getJson('/chat/negotiate');
        final channel = WebSocketChannel.connect(
          Uri.parse(negotiation['url'] as String),
        );
        _channel = channel;
        await for (final frame in channel.stream) {
          final json = jsonDecode(frame as String) as Map<String, dynamic>;
          _events?.add(
            (
              conversationId: json['peerId'] as String,
              message:
                  _message(json['message'] as Map<String, dynamic>),
            ),
          );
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
    unawaited(_channel?.sink.close());
    _channel = null;
  }
}
