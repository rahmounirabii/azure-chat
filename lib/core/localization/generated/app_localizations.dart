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

  /// No description provided for @rankingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات لهذا التصنيف بعد'**
  String get rankingEmpty;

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

  /// No description provided for @languageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر لغتك'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغييرها لاحقاً من الإعدادات'**
  String get languageSubtitle;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueLabel;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @onboarding1Tag.
  ///
  /// In ar, this message translates to:
  /// **'صوت مباشر'**
  String get onboarding1Tag;

  /// No description provided for @onboarding1Title.
  ///
  /// In ar, this message translates to:
  /// **'عِش أجواء الصالونات الصوتية'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'غرف نابضة بالحياة، أصدقاء جدد، ومقعد على المسرح بانتظارك'**
  String get onboarding1Subtitle;

  /// No description provided for @onboarding2Tag.
  ///
  /// In ar, this message translates to:
  /// **'هدايا أسطورية'**
  String get onboarding2Tag;

  /// No description provided for @onboarding2Title.
  ///
  /// In ar, this message translates to:
  /// **'أرسل هدايا تُضيء الشاشة'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'تأثيرات مبهرة، كومبو ×٩٩، وتألّق في صدارة الترتيب'**
  String get onboarding2Subtitle;

  /// No description provided for @onboarding3Tag.
  ///
  /// In ar, this message translates to:
  /// **'تحدَّ أصدقاءك'**
  String get onboarding3Tag;

  /// No description provided for @onboarding3Title.
  ///
  /// In ar, this message translates to:
  /// **'ألعاب جماعية داخل الغرفة'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'لودو، أونو والمزيد — العب وأنت تدردش بصوتك'**
  String get onboarding3Subtitle;

  /// No description provided for @startNow.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get startNow;

  /// No description provided for @loginWelcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في أزور شات'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول للمتابعة'**
  String get loginSubtitle;

  /// No description provided for @loginWithPhone.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة برقم الهاتف'**
  String get loginWithPhone;

  /// No description provided for @loginWithGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة عبر Google'**
  String get loginWithGoogle;

  /// No description provided for @loginWithApple.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة عبر Apple'**
  String get loginWithApple;

  /// No description provided for @loginWithFacebook.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة عبر Facebook'**
  String get loginWithFacebook;

  /// No description provided for @loginAsGuest.
  ///
  /// In ar, this message translates to:
  /// **'الدخول كزائر'**
  String get loginAsGuest;

  /// No description provided for @orContinueWith.
  ///
  /// In ar, this message translates to:
  /// **'أو المتابعة عبر'**
  String get orContinueWith;

  /// No description provided for @loginTerms.
  ///
  /// In ar, this message translates to:
  /// **'بمتابعتك فأنت توافق على شروط الاستخدام وسياسة الخصوصية'**
  String get loginTerms;

  /// No description provided for @phoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتفك'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل لك رمز تحقق لتأكيد رقمك'**
  String get phoneSubtitle;

  /// No description provided for @phoneHint.
  ///
  /// In ar, this message translates to:
  /// **'5X XXX XXXX'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صحيح'**
  String get phoneInvalid;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرمز'**
  String get sendCode;

  /// No description provided for @otpTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المُرسل إلى {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @otpHintMock.
  ///
  /// In ar, this message translates to:
  /// **'للمعاينة: الرمز هو 123456'**
  String get otpHintMock;

  /// No description provided for @otpWrong.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح، حاول مجدداً'**
  String get otpWrong;

  /// No description provided for @otpResend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get otpResend;

  /// No description provided for @otpResendIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال خلال {seconds} ث'**
  String otpResendIn(int seconds);

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get verify;

  /// No description provided for @profileSetupTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ ملفك الشخصي'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'عرّف عن نفسك للآخرين'**
  String get profileSetupSubtitle;

  /// No description provided for @nicknameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المستعار'**
  String get nicknameLabel;

  /// No description provided for @nicknameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: نور'**
  String get nicknameHint;

  /// No description provided for @nicknameRequired.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المستعار مطلوب'**
  String get nicknameRequired;

  /// No description provided for @genderLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get genderFemale;

  /// No description provided for @birthDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthDateLabel;

  /// No description provided for @birthDatePick.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ ميلادك'**
  String get birthDatePick;

  /// No description provided for @countryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get countryLabel;

  /// No description provided for @adultOnlyNote.
  ///
  /// In ar, this message translates to:
  /// **'أزور شات متاح لمن هم بعمر 18 عاماً فما فوق'**
  String get adultOnlyNote;

  /// No description provided for @teenModeBlocked.
  ///
  /// In ar, this message translates to:
  /// **'وضع المراهقين مفعّل — ميزات الشراء والهدايا معطلة 🛡️'**
  String get teenModeBlocked;

  /// No description provided for @permissionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'قبل أن نبدأ'**
  String get permissionsTitle;

  /// No description provided for @permissionsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج بعض الأذونات لتجربة كاملة'**
  String get permissionsSubtitle;

  /// No description provided for @permissionMicTitle.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون'**
  String get permissionMicTitle;

  /// No description provided for @permissionMicSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'للتحدث في الغرف الصوتية مع أصدقائك'**
  String get permissionMicSubtitle;

  /// No description provided for @permissionNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get permissionNotifTitle;

  /// No description provided for @permissionNotifSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لتصلك دعوات الغرف ورسائل أصدقائك'**
  String get permissionNotifSubtitle;

  /// No description provided for @allowAndContinue.
  ///
  /// In ar, this message translates to:
  /// **'السماح والمتابعة'**
  String get allowAndContinue;

  /// No description provided for @later.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get later;

  /// No description provided for @roomIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'ID: {id}'**
  String roomIdLabel(String id);

  /// No description provided for @follow.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In ar, this message translates to:
  /// **'أتابعه'**
  String get following;

  /// No description provided for @chatHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة…'**
  String get chatHint;

  /// No description provided for @giftDrawerTitle.
  ///
  /// In ar, this message translates to:
  /// **'الهدايا'**
  String get giftDrawerTitle;

  /// No description provided for @giftTabNormal.
  ///
  /// In ar, this message translates to:
  /// **'عادية'**
  String get giftTabNormal;

  /// No description provided for @giftTabLuxury.
  ///
  /// In ar, this message translates to:
  /// **'فاخرة'**
  String get giftTabLuxury;

  /// No description provided for @giftTabCp.
  ///
  /// In ar, this message translates to:
  /// **'CP'**
  String get giftTabCp;

  /// No description provided for @giftTabLucky.
  ///
  /// In ar, this message translates to:
  /// **'الحظ'**
  String get giftTabLucky;

  /// No description provided for @giftTabBag.
  ///
  /// In ar, this message translates to:
  /// **'حقيبتي'**
  String get giftTabBag;

  /// No description provided for @bagEmpty.
  ///
  /// In ar, this message translates to:
  /// **'حقيبتك فارغة'**
  String get bagEmpty;

  /// No description provided for @recipientLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get recipientLabel;

  /// No description provided for @recipientHost.
  ///
  /// In ar, this message translates to:
  /// **'المضيف'**
  String get recipientHost;

  /// No description provided for @recipientAll.
  ///
  /// In ar, this message translates to:
  /// **'الجميع'**
  String get recipientAll;

  /// No description provided for @sendGift.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get sendGift;

  /// No description provided for @recharge.
  ///
  /// In ar, this message translates to:
  /// **'شحن'**
  String get recharge;

  /// No description provided for @insufficientCoins.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك لا يكفي — اشحن الآن 🪙'**
  String get insufficientCoins;

  /// No description provided for @luckyOddsLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسب الحظ: {odds}'**
  String luckyOddsLabel(String odds);

  /// No description provided for @miniGift.
  ///
  /// In ar, this message translates to:
  /// **'هدية'**
  String get miniGift;

  /// No description provided for @miniMention.
  ///
  /// In ar, this message translates to:
  /// **'منشن'**
  String get miniMention;

  /// No description provided for @miniProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف'**
  String get miniProfile;

  /// No description provided for @hostMute.
  ///
  /// In ar, this message translates to:
  /// **'كتم'**
  String get hostMute;

  /// No description provided for @hostUnmute.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الكتم'**
  String get hostUnmute;

  /// No description provided for @hostKick.
  ///
  /// In ar, this message translates to:
  /// **'طرد'**
  String get hostKick;

  /// No description provided for @hostLock.
  ///
  /// In ar, this message translates to:
  /// **'قفل المقعد'**
  String get hostLock;

  /// No description provided for @hostUnlock.
  ///
  /// In ar, this message translates to:
  /// **'فتح المقعد'**
  String get hostUnlock;

  /// No description provided for @report.
  ///
  /// In ar, this message translates to:
  /// **'تبليغ'**
  String get report;

  /// No description provided for @vipEntry.
  ///
  /// In ar, this message translates to:
  /// **'{name} · VIP{level} دخل الغرفة بأبهة'**
  String vipEntry(String name, int level);

  /// No description provided for @hostBadge.
  ///
  /// In ar, this message translates to:
  /// **'مضيف'**
  String get hostBadge;

  /// No description provided for @hostPanelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الغرفة'**
  String get hostPanelTitle;

  /// No description provided for @roomSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الغرفة'**
  String get roomSettings;

  /// No description provided for @announcement.
  ///
  /// In ar, this message translates to:
  /// **'الإعلان'**
  String get announcement;

  /// No description provided for @music.
  ///
  /// In ar, this message translates to:
  /// **'الموسيقى'**
  String get music;

  /// No description provided for @luckyBag.
  ///
  /// In ar, this message translates to:
  /// **'حقيبة الحظ'**
  String get luckyBag;

  /// No description provided for @muteAll.
  ///
  /// In ar, this message translates to:
  /// **'كتم الجميع'**
  String get muteAll;

  /// No description provided for @micModeFree.
  ///
  /// In ar, this message translates to:
  /// **'مايك حر'**
  String get micModeFree;

  /// No description provided for @micModeInvite.
  ///
  /// In ar, this message translates to:
  /// **'مايك بدعوة'**
  String get micModeInvite;

  /// No description provided for @pkStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء PK'**
  String get pkStart;

  /// No description provided for @pkStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف PK'**
  String get pkStop;

  /// No description provided for @roomNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الغرفة'**
  String get roomNameLabel;

  /// No description provided for @roomNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اسم الغرفة مطلوب'**
  String get roomNameRequired;

  /// No description provided for @welcomeMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'رسالة الترحيب'**
  String get welcomeMessageLabel;

  /// No description provided for @announcementLabel.
  ///
  /// In ar, this message translates to:
  /// **'نص الإعلان'**
  String get announcementLabel;

  /// No description provided for @lockRoomLabel.
  ///
  /// In ar, this message translates to:
  /// **'غرفة مقفلة'**
  String get lockRoomLabel;

  /// No description provided for @tagsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم'**
  String get tagsLabel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @stopMusic.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الموسيقى'**
  String get stopMusic;

  /// No description provided for @nowPlaying.
  ///
  /// In ar, this message translates to:
  /// **'يُشغَّل الآن'**
  String get nowPlaying;

  /// No description provided for @luckyBagAmount.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الحقيبة'**
  String get luckyBagAmount;

  /// No description provided for @luckyBagClaims.
  ///
  /// In ar, this message translates to:
  /// **'عدد الحصص'**
  String get luckyBagClaims;

  /// No description provided for @dropBag.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الحقيبة'**
  String get dropBag;

  /// No description provided for @claimBag.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتحصل على نصيبك!'**
  String get claimBag;

  /// No description provided for @pkOurRoom.
  ///
  /// In ar, this message translates to:
  /// **'غرفتنا'**
  String get pkOurRoom;

  /// No description provided for @pkRivalRoom.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get pkRivalRoom;

  /// No description provided for @gamesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الألعاب'**
  String get gamesTitle;

  /// No description provided for @gameLudo.
  ///
  /// In ar, this message translates to:
  /// **'لودو'**
  String get gameLudo;

  /// No description provided for @gameUno.
  ///
  /// In ar, this message translates to:
  /// **'أونو'**
  String get gameUno;

  /// No description provided for @gameSdkNote.
  ///
  /// In ar, this message translates to:
  /// **'تكامل عبر SDK — هذه معاينة الواجهة فقط'**
  String get gameSdkNote;

  /// No description provided for @gameLaunch.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ اللعبة'**
  String get gameLaunch;

  /// No description provided for @gameAddAi.
  ///
  /// In ar, this message translates to:
  /// **'العب ضد الروبوتات 🤖'**
  String get gameAddAi;

  /// No description provided for @gameQuit.
  ///
  /// In ar, this message translates to:
  /// **'خروج من اللعبة'**
  String get gameQuit;

  /// No description provided for @gameWinnerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفائز'**
  String get gameWinnerLabel;

  /// No description provided for @gameTableWaiting.
  ///
  /// In ar, this message translates to:
  /// **'اللاعبون ينضمون إلى الطاولة…'**
  String get gameTableWaiting;

  /// No description provided for @createRoomTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ غرفتك'**
  String get createRoomTitle;

  /// No description provided for @createRoomSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كن مضيفاً وادعُ أصدقاءك'**
  String get createRoomSubtitle;

  /// No description provided for @createRoom.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الغرفة'**
  String get createRoom;

  /// No description provided for @categoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get categoryLabel;

  /// No description provided for @categoryFriends.
  ///
  /// In ar, this message translates to:
  /// **'أصدقاء'**
  String get categoryFriends;

  /// No description provided for @categoryParty.
  ///
  /// In ar, this message translates to:
  /// **'حفلة'**
  String get categoryParty;

  /// No description provided for @categoryMusic.
  ///
  /// In ar, this message translates to:
  /// **'موسيقى'**
  String get categoryMusic;

  /// No description provided for @categoryGames.
  ///
  /// In ar, this message translates to:
  /// **'ألعاب'**
  String get categoryGames;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @walletTitle.
  ///
  /// In ar, this message translates to:
  /// **'محفظتي'**
  String get walletTitle;

  /// No description provided for @coinsLabel.
  ///
  /// In ar, this message translates to:
  /// **'العملات الذهبية'**
  String get coinsLabel;

  /// No description provided for @diamondsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الماس'**
  String get diamondsLabel;

  /// No description provided for @rechargeTitle.
  ///
  /// In ar, this message translates to:
  /// **'شحن العملات'**
  String get rechargeTitle;

  /// No description provided for @exchange.
  ///
  /// In ar, this message translates to:
  /// **'تبادل'**
  String get exchange;

  /// No description provided for @withdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب'**
  String get withdraw;

  /// No description provided for @transactionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get transactionsTitle;

  /// No description provided for @firstRechargeBonus.
  ///
  /// In ar, this message translates to:
  /// **'بونص أول شحنة ×٢ 🎁'**
  String get firstRechargeBonus;

  /// No description provided for @payWithStore.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عبر متجر التطبيقات'**
  String get payWithStore;

  /// No description provided for @confirmPurchase.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الشراء'**
  String get confirmPurchase;

  /// No description provided for @purchaseSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت العملية بنجاح! 🎉'**
  String get purchaseSuccess;

  /// No description provided for @doneLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get doneLabel;

  /// No description provided for @shopTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get shopTitle;

  /// No description provided for @shopFrames.
  ///
  /// In ar, this message translates to:
  /// **'إطارات'**
  String get shopFrames;

  /// No description provided for @shopEntry.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get shopEntry;

  /// No description provided for @shopVehicles.
  ///
  /// In ar, this message translates to:
  /// **'مركبات'**
  String get shopVehicles;

  /// No description provided for @shopBubbles.
  ///
  /// In ar, this message translates to:
  /// **'فقاعات'**
  String get shopBubbles;

  /// No description provided for @shopThemes.
  ///
  /// In ar, this message translates to:
  /// **'ثيمات'**
  String get shopThemes;

  /// No description provided for @shopCards.
  ///
  /// In ar, this message translates to:
  /// **'بطاقات'**
  String get shopCards;

  /// No description provided for @shopIds.
  ///
  /// In ar, this message translates to:
  /// **'ID مميز'**
  String get shopIds;

  /// No description provided for @shopPlates.
  ///
  /// In ar, this message translates to:
  /// **'لوحات'**
  String get shopPlates;

  /// No description provided for @buy.
  ///
  /// In ar, this message translates to:
  /// **'شراء'**
  String get buy;

  /// No description provided for @owned.
  ///
  /// In ar, this message translates to:
  /// **'مملوك'**
  String get owned;

  /// No description provided for @permanent.
  ///
  /// In ar, this message translates to:
  /// **'دائم'**
  String get permanent;

  /// No description provided for @durationDays.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوماً'**
  String durationDays(int days);

  /// No description provided for @bagTitle.
  ///
  /// In ar, this message translates to:
  /// **'حقيبتي'**
  String get bagTitle;

  /// No description provided for @equip.
  ///
  /// In ar, this message translates to:
  /// **'ارتداء'**
  String get equip;

  /// No description provided for @unequip.
  ///
  /// In ar, this message translates to:
  /// **'خلع'**
  String get unequip;

  /// No description provided for @equipped.
  ///
  /// In ar, this message translates to:
  /// **'مُرتدى'**
  String get equipped;

  /// No description provided for @exchangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبادل الماس'**
  String get exchangeTitle;

  /// No description provided for @exchangeRate.
  ///
  /// In ar, this message translates to:
  /// **'كل ١٠٠ ماسة = ٨٠ عملة ذهبية'**
  String get exchangeRate;

  /// No description provided for @exchangeNow.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الآن'**
  String get exchangeNow;

  /// No description provided for @withdrawTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب سحب'**
  String get withdrawTitle;

  /// No description provided for @withdrawBalanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك من الماس'**
  String get withdrawBalanceLabel;

  /// No description provided for @withdrawRateLabel.
  ///
  /// In ar, this message translates to:
  /// **'1000 ماسة = {usd} دولار'**
  String withdrawRateLabel(String usd);

  /// No description provided for @withdrawMinLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للسحب: {n} ماسة'**
  String withdrawMinLabel(int n);

  /// No description provided for @withdrawAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'عدد الماس'**
  String get withdrawAmountHint;

  /// No description provided for @withdrawSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get withdrawSubmit;

  /// No description provided for @withdrawSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك وهو قيد المراجعة 🕐'**
  String get withdrawSuccess;

  /// No description provided for @withdrawKycNeeded.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من الهوية مطلوب قبل السحب — تواصل مع وكالتك'**
  String get withdrawKycNeeded;

  /// No description provided for @withdrawErrorMin.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أقل من الحد الأدنى'**
  String get withdrawErrorMin;

  /// No description provided for @withdrawErrorBalance.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الماس لا يكفي'**
  String get withdrawErrorBalance;

  /// No description provided for @withdrawMyRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get withdrawMyRequests;

  /// No description provided for @withdrawStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get withdrawStatusPending;

  /// No description provided for @withdrawStatusApproved.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get withdrawStatusApproved;

  /// No description provided for @withdrawStatusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع ✅'**
  String get withdrawStatusPaid;

  /// No description provided for @withdrawStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض (تم رد الماس)'**
  String get withdrawStatusRejected;

  /// No description provided for @withdrawNote.
  ///
  /// In ar, this message translates to:
  /// **'السحب متاح للمضيفين الموثّقين عبر الوكالة — قريباً'**
  String get withdrawNote;

  /// No description provided for @insufficientDiamonds.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الماس لا يكفي'**
  String get insufficientDiamonds;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف'**
  String get editProfile;

  /// No description provided for @bioLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عني'**
  String get bioLabel;

  /// No description provided for @fansLabel.
  ///
  /// In ar, this message translates to:
  /// **'المعجبون'**
  String get fansLabel;

  /// No description provided for @followingLabel.
  ///
  /// In ar, this message translates to:
  /// **'أتابع'**
  String get followingLabel;

  /// No description provided for @friendsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأصدقاء'**
  String get friendsLabel;

  /// No description provided for @visitorsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الزوار'**
  String get visitorsLabel;

  /// No description provided for @giftWallTitle.
  ///
  /// In ar, this message translates to:
  /// **'حائط الهدايا'**
  String get giftWallTitle;

  /// No description provided for @medalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الميداليات'**
  String get medalsTitle;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @levelsCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز المستويات'**
  String get levelsCenter;

  /// No description provided for @vipCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز VIP'**
  String get vipCenter;

  /// No description provided for @cpCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز CP'**
  String get cpCenter;

  /// No description provided for @wealthTitle.
  ///
  /// In ar, this message translates to:
  /// **'الثروة'**
  String get wealthTitle;

  /// No description provided for @charmTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجاذبية'**
  String get charmTitle;

  /// No description provided for @levelN.
  ///
  /// In ar, this message translates to:
  /// **'المستوى {n}'**
  String levelN(int n);

  /// No description provided for @toNextLevel.
  ///
  /// In ar, this message translates to:
  /// **'{n} نقطة للمستوى التالي'**
  String toNextLevel(int n);

  /// No description provided for @howToWealth.
  ///
  /// In ar, this message translates to:
  /// **'كيف ترتقي؟ أرسل الهدايا، اشحن العملات، وشارك في الفعاليات'**
  String get howToWealth;

  /// No description provided for @howToCharm.
  ///
  /// In ar, this message translates to:
  /// **'كيف ترتقي؟ استقبل الهدايا وكن محبوباً في الغرف'**
  String get howToCharm;

  /// No description provided for @vipPrivileges.
  ///
  /// In ar, this message translates to:
  /// **'الامتيازات'**
  String get vipPrivileges;

  /// No description provided for @vipActivate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل / تجديد'**
  String get vipActivate;

  /// No description provided for @vipPerkEntry.
  ///
  /// In ar, this message translates to:
  /// **'دخول مميز للغرف'**
  String get vipPerkEntry;

  /// No description provided for @vipPerkFrame.
  ///
  /// In ar, this message translates to:
  /// **'إطار حصري'**
  String get vipPerkFrame;

  /// No description provided for @vipPerkBadge.
  ///
  /// In ar, this message translates to:
  /// **'شارة VIP بجانب الاسم'**
  String get vipPerkBadge;

  /// No description provided for @vipPerkGifts.
  ///
  /// In ar, this message translates to:
  /// **'هدايا حصرية'**
  String get vipPerkGifts;

  /// No description provided for @vipPerkSeat.
  ///
  /// In ar, this message translates to:
  /// **'أولوية المقاعد'**
  String get vipPerkSeat;

  /// No description provided for @vipPerkShield.
  ///
  /// In ar, this message translates to:
  /// **'حماية من الطرد'**
  String get vipPerkShield;

  /// No description provided for @cpNoPartner.
  ///
  /// In ar, this message translates to:
  /// **'لا شريك بعد — اختر توأم روحك 💞'**
  String get cpNoPartner;

  /// No description provided for @cpInvitePartner.
  ///
  /// In ar, this message translates to:
  /// **'دعوة شريك'**
  String get cpInvitePartner;

  /// No description provided for @cpAnniversary.
  ///
  /// In ar, this message translates to:
  /// **'ذكرى الارتباط'**
  String get cpAnniversary;

  /// No description provided for @cpDaysTogether.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوماً معاً'**
  String cpDaysTogether(int n);

  /// No description provided for @sendMessageAction.
  ///
  /// In ar, this message translates to:
  /// **'رسالة'**
  String get sendMessageAction;

  /// No description provided for @addFriend.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صديق'**
  String get addFriend;

  /// No description provided for @inviteCp.
  ///
  /// In ar, this message translates to:
  /// **'دعوة CP'**
  String get inviteCp;

  /// No description provided for @block.
  ///
  /// In ar, this message translates to:
  /// **'حظر'**
  String get block;

  /// No description provided for @blockedToast.
  ///
  /// In ar, this message translates to:
  /// **'تم الحظر 🚫'**
  String get blockedToast;

  /// No description provided for @messagesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا محادثات بعد — اسحب للتحديث'**
  String get messagesEmpty;

  /// No description provided for @chatToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get chatYesterday;

  /// No description provided for @contentBlocked.
  ///
  /// In ar, this message translates to:
  /// **'المحتوى يخالف إرشادات المجتمع 🛡️'**
  String get contentBlocked;

  /// No description provided for @reportedToast.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال البلاغ، شكراً لك 🛡️'**
  String get reportedToast;

  /// No description provided for @cpLinked.
  ///
  /// In ar, this message translates to:
  /// **'تهانينا! أصبحتما ثنائي CP 💞'**
  String get cpLinked;

  /// No description provided for @momentsTab.
  ///
  /// In ar, this message translates to:
  /// **'لحظات'**
  String get momentsTab;

  /// No description provided for @newMoment.
  ///
  /// In ar, this message translates to:
  /// **'لحظة جديدة'**
  String get newMoment;

  /// No description provided for @momentHint.
  ///
  /// In ar, this message translates to:
  /// **'بمَ تفكر؟ شارك لحظتك…'**
  String get momentHint;

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get publish;

  /// No description provided for @attachPhoto.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق صورة'**
  String get attachPhoto;

  /// No description provided for @commentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get commentsTitle;

  /// No description provided for @writeComment.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تعليقاً…'**
  String get writeComment;

  /// No description provided for @shareAction.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get shareAction;

  /// No description provided for @sharedToast.
  ///
  /// In ar, this message translates to:
  /// **'تمت المشاركة ✨'**
  String get sharedToast;

  /// No description provided for @chatsTab.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات'**
  String get chatsTab;

  /// No description provided for @interactionsTab.
  ///
  /// In ar, this message translates to:
  /// **'التفاعلات'**
  String get interactionsTab;

  /// No description provided for @systemTab.
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get systemTab;

  /// No description provided for @voiceMessage.
  ///
  /// In ar, this message translates to:
  /// **'رسالة صوتية'**
  String get voiceMessage;

  /// No description provided for @imageMessage.
  ///
  /// In ar, this message translates to:
  /// **'صورة 🖼️'**
  String get imageMessage;

  /// No description provided for @giftDmText.
  ///
  /// In ar, this message translates to:
  /// **'أرسل لك هدية'**
  String get giftDmText;

  /// No description provided for @eventOngoing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الآن'**
  String get eventOngoing;

  /// No description provided for @eventUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get eventUpcoming;

  /// No description provided for @eventRules.
  ///
  /// In ar, this message translates to:
  /// **'الشروط'**
  String get eventRules;

  /// No description provided for @eventRewards.
  ///
  /// In ar, this message translates to:
  /// **'الجوائز'**
  String get eventRewards;

  /// No description provided for @participate.
  ///
  /// In ar, this message translates to:
  /// **'شارك الآن'**
  String get participate;

  /// No description provided for @checkInTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحضور اليومي'**
  String get checkInTitle;

  /// No description provided for @checkInClaim.
  ///
  /// In ar, this message translates to:
  /// **'استلم مكافأة اليوم'**
  String get checkInClaim;

  /// No description provided for @checkInDone.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام مكافأة اليوم ✔'**
  String get checkInDone;

  /// No description provided for @dayN.
  ///
  /// In ar, this message translates to:
  /// **'يوم {n}'**
  String dayN(int n);

  /// No description provided for @questsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get questsTitle;

  /// No description provided for @questDaily.
  ///
  /// In ar, this message translates to:
  /// **'يومية'**
  String get questDaily;

  /// No description provided for @questWeekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعية'**
  String get questWeekly;

  /// No description provided for @claim.
  ///
  /// In ar, this message translates to:
  /// **'استلام'**
  String get claim;

  /// No description provided for @claimedLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم ✔'**
  String get claimedLabel;

  /// No description provided for @wheelTitle.
  ///
  /// In ar, this message translates to:
  /// **'عجلة الحظ'**
  String get wheelTitle;

  /// No description provided for @spinLabel.
  ///
  /// In ar, this message translates to:
  /// **'أدر العجلة · {cost} 🪙'**
  String spinLabel(int cost);

  /// No description provided for @wheelOddsNote.
  ///
  /// In ar, this message translates to:
  /// **'الاحتمالات معلنة: كل قطاع 12.5٪'**
  String get wheelOddsNote;

  /// No description provided for @youWon.
  ///
  /// In ar, this message translates to:
  /// **'ربحت {prize}'**
  String youWon(String prize);

  /// No description provided for @rankingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get rankingsTitle;

  /// No description provided for @scopeDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get scopeDay;

  /// No description provided for @scopeWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get scopeWeek;

  /// No description provided for @scopeMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get scopeMonth;

  /// No description provided for @scopeAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get scopeAll;

  /// No description provided for @rankRooms.
  ///
  /// In ar, this message translates to:
  /// **'الغرف'**
  String get rankRooms;

  /// No description provided for @rankDonors.
  ///
  /// In ar, this message translates to:
  /// **'الداعمون'**
  String get rankDonors;

  /// No description provided for @rankReceivers.
  ///
  /// In ar, this message translates to:
  /// **'المستقبلون'**
  String get rankReceivers;

  /// No description provided for @rankStars.
  ///
  /// In ar, this message translates to:
  /// **'النجوم'**
  String get rankStars;

  /// No description provided for @rankAgencies.
  ///
  /// In ar, this message translates to:
  /// **'الوكالات'**
  String get rankAgencies;

  /// No description provided for @agencyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوكالة'**
  String get agencyTitle;

  /// No description provided for @agencyHosts.
  ///
  /// In ar, this message translates to:
  /// **'المضيفون'**
  String get agencyHosts;

  /// No description provided for @agencyJoin.
  ///
  /// In ar, this message translates to:
  /// **'انضم كمضيف'**
  String get agencyJoin;

  /// No description provided for @agencyJoined.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك — سنتواصل معك ✨'**
  String get agencyJoined;

  /// No description provided for @agencyManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المضيفين'**
  String get agencyManage;

  /// No description provided for @agencyRevenue.
  ///
  /// In ar, this message translates to:
  /// **'إيرادات هذا الشهر'**
  String get agencyRevenue;

  /// No description provided for @agencyHours.
  ///
  /// In ar, this message translates to:
  /// **'{n} ساعة'**
  String agencyHours(int n);

  /// No description provided for @clubTitle.
  ///
  /// In ar, this message translates to:
  /// **'النادي'**
  String get clubTitle;

  /// No description provided for @clubMembers.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get clubMembers;

  /// No description provided for @clubRoom.
  ///
  /// In ar, this message translates to:
  /// **'غرفة النادي'**
  String get clubRoom;

  /// No description provided for @clubJoinRoom.
  ///
  /// In ar, this message translates to:
  /// **'ادخل الغرفة'**
  String get clubJoinRoom;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والأمان'**
  String get settingsAccount;

  /// No description provided for @settingsLinkedAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات المرتبطة'**
  String get settingsLinkedAccounts;

  /// No description provided for @settingsPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get settingsPhone;

  /// No description provided for @settingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get settingsPrivacy;

  /// No description provided for @settingsWhoCanMessage.
  ///
  /// In ar, this message translates to:
  /// **'من يمكنه مراسلتي'**
  String get settingsWhoCanMessage;

  /// No description provided for @everyone.
  ///
  /// In ar, this message translates to:
  /// **'الجميع'**
  String get everyone;

  /// No description provided for @friendsOnly.
  ///
  /// In ar, this message translates to:
  /// **'الأصدقاء فقط'**
  String get friendsOnly;

  /// No description provided for @nobody.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد'**
  String get nobody;

  /// No description provided for @settingsBlockList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الحظر'**
  String get settingsBlockList;

  /// No description provided for @unblock.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحظر'**
  String get unblock;

  /// No description provided for @blockListEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محظورون'**
  String get blockListEmpty;

  /// No description provided for @settingsInvisible.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الخفي'**
  String get settingsInvisible;

  /// No description provided for @settingsNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsNotifications;

  /// No description provided for @notifRooms.
  ///
  /// In ar, this message translates to:
  /// **'دعوات الغرف'**
  String get notifRooms;

  /// No description provided for @notifMessages.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل الخاصة'**
  String get notifMessages;

  /// No description provided for @notifEvents.
  ///
  /// In ar, this message translates to:
  /// **'الفعاليات والعروض'**
  String get notifEvents;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @settingsSeasonalTheme.
  ///
  /// In ar, this message translates to:
  /// **'الثيم الموسمي'**
  String get settingsSeasonalTheme;

  /// No description provided for @themeRoyal.
  ///
  /// In ar, this message translates to:
  /// **'الليل الملكي'**
  String get themeRoyal;

  /// No description provided for @themeRamadan.
  ///
  /// In ar, this message translates to:
  /// **'ليالي رمضان'**
  String get themeRamadan;

  /// No description provided for @settingsTeenMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع المراهقين'**
  String get settingsTeenMode;

  /// No description provided for @settingsHelp.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والملاحظات'**
  String get settingsHelp;

  /// No description provided for @settingsReportProblem.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن مشكلة'**
  String get settingsReportProblem;

  /// No description provided for @settingsAbout.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get settingsAbout;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج؟'**
  String get logoutConfirm;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف حسابك نهائياً. هل أنت متأكد؟'**
  String get deleteAccountConfirm;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت 📡'**
  String get offlineBanner;

  /// No description provided for @maintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'صيانة مجدولة'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In ar, this message translates to:
  /// **'نعود إليكم قريباً بتجربة أفضل 🛠️'**
  String get maintenanceBody;

  /// No description provided for @statesSection.
  ///
  /// In ar, this message translates to:
  /// **'الحالات العامة'**
  String get statesSection;

  /// No description provided for @sitHere.
  ///
  /// In ar, this message translates to:
  /// **'اجلس هنا 🎤'**
  String get sitHere;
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
