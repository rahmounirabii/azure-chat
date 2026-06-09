import 'dart:convert';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:http/http.dart' as http;

/// Client HTTP minimal des `Remote*Repository` (API backend Azure).
///
/// Volontairement simple en 6.1 (GET JSON + timeout) ; l'authentification
/// Bearer (jeton Entra) et le retry arriveront avec les endpoints protégés.
class ApiClient {
  /// Crée le client (la base vient de [AppConfig.apiBaseUrl]).
  ///
  /// [tokenProvider] fournit le jeton Bearer de la session courante
  /// (`null` = requête anonyme — acceptée par l'API seulement en dev).
  ApiClient({
    Future<String?> Function()? tokenProvider,
    http.Client? inner,
  })  :
        // ignore: prefer_initializing_formals — champ privé ≠ nom du param.
        _tokenProvider = tokenProvider,
        _inner = inner ?? http.Client();

  final http.Client _inner;
  final Future<String?> Function()? _tokenProvider;
  static const _timeout = Duration(seconds: 12);

  /// En-têtes d'authentification (Bearer ou identité de dev) — exposés
  /// pour les requêtes multipart (upload média) qui n'utilisent pas les
  /// helpers JSON.
  Future<Map<String, String>> authHeaders() => _headers();

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await _tokenProvider?.call();
    return {
      if (json) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
      // Identité de dev multi-appareils (ignorée en production).
      if ((token == null || token.isEmpty) && AppConfig.devUserId != 'me')
        'x-dev-user': AppConfig.devUserId,
    };
  }

  /// GET [path] (ex. `/catalog/gifts`) et décode la liste JSON.
  Future<List<dynamic>> getList(String path) async {
    final response = await _inner
        .get(
          Uri.parse('${AppConfig.apiBaseUrl}$path'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'GET $path → HTTP ${response.statusCode}',
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }

  /// GET [path] et décode l'objet JSON.
  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _inner
        .get(
          Uri.parse('${AppConfig.apiBaseUrl}$path'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'GET $path → HTTP ${response.statusCode}',
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;
  }

  /// POST JSON sur [path] ; renvoie (statusCode, corps décodé).
  Future<(int, Map<String, dynamic>)> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _inner
        .post(
          Uri.parse('${AppConfig.apiBaseUrl}$path'),
          headers: await _headers(json: true),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return (
      response.statusCode,
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  /// DELETE [path] ; renvoie (statusCode, corps décodé — `{}` si vide).
  Future<(int, Map<String, dynamic>)> deleteJson(String path) async {
    final response = await _inner
        .delete(
          Uri.parse('${AppConfig.apiBaseUrl}$path'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    final body = response.bodyBytes.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
    return (response.statusCode, body);
  }
}
