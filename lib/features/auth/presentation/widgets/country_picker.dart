import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Pays sélectionnable (indicatif téléphonique + drapeau).
class Country {
  /// Crée un pays.
  const Country(this.code, this.flag, this.dialCode, this.nameAr, this.nameEn);

  /// Code ISO (ex. `SA`).
  final String code;

  /// Emoji drapeau.
  final String flag;

  /// Indicatif (ex. `+966`).
  final String dialCode;

  /// Nom arabe.
  final String nameAr;

  /// Nom anglais.
  final String nameEn;

  /// Nom selon la locale active.
  String nameFor(Locale locale) =>
      locale.languageCode == 'ar' ? nameAr : nameEn;
}

/// Pays proposés (monde arabe d'abord — public cible — puis divers).
const countries = <Country>[
  Country('SA', '🇸🇦', '+966', 'السعودية', 'Saudi Arabia'),
  Country('EG', '🇪🇬', '+20', 'مصر', 'Egypt'),
  Country('MA', '🇲🇦', '+212', 'المغرب', 'Morocco'),
  Country('DZ', '🇩🇿', '+213', 'الجزائر', 'Algeria'),
  Country('TN', '🇹🇳', '+216', 'تونس', 'Tunisia'),
  Country('KW', '🇰🇼', '+965', 'الكويت', 'Kuwait'),
  Country('AE', '🇦🇪', '+971', 'الإمارات', 'UAE'),
  Country('QA', '🇶🇦', '+974', 'قطر', 'Qatar'),
  Country('BH', '🇧🇭', '+973', 'البحرين', 'Bahrain'),
  Country('OM', '🇴🇲', '+968', 'عُمان', 'Oman'),
  Country('JO', '🇯🇴', '+962', 'الأردن', 'Jordan'),
  Country('LB', '🇱🇧', '+961', 'لبنان', 'Lebanon'),
  Country('SY', '🇸🇾', '+963', 'سوريا', 'Syria'),
  Country('IQ', '🇮🇶', '+964', 'العراق', 'Iraq'),
  Country('YE', '🇾🇪', '+967', 'اليمن', 'Yemen'),
  Country('LY', '🇱🇾', '+218', 'ليبيا', 'Libya'),
  Country('SD', '🇸🇩', '+249', 'السودان', 'Sudan'),
  Country('PS', '🇵🇸', '+970', 'فلسطين', 'Palestine'),
  Country('FR', '🇫🇷', '+33', 'فرنسا', 'France'),
  Country('US', '🇺🇸', '+1', 'أمريكا', 'USA'),
];

/// Trouve un pays par code ISO (repli : Arabie saoudite).
Country countryByCode(String code) => countries.firstWhere(
      (c) => c.code == code,
      orElse: () => countries.first,
    );

/// Ouvre le sélecteur de pays (bottom sheet) et renvoie le choix, ou `null`.
Future<Country?> showCountryPicker(BuildContext context) {
  final locale = Localizations.localeOf(context);

  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (context, scrollController) => ListView.separated(
        controller: scrollController,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        itemCount: countries.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: AppColors.outline),
        itemBuilder: (context, i) {
          final country = countries[i];
          return ListTile(
            onTap: () => Navigator.of(context).pop(country),
            leading: Text(
              country.flag,
              style: const TextStyle(fontSize: 22),
            ),
            title: Text(country.nameFor(locale), style: AppTypography.body),
            trailing: Text(
              country.dialCode,
              style: AppTypography.bodyStrong
                  .copyWith(color: AppColors.gold400),
            ),
          );
        },
      ),
    ),
  );
}
