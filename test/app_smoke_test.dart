import 'package:azure_chat/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la coquille démarre en arabe, RTL et Dark Mode', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AzureChatApp()));
    // NB : pas de pumpAndSettle — l'UI contient des animations infinies
    // voulues (ondes sonores, shimmer). On avance le temps manuellement.
    await tester.pump();
    // Laisse passer les délais artificiels des repositories mock.
    await tester.pump(const Duration(seconds: 1));

    // L'accueil affiche ses onglets arabes et la nav ornée.
    expect(find.text('الشائع'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);

    // La locale active rend l'app en RTL.
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);

    // Le thème est sombre (Dark Mode imposé).
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
