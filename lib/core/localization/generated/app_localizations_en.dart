// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Azure Chat';

  @override
  String get catalogTitle => 'Design Catalog';

  @override
  String get navHome => 'Home';

  @override
  String get navActivities => 'Activities';

  @override
  String get navRoom => 'Room';

  @override
  String get navMessages => 'Messages';

  @override
  String get navMe => 'Me';

  @override
  String get tabPopular => 'Popular';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabFollowing => 'Following';

  @override
  String get tabHashtag => 'Hashtag';

  @override
  String get filterAll => 'All';

  @override
  String get filterRecommended => 'For you';

  @override
  String get filterNew => 'New';

  @override
  String get filterPopular => 'Popular';

  @override
  String get filterParty => 'Party';

  @override
  String get filterMusic => 'Music';

  @override
  String get filterGames => 'Games';

  @override
  String get rankingCp => 'CP';

  @override
  String get rankingClub => 'Club';

  @override
  String get rankingWealth => 'Wealth';

  @override
  String onlineCount(int count) {
    return '$count online';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorSubtitle => 'Check your connection and try again';

  @override
  String get retry => 'Retry';

  @override
  String get emptyRoomsTitle => 'No rooms here';

  @override
  String get emptyRoomsSubtitle => 'Try other filters or another country';

  @override
  String get comingSoon => 'Coming soon…';

  @override
  String get comingSoonSubtitle =>
      'This screen is being built in upcoming phases';

  @override
  String get pipListening => 'Now listening';
}
