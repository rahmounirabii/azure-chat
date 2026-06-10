// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أزور شات';

  @override
  String get catalogTitle => 'كتالوج التصميم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navActivities => 'النشاطات';

  @override
  String get navRoom => 'غرفة';

  @override
  String get navMessages => 'المحادثة';

  @override
  String get navMe => 'أنا';

  @override
  String get tabPopular => 'الشائع';

  @override
  String get tabExplore => 'استكشاف';

  @override
  String get tabFollowing => 'متابعة';

  @override
  String get tabHashtag => 'هاشتاق';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterRecommended => 'يوصى به';

  @override
  String get filterNew => 'جديد';

  @override
  String get filterPopular => 'شعبي';

  @override
  String get filterParty => 'حفلة';

  @override
  String get filterMusic => 'موسيقى';

  @override
  String get filterGames => 'ألعاب';

  @override
  String get rankingCp => 'CP';

  @override
  String get rankingClub => 'نادي';

  @override
  String get rankingWealth => 'الثراء';

  @override
  String onlineCount(int count) {
    return '$count متصل';
  }

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get rankingEmpty => 'لا توجد بيانات لهذا التصنيف بعد';

  @override
  String get errorSubtitle => 'تحقق من اتصالك ثم حاول مجدداً';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get emptyRoomsTitle => 'لا توجد غرف هنا';

  @override
  String get emptyRoomsSubtitle => 'جرّب فلاتر أو دولة أخرى';

  @override
  String get comingSoon => 'قريباً…';

  @override
  String get comingSoonSubtitle => 'هذه الشاشة قيد البناء في المراحل القادمة';

  @override
  String get pipListening => 'تستمع الآن';

  @override
  String get languageTitle => 'اختر لغتك';

  @override
  String get languageSubtitle => 'يمكنك تغييرها لاحقاً من الإعدادات';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get skip => 'تخطي';

  @override
  String get onboarding1Tag => 'صوت مباشر';

  @override
  String get onboarding1Title => 'عِش أجواء الصالونات الصوتية';

  @override
  String get onboarding1Subtitle =>
      'غرف نابضة بالحياة، أصدقاء جدد، ومقعد على المسرح بانتظارك';

  @override
  String get onboarding2Tag => 'هدايا أسطورية';

  @override
  String get onboarding2Title => 'أرسل هدايا تُضيء الشاشة';

  @override
  String get onboarding2Subtitle =>
      'تأثيرات مبهرة، كومبو ×٩٩، وتألّق في صدارة الترتيب';

  @override
  String get onboarding3Tag => 'تحدَّ أصدقاءك';

  @override
  String get onboarding3Title => 'ألعاب جماعية داخل الغرفة';

  @override
  String get onboarding3Subtitle =>
      'لودو، أونو والمزيد — العب وأنت تدردش بصوتك';

  @override
  String get startNow => 'ابدأ الآن';

  @override
  String get loginWelcome => 'أهلاً بك في أزور شات';

  @override
  String get loginSubtitle => 'سجّل الدخول للمتابعة';

  @override
  String get loginWithPhone => 'المتابعة برقم الهاتف';

  @override
  String get loginWithGoogle => 'المتابعة عبر Google';

  @override
  String get loginWithApple => 'المتابعة عبر Apple';

  @override
  String get loginWithFacebook => 'المتابعة عبر Facebook';

  @override
  String get loginAsGuest => 'الدخول كزائر';

  @override
  String get orContinueWith => 'أو المتابعة عبر';

  @override
  String get loginTerms =>
      'بمتابعتك فأنت توافق على شروط الاستخدام وسياسة الخصوصية';

  @override
  String get phoneTitle => 'رقم هاتفك';

  @override
  String get phoneSubtitle => 'سنرسل لك رمز تحقق لتأكيد رقمك';

  @override
  String get phoneHint => '5X XXX XXXX';

  @override
  String get phoneInvalid => 'رقم الهاتف غير صحيح';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get otpTitle => 'رمز التحقق';

  @override
  String otpSubtitle(String phone) {
    return 'أدخل الرمز المُرسل إلى $phone';
  }

  @override
  String get otpHintMock => 'للمعاينة: الرمز هو 123456';

  @override
  String get otpWrong => 'الرمز غير صحيح، حاول مجدداً';

  @override
  String get otpResend => 'إعادة الإرسال';

  @override
  String otpResendIn(int seconds) {
    return 'إعادة الإرسال خلال $seconds ث';
  }

  @override
  String get verify => 'تأكيد';

  @override
  String get profileSetupTitle => 'أنشئ ملفك الشخصي';

  @override
  String get profileSetupSubtitle => 'عرّف عن نفسك للآخرين';

  @override
  String get nicknameLabel => 'الاسم المستعار';

  @override
  String get nicknameHint => 'مثال: نور';

  @override
  String get nicknameRequired => 'الاسم المستعار مطلوب';

  @override
  String get genderLabel => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get birthDateLabel => 'تاريخ الميلاد';

  @override
  String get birthDatePick => 'اختر تاريخ ميلادك';

  @override
  String get countryLabel => 'الدولة';

  @override
  String get adultOnlyNote => 'أزور شات متاح لمن هم بعمر 18 عاماً فما فوق';

  @override
  String get teenModeBlocked =>
      'وضع المراهقين مفعّل — ميزات الشراء والهدايا معطلة 🛡️';

  @override
  String get permissionsTitle => 'قبل أن نبدأ';

  @override
  String get permissionsSubtitle => 'نحتاج بعض الأذونات لتجربة كاملة';

  @override
  String get permissionMicTitle => 'الميكروفون';

  @override
  String get permissionMicSubtitle => 'للتحدث في الغرف الصوتية مع أصدقائك';

  @override
  String get permissionNotifTitle => 'الإشعارات';

  @override
  String get permissionNotifSubtitle => 'لتصلك دعوات الغرف ورسائل أصدقائك';

  @override
  String get allowAndContinue => 'السماح والمتابعة';

  @override
  String get later => 'لاحقاً';

  @override
  String roomIdLabel(String id) {
    return 'ID: $id';
  }

  @override
  String get follow => 'متابعة';

  @override
  String get following => 'أتابعه';

  @override
  String get chatHint => 'اكتب رسالة…';

  @override
  String get giftDrawerTitle => 'الهدايا';

  @override
  String get giftTabNormal => 'عادية';

  @override
  String get giftTabLuxury => 'فاخرة';

  @override
  String get giftTabCp => 'CP';

  @override
  String get giftTabLucky => 'الحظ';

  @override
  String get giftTabBag => 'حقيبتي';

  @override
  String get bagEmpty => 'حقيبتك فارغة';

  @override
  String get recipientLabel => 'إلى';

  @override
  String get recipientHost => 'المضيف';

  @override
  String get recipientAll => 'الجميع';

  @override
  String get sendGift => 'إرسال';

  @override
  String get recharge => 'شحن';

  @override
  String get insufficientCoins => 'رصيدك لا يكفي — اشحن الآن 🪙';

  @override
  String luckyOddsLabel(String odds) {
    return 'نسب الحظ: $odds';
  }

  @override
  String get miniGift => 'هدية';

  @override
  String get miniMention => 'منشن';

  @override
  String get miniProfile => 'الملف';

  @override
  String get hostMute => 'كتم';

  @override
  String get hostUnmute => 'إلغاء الكتم';

  @override
  String get hostKick => 'طرد';

  @override
  String get hostLock => 'قفل المقعد';

  @override
  String get hostUnlock => 'فتح المقعد';

  @override
  String get report => 'تبليغ';

  @override
  String vipEntry(String name, int level) {
    return '$name · VIP$level دخل الغرفة بأبهة';
  }

  @override
  String get hostBadge => 'مضيف';

  @override
  String get hostPanelTitle => 'إدارة الغرفة';

  @override
  String get roomSettings => 'إعدادات الغرفة';

  @override
  String get announcement => 'الإعلان';

  @override
  String get music => 'الموسيقى';

  @override
  String get luckyBag => 'حقيبة الحظ';

  @override
  String get muteAll => 'كتم الجميع';

  @override
  String get micModeFree => 'مايك حر';

  @override
  String get micModeInvite => 'مايك بدعوة';

  @override
  String get pkStart => 'بدء PK';

  @override
  String get pkStop => 'إيقاف PK';

  @override
  String get roomNameLabel => 'اسم الغرفة';

  @override
  String get roomNameRequired => 'اسم الغرفة مطلوب';

  @override
  String get welcomeMessageLabel => 'رسالة الترحيب';

  @override
  String get announcementLabel => 'نص الإعلان';

  @override
  String get lockRoomLabel => 'غرفة مقفلة';

  @override
  String get tagsLabel => 'الوسوم';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get stopMusic => 'إيقاف الموسيقى';

  @override
  String get nowPlaying => 'يُشغَّل الآن';

  @override
  String get luckyBagAmount => 'قيمة الحقيبة';

  @override
  String get luckyBagClaims => 'عدد الحصص';

  @override
  String get dropBag => 'إرسال الحقيبة';

  @override
  String get claimBag => 'اضغط لتحصل على نصيبك!';

  @override
  String get pkOurRoom => 'غرفتنا';

  @override
  String get pkRivalRoom => 'الخصم';

  @override
  String get gamesTitle => 'الألعاب';

  @override
  String get gameLudo => 'لودو';

  @override
  String get gameUno => 'أونو';

  @override
  String get gameSdkNote => 'تكامل عبر SDK — هذه معاينة الواجهة فقط';

  @override
  String get gameLaunch => 'ابدأ اللعبة';

  @override
  String get gameAddAi => 'العب ضد الروبوتات 🤖';

  @override
  String get gameQuit => 'خروج من اللعبة';

  @override
  String get gameWinnerLabel => 'الفائز';

  @override
  String get gameTableWaiting => 'اللاعبون ينضمون إلى الطاولة…';

  @override
  String get createRoomTitle => 'أنشئ غرفتك';

  @override
  String get createRoomSubtitle => 'كن مضيفاً وادعُ أصدقاءك';

  @override
  String get createRoom => 'إنشاء الغرفة';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get categoryFriends => 'أصدقاء';

  @override
  String get categoryParty => 'حفلة';

  @override
  String get categoryMusic => 'موسيقى';

  @override
  String get categoryGames => 'ألعاب';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get walletTitle => 'محفظتي';

  @override
  String get coinsLabel => 'العملات الذهبية';

  @override
  String get diamondsLabel => 'الماس';

  @override
  String get rechargeTitle => 'شحن العملات';

  @override
  String get exchange => 'تبادل';

  @override
  String get withdraw => 'سحب';

  @override
  String get transactionsTitle => 'السجل';

  @override
  String get firstRechargeBonus => 'بونص أول شحنة ×٢ 🎁';

  @override
  String get payWithStore => 'الدفع عبر متجر التطبيقات';

  @override
  String get confirmPurchase => 'تأكيد الشراء';

  @override
  String get purchaseSuccess => 'تمت العملية بنجاح! 🎉';

  @override
  String get doneLabel => 'تم';

  @override
  String get shopTitle => 'المتجر';

  @override
  String get shopFrames => 'إطارات';

  @override
  String get shopEntry => 'دخول';

  @override
  String get shopVehicles => 'مركبات';

  @override
  String get shopBubbles => 'فقاعات';

  @override
  String get shopThemes => 'ثيمات';

  @override
  String get shopCards => 'بطاقات';

  @override
  String get shopIds => 'ID مميز';

  @override
  String get shopPlates => 'لوحات';

  @override
  String get buy => 'شراء';

  @override
  String get owned => 'مملوك';

  @override
  String get permanent => 'دائم';

  @override
  String durationDays(int days) {
    return '$days يوماً';
  }

  @override
  String get bagTitle => 'حقيبتي';

  @override
  String get equip => 'ارتداء';

  @override
  String get unequip => 'خلع';

  @override
  String get equipped => 'مُرتدى';

  @override
  String get exchangeTitle => 'تبادل الماس';

  @override
  String get exchangeRate => 'كل ١٠٠ ماسة = ٨٠ عملة ذهبية';

  @override
  String get exchangeNow => 'تبديل الآن';

  @override
  String get withdrawTitle => 'طلب سحب';

  @override
  String get withdrawBalanceLabel => 'رصيدك من الماس';

  @override
  String withdrawRateLabel(String usd) {
    return '1000 ماسة = $usd دولار';
  }

  @override
  String withdrawMinLabel(int n) {
    return 'الحد الأدنى للسحب: $n ماسة';
  }

  @override
  String get withdrawAmountHint => 'عدد الماس';

  @override
  String get withdrawSubmit => 'إرسال الطلب';

  @override
  String get withdrawSuccess => 'تم استلام طلبك وهو قيد المراجعة 🕐';

  @override
  String get withdrawKycNeeded =>
      'التحقق من الهوية مطلوب قبل السحب — تواصل مع وكالتك';

  @override
  String get withdrawErrorMin => 'المبلغ أقل من الحد الأدنى';

  @override
  String get withdrawErrorBalance => 'رصيد الماس لا يكفي';

  @override
  String get withdrawMyRequests => 'طلباتي';

  @override
  String get withdrawStatusPending => 'قيد المراجعة';

  @override
  String get withdrawStatusApproved => 'مقبول';

  @override
  String get withdrawStatusPaid => 'مدفوع ✅';

  @override
  String get withdrawStatusRejected => 'مرفوض (تم رد الماس)';

  @override
  String get withdrawNote =>
      'السحب متاح للمضيفين الموثّقين عبر الوكالة — قريباً';

  @override
  String get insufficientDiamonds => 'رصيد الماس لا يكفي';

  @override
  String get editProfile => 'تعديل الملف';

  @override
  String get bioLabel => 'نبذة عني';

  @override
  String get fansLabel => 'المعجبون';

  @override
  String get followingLabel => 'أتابع';

  @override
  String get friendsLabel => 'الأصدقاء';

  @override
  String get visitorsLabel => 'الزوار';

  @override
  String get giftWallTitle => 'حائط الهدايا';

  @override
  String get medalsTitle => 'الميداليات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get levelsCenter => 'مركز المستويات';

  @override
  String get vipCenter => 'مركز VIP';

  @override
  String get cpCenter => 'مركز CP';

  @override
  String get wealthTitle => 'الثروة';

  @override
  String get charmTitle => 'الجاذبية';

  @override
  String levelN(int n) {
    return 'المستوى $n';
  }

  @override
  String toNextLevel(int n) {
    return '$n نقطة للمستوى التالي';
  }

  @override
  String get howToWealth =>
      'كيف ترتقي؟ أرسل الهدايا، اشحن العملات، وشارك في الفعاليات';

  @override
  String get howToCharm => 'كيف ترتقي؟ استقبل الهدايا وكن محبوباً في الغرف';

  @override
  String get vipPrivileges => 'الامتيازات';

  @override
  String get vipActivate => 'تفعيل / تجديد';

  @override
  String get vipPerkEntry => 'دخول مميز للغرف';

  @override
  String get vipPerkFrame => 'إطار حصري';

  @override
  String get vipPerkBadge => 'شارة VIP بجانب الاسم';

  @override
  String get vipPerkGifts => 'هدايا حصرية';

  @override
  String get vipPerkSeat => 'أولوية المقاعد';

  @override
  String get vipPerkShield => 'حماية من الطرد';

  @override
  String get cpNoPartner => 'لا شريك بعد — اختر توأم روحك 💞';

  @override
  String get cpInvitePartner => 'دعوة شريك';

  @override
  String get cpAnniversary => 'ذكرى الارتباط';

  @override
  String cpDaysTogether(int n) {
    return '$n يوماً معاً';
  }

  @override
  String get sendMessageAction => 'رسالة';

  @override
  String get addFriend => 'إضافة صديق';

  @override
  String get inviteCp => 'دعوة CP';

  @override
  String get block => 'حظر';

  @override
  String get blockedToast => 'تم الحظر 🚫';

  @override
  String get messagesEmpty => 'لا محادثات بعد — اسحب للتحديث';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';

  @override
  String get contentBlocked => 'المحتوى يخالف إرشادات المجتمع 🛡️';

  @override
  String get reportedToast => 'تم إرسال البلاغ، شكراً لك 🛡️';

  @override
  String get cpLinked => 'تهانينا! أصبحتما ثنائي CP 💞';

  @override
  String get momentsTab => 'لحظات';

  @override
  String get newMoment => 'لحظة جديدة';

  @override
  String get momentHint => 'بمَ تفكر؟ شارك لحظتك…';

  @override
  String get publish => 'نشر';

  @override
  String get attachPhoto => 'إرفاق صورة';

  @override
  String get commentsTitle => 'التعليقات';

  @override
  String get writeComment => 'اكتب تعليقاً…';

  @override
  String get shareAction => 'مشاركة';

  @override
  String get sharedToast => 'تمت المشاركة ✨';

  @override
  String get chatsTab => 'المحادثات';

  @override
  String get interactionsTab => 'التفاعلات';

  @override
  String get systemTab => 'النظام';

  @override
  String get voiceMessage => 'رسالة صوتية';

  @override
  String get imageMessage => 'صورة 🖼️';

  @override
  String get giftDmText => 'أرسل لك هدية';

  @override
  String get eventOngoing => 'جارٍ الآن';

  @override
  String get eventUpcoming => 'قادم';

  @override
  String get eventRules => 'الشروط';

  @override
  String get eventRewards => 'الجوائز';

  @override
  String get participate => 'شارك الآن';

  @override
  String get checkInTitle => 'الحضور اليومي';

  @override
  String get checkInClaim => 'استلم مكافأة اليوم';

  @override
  String get checkInDone => 'تم استلام مكافأة اليوم ✔';

  @override
  String dayN(int n) {
    return 'يوم $n';
  }

  @override
  String get questsTitle => 'المهام';

  @override
  String get questDaily => 'يومية';

  @override
  String get questWeekly => 'أسبوعية';

  @override
  String get claim => 'استلام';

  @override
  String get claimedLabel => 'تم ✔';

  @override
  String get wheelTitle => 'عجلة الحظ';

  @override
  String spinLabel(int cost) {
    return 'أدر العجلة · $cost 🪙';
  }

  @override
  String get wheelOddsNote => 'الاحتمالات معلنة: كل قطاع 12.5٪';

  @override
  String youWon(String prize) {
    return 'ربحت $prize';
  }

  @override
  String get rankingsTitle => 'الترتيب';

  @override
  String get scopeDay => 'اليوم';

  @override
  String get scopeWeek => 'الأسبوع';

  @override
  String get scopeMonth => 'الشهر';

  @override
  String get scopeAll => 'الكل';

  @override
  String get rankRooms => 'الغرف';

  @override
  String get rankDonors => 'الداعمون';

  @override
  String get rankReceivers => 'المستقبلون';

  @override
  String get rankStars => 'النجوم';

  @override
  String get rankAgencies => 'الوكالات';

  @override
  String get agencyTitle => 'الوكالة';

  @override
  String get agencyHosts => 'المضيفون';

  @override
  String get agencyJoin => 'انضم كمضيف';

  @override
  String get agencyJoined => 'تم استلام طلبك — سنتواصل معك ✨';

  @override
  String get agencyManage => 'إدارة المضيفين';

  @override
  String get agencyRevenue => 'إيرادات هذا الشهر';

  @override
  String agencyHours(int n) {
    return '$n ساعة';
  }

  @override
  String get clubTitle => 'النادي';

  @override
  String get clubMembers => 'الأعضاء';

  @override
  String get clubRoom => 'غرفة النادي';

  @override
  String get clubJoinRoom => 'ادخل الغرفة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAccount => 'الحساب والأمان';

  @override
  String get settingsLinkedAccounts => 'الحسابات المرتبطة';

  @override
  String get settingsPhone => 'رقم الهاتف';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get settingsWhoCanMessage => 'من يمكنه مراسلتي';

  @override
  String get everyone => 'الجميع';

  @override
  String get friendsOnly => 'الأصدقاء فقط';

  @override
  String get nobody => 'لا أحد';

  @override
  String get settingsBlockList => 'قائمة الحظر';

  @override
  String get unblock => 'إلغاء الحظر';

  @override
  String get blockListEmpty => 'لا يوجد محظورون';

  @override
  String get settingsInvisible => 'الوضع الخفي';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get notifRooms => 'دعوات الغرف';

  @override
  String get notifMessages => 'الرسائل الخاصة';

  @override
  String get notifEvents => 'الفعاليات والعروض';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsSeasonalTheme => 'الثيم الموسمي';

  @override
  String get themeRoyal => 'الليل الملكي';

  @override
  String get themeRamadan => 'ليالي رمضان';

  @override
  String get settingsTeenMode => 'وضع المراهقين';

  @override
  String get settingsHelp => 'المساعدة والملاحظات';

  @override
  String get settingsReportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل تريد تسجيل الخروج؟';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountConfirm => 'سيتم حذف حسابك نهائياً. هل أنت متأكد؟';

  @override
  String get confirm => 'تأكيد';

  @override
  String get offlineBanner => 'لا يوجد اتصال بالإنترنت 📡';

  @override
  String get maintenanceTitle => 'صيانة مجدولة';

  @override
  String get maintenanceBody => 'نعود إليكم قريباً بتجربة أفضل 🛠️';

  @override
  String get statesSection => 'الحالات العامة';

  @override
  String get sitHere => 'اجلس هنا 🎤';
}
