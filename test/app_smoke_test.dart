import 'package:azure_chat/app/app.dart';
import 'package:azure_chat/core/storage/secure_store.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// App de test : stockage sécurisé en mémoire (pas de Keystore en test).
Widget testApp() => ProviderScope(
      overrides: [
        secureStoreProvider.overrideWithValue(InMemorySecureStore()),
      ],
      child: const AzureChatApp(),
    );

/// Termine une transition de route (pumpAndSettle est inutilisable : l'UI
/// contient des animations infinies voulues — ondes, shimmer).
///
/// 900 ms : la transition Android par défaut (FadeForwards, M3) dure 800 ms.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
  await tester.pump();
}

/// Passe le splash (1,9 s) et la transition vers le choix de langue.
Future<void> passSplash(WidgetTester tester) async {
  await tester.pumpWidget(testApp());
  await tester.pump(const Duration(milliseconds: 2000));
  await settle(tester);
}

void main() {
  testWidgets('splash → langue, en arabe RTL et Dark Mode', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pump();

    // Splash : logo + nom de l'app.
    expect(find.text('أزور شات'), findsOneWidget);

    // Après le splash, arrivée sur le choix de langue.
    await tester.pump(const Duration(milliseconds: 2000));
    await settle(tester);
    expect(find.text('اختر لغتك'), findsOneWidget);

    // RTL + Dark Mode.
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('flux complet : langue → onboarding → invité → accueil',
      (tester) async {
    await passSplash(tester);

    // Langue → continuer.
    await tester.tap(find.text('متابعة'));
    await settle(tester);

    // Onboarding → passer.
    expect(find.text('تخطي'), findsOneWidget);
    await tester.tap(find.text('تخطي'));
    await settle(tester);

    // Connexion → invité.
    expect(find.text('أهلاً بك في أزور شات'), findsOneWidget);
    await tester.tap(find.text('الدخول كزائر'));
    // Délai mock (300 ms) + navigation + chargement accueil (~550 ms).
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));

    // Accueil : onglets + nav ornée.
    expect(find.text('الشائع'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
  });

  testWidgets('OTP : 123456 accepté, autre code refusé', (tester) async {
    await passSplash(tester);

    await tester.tap(find.text('متابعة'));
    await settle(tester);
    await tester.tap(find.text('تخطي'));
    await settle(tester);

    // Téléphone.
    await tester.tap(find.text('المتابعة برقم الهاتف'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '512345678');
    await tester.tap(find.text('إرسال الرمز'));
    await tester.pump(const Duration(milliseconds: 1000));
    await settle(tester);

    // OTP faux → erreur affichée.
    expect(find.text('رمز التحقق'), findsOneWidget);
    const otpField = ValueKey('otpField');
    await tester.enterText(find.byKey(otpField), '000000');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.text('الرمز غير صحيح، حاول مجدداً'), findsOneWidget);

    // OTP correct → création de profil.
    await tester.enterText(find.byKey(otpField), '123456');
    await tester.pump(const Duration(milliseconds: 800));
    await settle(tester);
    expect(find.text('أنشئ ملفك الشخصي'), findsOneWidget);

    // Pseudo requis : continuer sans rien → erreur.
    await tester.ensureVisible(find.text('متابعة'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pump();
    expect(find.text('الاسم المستعار مطلوب'), findsOneWidget);

    // Pseudo + continuer → permissions → accueil.
    await tester.enterText(find.byType(TextField).first, 'نور');
    await tester.ensureVisible(find.text('متابعة'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await settle(tester);
    expect(find.text('قبل أن نبدأ'), findsOneWidget);
    await tester.tap(find.text('السماح والمتابعة'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('الشائع'), findsOneWidget);
  });
}
