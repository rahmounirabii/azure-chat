import 'package:azure_chat/core/utils/format_compact.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Enrobe [child] dans un MaterialApp RTL minimal pour les tests de widgets.
Widget _wrap(Widget child) {
  return MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('formatCompact', () {
    test('formate unités, milliers et millions', () {
      expect(formatCompact(980), '980');
      expect(formatCompact(1250), '1.3K');
      expect(formatCompact(66455), '66K');
      expect(formatCompact(12500000), '13M');
      expect(formatCompact(1200000), '1.2M');
    });
  });

  group('RankBadge', () {
    testWidgets('affiche le numéro de rang', (tester) async {
      await tester.pumpWidget(_wrap(const RankBadge(rank: 1)));
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('VipBadge', () {
    testWidgets('affiche le palier', (tester) async {
      await tester.pumpWidget(_wrap(const VipBadge(level: 8)));
      expect(find.text('VIP8'), findsOneWidget);
    });
  });

  group('AzButton', () {
    testWidgets('déclenche onPressed au tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(AzButton(label: 'اشحن', onPressed: () => tapped = true)),
      );
      await tester.tap(find.text('اشحن'));
      expect(tapped, isTrue);
    });

    testWidgets('désactivé quand onPressed est null', (tester) async {
      await tester.pumpWidget(
        _wrap(const AzButton(label: 'معطل', onPressed: null)),
      );
      // Aucun InkWell actif : le tap ne lève pas d'erreur et rien ne change.
      await tester.tap(find.text('معطل'));
      await tester.pump();
      expect(find.text('معطل'), findsOneWidget);
    });
  });

  group('OrnateFrame', () {
    testWidgets('rend son enfant pour chaque tier', (tester) async {
      for (final tier in FrameTier.values) {
        await tester.pumpWidget(
          _wrap(OrnateFrame(tier: tier, child: const Text('غرفة'))),
        );
        expect(find.text('غرفة'), findsOneWidget, reason: 'tier=$tier');
      }
    });
  });
}
