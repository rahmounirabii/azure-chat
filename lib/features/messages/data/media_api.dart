import 'dart:convert';

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/core/network/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Upload de médias de chat (images, vocaux) vers le backend, qui les
/// range sur Azure Blob et renvoie une **URL publique** (Phase chat
/// complète). La clé du stockage reste serveur — l'app n'upload qu'un
/// multipart authentifié.
class MediaApi {
  /// Crée l'accès (réutilise le `tokenProvider` du client API pour le
  /// Bearer / l'identité de dev).
  MediaApi(this._client);

  final ApiClient _client;

  /// Téléverse [bytes] (type [contentType], nom [filename]) et renvoie
  /// l'URL publique du blob.
  Future<String> upload(
    List<int> bytes,
    String contentType,
    String filename,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.apiBaseUrl}/media'),
    )
      ..headers.addAll(await _client.authHeaders())
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
          contentType: MediaType.parse(contentType),
        ),
      );
    final response = await http.Response.fromStream(
      await request.send().timeout(const Duration(seconds: 30)),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw StateError('media → HTTP ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['url'] as String;
  }
}
