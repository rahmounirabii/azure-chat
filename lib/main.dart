import 'package:azure_chat/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Point d'entrée de l'application Azure Chat.
///
/// Toute l'app vit sous un [ProviderScope] (Riverpod) : c'est lui qui permet
/// d'injecter les implémentations de repositories (mock en phase maquette,
/// réelles plus tard) sans toucher à l'UI.
void main() {
  runApp(const ProviderScope(child: AzureChatApp()));
}
