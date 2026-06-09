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
import 'package:azure_chat/features/agency/data/agency_api.dart';
import 'package:azure_chat/features/auth/data/mock_auth_repository.dart';
import 'package:azure_chat/features/auth/data/remote_auth_repository.dart';
import 'package:azure_chat/features/auth/domain/auth_repository.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:azure_chat/features/games/data/mock_mini_game_service.dart';
import 'package:azure_chat/features/games/data/sud_mini_game_service.dart';
import 'package:azure_chat/features/games/domain/mini_game_service.dart';
import 'package:azure_chat/features/gifts/data/mock_gift_repository.dart';
import 'package:azure_chat/features/gifts/data/remote_gift_repository.dart';
import 'package:azure_chat/features/gifts/domain/gift_repository.dart';
import 'package:azure_chat/features/home/data/mock_home_repository.dart';
import 'package:azure_chat/features/home/domain/home_repository.dart';
import 'package:azure_chat/features/messages/data/media_api.dart';
import 'package:azure_chat/features/messages/data/mock_chat_repository.dart';
import 'package:azure_chat/features/messages/data/remote_chat_repository.dart';
import 'package:azure_chat/features/messages/domain/chat_repository.dart';
import 'package:azure_chat/features/moments/data/mock_moments_repository.dart';
import 'package:azure_chat/features/moments/data/remote_moments_repository.dart';
import 'package:azure_chat/features/moments/domain/moments_repository.dart';
import 'package:azure_chat/features/profile/data/mock_profile_repository.dart';
import 'package:azure_chat/features/profile/data/remote_profile_repository.dart';
import 'package:azure_chat/features/profile/domain/profile_repository.dart';
import 'package:azure_chat/features/rankings/data/mock_rankings_repository.dart';
import 'package:azure_chat/features/rankings/data/remote_rankings_repository.dart';
import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:azure_chat/features/room/data/mock_room_repository.dart';
import 'package:azure_chat/features/room/data/rooms_api.dart';
import 'package:azure_chat/features/room/data/zego_room_audio_service.dart';
import 'package:azure_chat/features/room/domain/room_audio_service.dart';
import 'package:azure_chat/features/room/domain/room_repository.dart';
import 'package:azure_chat/features/safety/data/safety_api.dart';
import 'package:azure_chat/features/wallet/data/iap_purchase_service.dart';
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
/// (`--dart-define=ZEGO_APP_ID` + API → **jeton serveur** `/rtc/token` ;
/// ou `ZEGO_APP_SIGN` en dev sans backend — docs/AUDIO_SETUP.md), sinon
/// service muet (la simulation reste seule).
final roomAudioServiceProvider = Provider<RoomAudioService>((ref) {
  if (AppConfig.zegoConfigured) {
    final service = ZegoRoomAudioService(
      tokenProvider: AppConfig.apiConfigured
          ? () async {
              final (status, json) = await ref
                  .read(apiClientProvider)
                  .postJson('/rtc/token', const {});
              if (status != 200 && status != 201) {
                throw StateError('rtc/token → HTTP $status');
              }
              return (
                token: json['token'] as String,
                uid: json['uid'] as String? ?? 'me',
              );
            }
          : null,
    );
    ref.onDispose(service.dispose);
    return service;
  }
  return const MockRoomAudioService();
});

/// Sièges de salon autoritaires (`null` hors mode API → simulation locale
/// seule) : la liste des salons reste maquette (vitrine), mais l'état des
/// sièges d'une session vient du serveur (Web PubSub).
final roomsApiProvider = Provider<RoomsApi?>(
  (ref) => AppConfig.apiConfigured
      ? RoomsApi(ref.watch(apiClientProvider))
      : null,
);

/// Mini-jeux : **SDK SUD GIP réel** si configuré
/// (`--dart-define=GAME_APP_ID/GAME_APP_KEY` + API pour `/games/code`,
/// voir docs/GAMES_SETUP.md) ; sinon session simulée (mode démo).
final miniGameServiceProvider = Provider<MiniGameService>(
  (ref) => AppConfig.gamesConfigured
      ? SudMiniGameService(ref.watch(apiClientProvider))
      : MockMiniGameService(),
);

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

/// Agences & retraits (`null` hors mode API → note de démo) : statut
/// hôte, barème et demandes viennent du serveur (Phase 10).
final agencyApiProvider = Provider<AgencyApi?>(
  (ref) => AppConfig.apiConfigured
      ? AgencyApi(ref.watch(apiClientProvider))
      : null,
);

/// Upload de médias de chat (images, vocaux) — `null` hors mode API
/// (en démo, les pièces jointes restent des placeholders).
final mediaApiProvider = Provider<MediaApi?>(
  (ref) => AppConfig.apiConfigured
      ? MediaApi(ref.watch(apiClientProvider))
      : null,
);

/// Trust & Safety serveur (`null` hors mode API → comportement local
/// de la maquette) : signalements journalisés + blocages appliqués par
/// la messagerie.
final safetyApiProvider = Provider<SafetyApi?>(
  (ref) => AppConfig.apiConfigured
      ? SafetyApi(ref.watch(apiClientProvider))
      : null,
);

/// Grand livre serveur (`null` hors mode API → tout reste local/démo).
final walletApiProvider = Provider<WalletApi?>(
  (ref) => AppConfig.apiConfigured
      ? WalletApi(ref.watch(apiClientProvider))
      : null,
);

/// Achats intégrés (`null` hors mode API → recharge locale de démo) :
/// store réel si disponible, sinon bac à sable dev — dans les deux cas le
/// crédit n'existe que validé par le serveur (reçu + anti-rejeu + ledger).
final iapServiceProvider = Provider<IapPurchaseService?>((ref) {
  final api = ref.watch(walletApiProvider);
  return api == null ? null : IapPurchaseService(api);
});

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

/// Profils : en mode API, richesse/charme/mur de cadeaux viennent des
/// **agrégats du grand livre** (le cosmétique reste maquette tant que ses
/// systèmes ne sont pas câblés) ; sinon mock (mode démo permanent).
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteProfileRepository(ref.watch(apiClientProvider))
      : const MockProfileRepository(),
);

/// Classements : **agrégats du grand livre via l'API** (richesse, charme,
/// donateurs, receveurs) si configurée ; les autres tableaux et le mode
/// démo restent maquette.
final rankingsRepositoryProvider = Provider<RankingsRepository>(
  (ref) => AppConfig.apiConfigured
      ? RemoteRankingsRepository(ref.watch(apiClientProvider))
      : const MockRankingsRepository(),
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
