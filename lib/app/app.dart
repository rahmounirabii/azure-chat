import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Racine de l'application : thème sombre, arabe/RTL natif, navigation.
///
/// Décisions structurantes (voir docs/UX_UI_SPEC.md §A et F) :
/// - **Dark Mode forcé** : l'identité visuelle de l'app est un dark opulent ;
///   il n'existe pas de thème clair.
/// - **Arabe langue principale** : la locale par défaut est `ar`, ce qui rend
///   toute l'app RTL nativement. L'anglais est secondaire.
class AzureChatApp extends ConsumerWidget {
  /// Crée la racine de l'application.
  const AzureChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
      debugShowCheckedModeBanner: false,

      // Dark Mode opulent — pas de thème clair (identité de l'app).
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,

      // Arabe principal (RTL), anglais secondaire.
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
