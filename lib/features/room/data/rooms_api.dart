import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/room/domain/seat.dart';

/// Sièges de salon **autoritaires** (Phase 5 backend) : l'app demande,
/// le serveur tranche (transaction), et l'état revient par le groupe
/// Web PubSub du salon — jamais de mutation locale de la vérité.
class RoomsApi {
  /// Crée l'accès.
  RoomsApi(this._client);

  final ApiClient _client;

  /// Rejoint le salon (abonnement au groupe) et renvoie le snapshot.
  Future<List<RemoteSeatState>> join(String roomId) async {
    final (status, json) = await _client.postJson(
      '/rooms/$roomId/join',
      const {},
    );
    if (status != 200 && status != 201) {
      throw StateError('rooms/join → HTTP $status');
    }
    return [
      for (final item
          in (json['seats'] as List<dynamic>).cast<Map<String, dynamic>>())
        RemoteSeatState.fromJson(item),
    ];
  }

  /// Quitte le salon (désabonnement + libération de mes sièges).
  Future<void> leave(String roomId) async {
    await _client.postJson('/rooms/$roomId/leave', const {});
  }

  /// Demande le siège [index]. `false` si le serveur refuse (occupé,
  /// verrouillé) — l'état affiché reste celui poussé par le serveur.
  Future<bool> takeSeat(String roomId, int index, String userName) async {
    final (status, _) = await _client.postJson(
      '/rooms/$roomId/seats/$index/take',
      {'userName': userName},
    );
    return status == 200 || status == 201;
  }

  /// Action d'hôte (mute/unmute/lock/unlock/kick) — refusée par le
  /// serveur si je n'occupe pas le siège 0.
  Future<bool> hostAction(String roomId, int index, String action) async {
    final (status, _) = await _client.postJson(
      '/rooms/$roomId/seats/$index/$action',
      const {},
    );
    return status == 200 || status == 201;
  }
}
