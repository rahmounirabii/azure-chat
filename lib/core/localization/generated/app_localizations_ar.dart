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
}
