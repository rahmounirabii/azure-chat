import 'package:azure_chat/app/shell/main_shell.dart';
import 'package:azure_chat/features/activities/presentation/screens/activities_screens.dart';
import 'package:azure_chat/features/activities/presentation/screens/wheel_screen.dart';
import 'package:azure_chat/features/agency/presentation/screens/agency_screens.dart';
import 'package:azure_chat/features/auth/presentation/screens/language_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/login_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/otp_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/permissions_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/phone_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:azure_chat/features/auth/presentation/screens/splash_screen.dart';
import 'package:azure_chat/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:azure_chat/features/home/presentation/screens/home_screen.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/messages/presentation/screens/dm_screen.dart';
import 'package:azure_chat/features/messages/presentation/screens/messages_screen.dart';
import 'package:azure_chat/features/moments/domain/moment.dart';
import 'package:azure_chat/features/moments/presentation/screens/moments_screens.dart';
import 'package:azure_chat/features/profile/presentation/screens/centers_screens.dart';
import 'package:azure_chat/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:azure_chat/features/profile/presentation/screens/my_profile_screen.dart';
import 'package:azure_chat/features/profile/presentation/screens/other_profile_screen.dart';
import 'package:azure_chat/features/profile/presentation/screens/relations_screen.dart';
import 'package:azure_chat/features/profile/presentation/screens/settings_screen.dart';
import 'package:azure_chat/features/rankings/presentation/screens/rankings_screen.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/features/room/presentation/screens/room_screen.dart';
import 'package:azure_chat/features/wallet/presentation/screens/bag_screen.dart';
import 'package:azure_chat/features/wallet/presentation/screens/recharge_screen.dart';
import 'package:azure_chat/features/wallet/presentation/screens/shop_screen.dart';
import 'package:azure_chat/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chemins nommés de l'application.
///
/// Les routes des features (auth, salon, profil, …) seront ajoutées au fur et
/// à mesure des phases ; chaque feature déclare ses écrans, le routeur les
/// assemble ici.
abstract final class AppRoutes {
  /// Splash (point d'entrée de l'app).
  static const String splash = '/splash';

  /// Choix de langue (premier lancement).
  static const String authLanguage = '/auth/language';

  /// Onboarding (3 slides).
  static const String authOnboarding = '/auth/onboarding';

  /// Connexion (téléphone / Google / Apple / invité).
  static const String authLogin = '/auth/login';

  /// Saisie du numéro de téléphone.
  static const String authPhone = '/auth/phone';

  /// Vérification OTP.
  static const String authOtp = '/auth/otp';

  /// Création de profil.
  static const String authProfile = '/auth/profile';

  /// Priming des permissions (micro, notifications).
  static const String authPermissions = '/auth/permissions';

  /// Accueil & découverte (onglet 1).
  static const String home = '/';

  /// Activités & événements (onglet 2).
  static const String activities = '/activities';

  /// Messages (onglet 3).
  static const String messages = '/messages';

  /// Mon profil (onglet 4).
  static const String me = '/me';

  /// Salon audio en cours (plein écran, au-dessus de la coquille).
  static const String room = '/room';

  /// Portefeuille (Coins/Diamants + historique).
  static const String wallet = '/wallet';

  /// Recharge de coins (packs).
  static const String recharge = '/wallet/recharge';

  /// Boutique de cosmétiques.
  static const String shop = '/shop';

  /// Mon sac (cosmétiques possédés).
  static const String bag = '/bag';

  /// Édition de mon profil.
  static const String editProfile = '/me/edit';

  /// Profil d'un autre utilisateur (extra : MiniUser).
  static const String userProfile = '/user';

  /// Centre des niveaux (richesse/charme).
  static const String levels = '/me/levels';

  /// Centre VIP.
  static const String vip = '/me/vip';

  /// Centre CP / relation.
  static const String cp = '/me/cp';

  /// Listes sociales (fans/suivis/amis/visiteurs).
  static const String relations = '/me/relations';

  /// Médailles / succès.
  static const String medals = '/me/medals';

