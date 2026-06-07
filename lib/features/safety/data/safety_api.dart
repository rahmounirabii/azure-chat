import 'package:azure_chat/core/network/api_client.dart';

/// Trust & Safety (Phase 9.1) : signalements et blocages **serveur**.
///
/// L'auteur est toujours l'identité du Bearer côté serveur ; le blocage
/// est appliqué par la messagerie (un bloqué n'atteint plus sa cible).
/// En mode démo (sans API), l'UI garde son comportement local.
class SafetyApi {
  /// Crée l'accès.
  SafetyApi(this._client);

  final ApiClient _client;

  /// Signale [targetId] (type : user|room|message|moment).
  Future<void> report({
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
    String? roomId,
  }) async {
    final (status, json) = await _client.postJson('/safety/report', {
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
      'details': ?details,
      'roomId': ?roomId,
    });
    if (status != 200 && status != 201) {
      throw StateError('safety/report → HTTP $status : ${json['message']}');
    }
  }

  /// Bloque [userId].
  Future<void> block(String userId) async {
    final (status, _) =
        await _client.postJson('/safety/block/$userId', const {});
    if (status != 200 && status != 201) {
      throw StateError('safety/block → HTTP $status');
    }
  }

  /// Débloque [userId].
  Future<void> unblock(String userId) async {
    final (status, _) = await _client.deleteJson('/safety/block/$userId');
    if (status != 200) throw StateError('safety/unblock → HTTP $status');
  }

  /// Identifiants bloqués par moi.
  Future<List<String>> blocks() async {
    final json = await _client.getJson('/safety/blocks');
    return [
      for (final id in json['blockedIds'] as List<dynamic>) id as String,
    ];
  }
}
