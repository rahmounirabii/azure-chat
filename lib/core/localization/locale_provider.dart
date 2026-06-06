import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Locale active de l'application (arabe par défaut — langue principale).
///
/// L'écran « choix de langue » et les réglages la modifient ; `app.dart` la
/// fournit à `MaterialApp` (le RTL/LTR suit automatiquement).
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('ar');

  /// Active l'arabe.
  void setArabic() => state = const Locale('ar');

  /// Active l'anglais.
  void setEnglish() => state = const Locale('en');
}

/// Locale active.
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
