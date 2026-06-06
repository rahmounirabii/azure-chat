import 'package:azure_chat/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la coquille démarre en arabe, RTL et Dark Mode', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AzureChatApp()));
    await tester.pumpAndSettle();

    // L'écran d'accueil (catalogue en Phase 1) affiche son titre arabe.
    expect(find.text('كتالوج التصميم'), findsOneWidget);

    // La locale active rend l'app en RTL.
    final context = tester.element(find.byType(Scaffold));
    expect(Directionality.of(context), TextDirection.rtl);

    // Le thème est sombre (Dark Mode imposé).
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