  /// Détail d'un moment (extra : Moment).
  static const String momentDetail = '/moment';

  /// Conversation privée (extra : Conversation).
  static const String dm = '/dm';

  /// Check-in quotidien.
  static const String checkIn = '/activities/check-in';

  /// Quêtes.
  static const String quests = '/activities/quests';

  /// Roue de la chance.
  static const String wheel = '/activities/wheel';

  /// Détail d'un événement (extra : ActivityEvent).
  static const String eventDetail = '/activities/event';

  /// Classements complets (extra : int onglet initial).
  static const String rankings = '/rankings';

  /// Page d'agence (وكالة).
  static const String agency = '/agency';

  /// Gestion des hôtes (propriétaire d'agence).
  static const String hostsManagement = '/agency/hosts';

  /// Page de club (نادي).
  static const String club = '/club';

  /// Paramètres.
  static const String settings = '/settings';

  /// Liste de blocage.
  static const String blockList = '/settings/block-list';

  /// Catalogue interne du design system (storybook de dev).
  static const String catalog = '/dev/catalog';
}

/// Fournit le routeur global (go_router) de l'application.
///
/// La coquille [MainShell] (OrnateBottomNav + PiP) enveloppe 4 branches à
/// pile indépendante ; le catalogue reste accessible hors coquille.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // La maquette rejoue le flux d'auth à chaque lancement (pas de
    // persistance en phase maquette) ; « الدخول كزائر » court-circuite.
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.authLanguage,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.authOnboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.authLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.authPhone,
        builder: (context, state) => const PhoneScreen(),
      ),
      GoRoute(
        path: AppRoutes.authOtp,
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: AppRoutes.authProfile,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.authPermissions,
        builder: (context, state) => const PermissionsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.activities,
                builder: (context, state) => const MomentsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (context, state) => const MessagesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.me,
                builder: (context, state) => const MyProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.room,
        builder: (context, state) => const RoomScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.recharge,
        builder: (context, state) => const RechargeScreen(),
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (context, state) => const ShopScreen(),
      ),
      GoRoute(
        path: AppRoutes.bag,
        builder: (context, state) => const BagScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.userProfile,
        builder: (context, state) =>
            OtherProfileScreen(user: state.extra! as MiniUser),
      ),
      GoRoute(
        path: AppRoutes.levels,
        builder: (context, state) => const LevelsScreen(),
      ),
      GoRoute(
        path: AppRoutes.vip,
        builder: (context, state) => const VipCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.cp,
        builder: (context, state) => const CpCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.relations,
        builder: (context, state) => const RelationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.medals,
        builder: (context, state) => const MedalsScreen(),
      ),
      GoRoute(
        path: AppRoutes.momentDetail,
        builder: (context, state) =>
            MomentDetailScreen(moment: state.extra! as Moment),
      ),
      GoRoute(
        path: AppRoutes.dm,
        builder: (context, state) =>
            DmScreen(conversation: state.extra! as Conversation),
      ),
      GoRoute(
        path: AppRoutes.checkIn,
        builder: (context, state) => const CheckInScreen(),
      ),
      GoRoute(
        path: AppRoutes.quests,
        builder: (context, state) => const QuestsScreen(),
      ),
      GoRoute(
        path: AppRoutes.wheel,
        builder: (context, state) => const WheelScreen(),
      ),
      GoRoute(
        path: AppRoutes.eventDetail,
        builder: (context, state) =>
            EventDetailScreen(event: state.extra! as ActivityEvent),
      ),
      GoRoute(
        path: AppRoutes.rankings,
        builder: (context, state) =>
            RankingsScreen(initialTab: (state.extra as int?) ?? 0),
      ),
      GoRoute(
        path: AppRoutes.agency,
        builder: (context, state) => const AgencyScreen(),
      ),
      GoRoute(
        path: AppRoutes.hostsManagement,
        builder: (context, state) => const HostsManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.club,
        builder: (context, state) => const ClubScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.blockList,
        builder: (context, state) => const BlockListScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        builder: (context, state) => const CatalogScreen(),
      ),
    ],
  );
});
