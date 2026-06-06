import 'dart:convert';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:http/http.dart' as http;

/// Client HTTP minimal des `Remote*Repository` (API backend Azure).
///
/// Volontairement simple en 6.1 (GET JSON + timeout) ; l'authentification
/// Bearer (jeton Entra) et le retry arriveront avec les endpoints protégés.
class ApiClient {
  /// Crée le client (la base vient de [AppConfig.apiBaseUrl]).
  ApiClient({http.Client? inner}) : _inner = inner ?? http.Client();

  final http.Client _inner;
  static const _timeout = Duration(seconds: 12);

  /// GET [path] (ex. `/catalog/gifts`) et décode la liste JSON.
  Future<List<dynamic>> getList(String path) async {
    final response = await _inner
        .get(Uri.parse('${AppConfig.apiBaseUrl}$path'))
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
        .get(Uri.parse('${AppConfig.apiBaseUrl}$path'))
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
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return (
      response.statusCode,
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }
}
