import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// اسم التطبيق
  ///
  /// In ar, this message translates to:
  /// **'أزور شات'**
  String get appTitle;

  /// عنوان صفحة كتالوج نظام التصميم (أداة تطوير)
  ///
  /// In ar, this message translates to:
  /// **'كتالوج التصميم'**
  String get catalogTitle;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navActivities.
  ///
  /// In ar, this message translates to:
  /// **'النشاطات'**
  String get navActivities;

  /// No description provided for @navRoom.
  ///
  /// In ar, this message translates to:
  /// **'غرفة'**
  String get navRoom;

  /// No description provided for @navMessages.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة'**
  String get navMessages;

  /// No description provided for @navMe.
  ///
  /// In ar, this message translates to:
  /// **'أنا'**
  String get navMe;

  /// No description provided for @tabPopular.
  ///
  /// In ar, this message translates to:
  /// **'الشائع'**
  String get tabPopular;

  /// No description provided for @tabExplore.
  ///
  /// In ar, this message translates to:
  /// **'استكشاف'**
  String get tabExplore;

  /// No description provided for @tabFollowing.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get tabFollowing;

  /// No description provided for @tabHashtag.
  ///
  /// In ar, this message translates to:
  /// **'هاشتاق'**
  String get tabHashtag;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filterRecommended.
  ///
  /// In ar, this message translates to:
  /// **'يوصى به'**
  String get filterRecommended;

  /// No description provided for @filterNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get filterNew;

  /// No description provided for @filterPopular.
  ///
  /// In ar, this message translates to:
  /// **'شعبي'**
  String get filterPopular;

  /// No description provided for @filterParty.
  ///
  /// In ar, this message translates to:
  /// **'حفلة'**
  String get filterParty;

  /// No description provided for @filterMusic.
  ///
  /// In ar, this message translates to:
  /// **'موسيقى'**
  String get filterMusic;

  /// No description provided for @filterGames.
  ///
  /// In ar, this message translates to:
  /// **'ألعاب'**
  String get filterGames;

  /// No description provided for @rankingCp.
  ///
  /// In ar, this message translates to:
  /// **'CP'**
  String get rankingCp;

  /// No description provided for @rankingClub.
  ///
  /// In ar, this message translates to:
  /// **'نادي'**
  String get rankingClub;

  /// No description provided for @rankingWealth.
  ///
  /// In ar, this message translates to:
  /// **'الثراء'**
  String get rankingWealth;

  /// عدد المتصلين في الغرفة
  ///
  /// In ar, this message translates to:
  /// **'{count} متصل'**
  String onlineCount(int count);

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما'**
  String get errorTitle;

  /// No description provided for @errorSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من اتصالك ثم حاول مجدداً'**
  String get errorSubtitle;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @emptyRoomsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد غرف هنا'**
  String get emptyRoomsTitle;

  /// No description provided for @emptyRoomsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'جرّب فلاتر أو دولة أخرى'**
  String get emptyRoomsSubtitle;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً…'**
  String get comingSoon;

  /// No description provided for @comingSoonSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة قيد البناء في المراحل القادمة'**
  String get comingSoonSubtitle;

  /// No description provided for @pipListening.
  ///
  /// In ar, this message translates to:
  /// **'تستمع الآن'**
  String get pipListening;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
