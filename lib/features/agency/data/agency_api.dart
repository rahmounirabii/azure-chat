import 'package:azure_chat/core/network/api_client.dart';

/// Mon statut d'hôte (agence, KYC, solde, barème).
typedef HostStatus = ({
  bool isHost,
  String? agencyName,
  String? agencyBadge,
  bool kycVerified,
  int diamonds,
  int usdCentsPer1000,
  int minDiamonds,
});

/// Demande de retrait.
typedef Withdrawal = ({
  int id,
  int diamonds,
  int amountUsdCents,
  String status,
  String? note,
});

/// Agences & retraits (Phase 10 — docs/PAYOUTS_AGENCIES.md) : le chemin
/// diamants → argent réel. Tous les montants sont **figés serveur**.
class AgencyApi {
  /// Crée l'accès.
  AgencyApi(this._client);

  final ApiClient _client;

  /// Mon statut hôte.
  Future<HostStatus> me() async {
    final json = await _client.getJson('/agency/me');
    return (
      isHost: json['isHost'] as bool? ?? false,
      agencyName: json['agencyName'] as String?,
      agencyBadge: json['agencyBadge'] as String?,
      kycVerified: json['kycVerified'] as bool? ?? false,
      diamonds: (json['diamonds'] as num?)?.toInt() ?? 0,
      usdCentsPer1000: (json['usdCentsPer1000'] as num?)?.toInt() ?? 500,
      minDiamonds: (json['minDiamonds'] as num?)?.toInt() ?? 10000,
    );
  }

  /// Demande un retrait de [diamonds] ; renvoie le code d'erreur métier
  /// (`not_host`/`kyc`/`min`/`balance`) ou `null` si accepté.
  Future<String?> requestWithdrawal(int diamonds) async {
    final (status, json) = await _client.postJson('/agency/withdrawals', {
      'diamonds': diamonds,
    });
    if (status == 200 || status == 201) return null;
    final message = '${json['message']}';
    const codes = ['not_host', 'kyc', 'min', 'balance'];
    return codes.firstWhere(message.contains, orElse: () => 'error');
  }

  /// Mes demandes (récentes d'abord).
  Future<List<Withdrawal>> myWithdrawals() async {
    final json = await _client.getJson('/agency/withdrawals');
    return [
      for (final item
          in (json['withdrawals'] as List<dynamic>)
              .cast<Map<String, dynamic>>())
        (
          id: (item['id'] as num).toInt(),
          diamonds: (item['diamonds'] as num).toInt(),
          amountUsdCents: (item['amountUsdCents'] as num).toInt(),
          status: item['status'] as String,
          note: item['note'] as String?,
        ),
    ];
  }
}
