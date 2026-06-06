/// Injection de dépendances (providers Riverpod racine).
///
/// C'est ici — et uniquement ici — que l'on choisit quelle implémentation de
/// chaque repository est injectée dans l'UI :
///
/// - **Phase maquette (actuelle)** : `Mock*Repository` (données fictives).
/// - **Phases de câblage** : `Remote*Repository` (API/SDK), sans toucher à
///   l'UI ni au domaine.
library;

import 'package:azure_chat/core/config/app_config.dart';
import 'package:azure_chat/core/network/api_client.dart';
import 'package:azure_chat/features/auth/data/mock_auth_repository.dart';
import 'package:azure_chat/features/auth/data/remote_auth_repository.dart';
import 'package:azure_chat/features/auth/domain/auth_repository.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:azure_chat/features/gifts/data/mock_gift_repository.dart';
import 'package:azure_chat/features/gifts/data/remote_gift_repository.dart';
import 'package:azure_chat/features/gifts/domain/gift_repository.dart';
import 'package:azure_chat/features/home/data/mock_home_repository.dart';
import 'package:azure_chat/features/home/domain/home_repository.dart';
import 'package:azure_chat/features/messages/data/mock_chat_repository.dart';
import 'package:azure_chat/features/messages/data/remote_chat_repository.dart';
import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/moments/data/mock_moments_repository.dart';
import 'package:azure_chat/features/moments/data/remote_moments_repository.dart';
import 'package:azure_chat/features/moments/domain/moments_repository.dart';
import 'package:azure_chat/features/profile/data/mock_profile_repository.dart';
import 'package:azure_chat/features/profile/domain/profile_repository.dart';
import 'package:azure_chat/features/room/data/mock_room_repository.dart';
import 'package:azure_chat/features/room/data/zego_room_audio_service.dart';
import 'package:azure_chat/features/room/domain/room_audio_service.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:azure_chat/features/wallet/data/mock_shop_repository.dart';
import 'package:azure_chat/features/wallet/data/remote_shop_repository.dart';
import 'package:azure_chat/features/wallet/data/wallet_api.dart';
import 'package:azure_chat/features/wallet/domain/shop_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentification : **réelle (Entra External ID)** si l'environnement est
/// configuré (`--dart-define`, voir docs/AUTH_SETUP.md), sinon **mock**
/// (OTP de démo : 123456). L'UI ne voit jamais la différence.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AppConfig.entraConfigured
      ? RemoteAuthRepository()
      : const MockAuthRepository(),
);

/// Accès aux salons (mock en phase maquette).
final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => const MockRoomRepository(),
);

/// Audio temps réel des salons : **ZEGOCLOUD** si configuré
/// (`--dart-define=ZEGO_APP_ID/ZEGO_APP_SIGN`, voir docs/AUDIO_SETUP.md),
/// sinon service muet (la simulation reste seule).
final roomAudioServiceProvider = Provider<RoomAudioService>((ref) {
  if (AppConfig.zegoConfigured) {
    final service = ZegoRoomAudioService();
    ref.onDispose(service.dispose);
    return service;
  }
  return const MockRoomAudioService();
});

/// Accès au contenu de l'accueil (mock en phase maquette).
final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => const MockHomeRepository(),
);

/// Client HTTP de l'API backend (App Service Azure) — attache le jeton
/// Bearer de la session Entra quand elle existe (sinon requête anonyme,
/// acceptée par l'API uniquement en dev).
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    tokenProvider: () async {
      final session = await ref.read(authSessionProvider.future);
      final token = session?.idToken ?? '';
      return token.isEmpty ? null : token;
    },
  );
});

/// Grand livre serveur (`null` hors mode API → tout reste local/démo).
final walletApiProvider = Provider<WalletApi?>(
  (ref) => AppConfig.apiConfigured
      ? WalletApi(ref.watch(apiClientProvider))
      : null,
);

/// Catalogue de cadeaux : **API backend** si `API_BASE_URL` est fourni,
/// sinon mock (mode démo permanent — consigne client).
final giftRepositoryProvider = Provider<GiftRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteGiftRepository(ref.watch(apiClientProvider))
      : const MockGiftRepository(),
);

/// Boutique & packs : **API backend** si configurée, sinon mock (démo).
final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteShopRepository(ref.watch(apiClientProvider))
      : const MockShopRepository(),
);

/// Profils (mock en phase maquette).
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => const MockProfileRepository(),
);

/// Fil Moments : **API backend** (persisté Azure SQL) si configurée,
/// sinon mock (mode démo permanent).
final momentsRepositoryProvider = Provider<MomentsRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteMomentsRepository(ref.watch(apiClientProvider))
      : const MockMomentsRepository(),
);

/// Messagerie privée : **API backend + push Azure Web PubSub** si
/// configurée, sinon mock (mode démo permanent — la réponse simulée passe
/// par le même flux `incoming()` que le vrai temps réel).
final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteChatRepository(ref.watch(apiClientProvider))
      : MockChatRepository(),
);
