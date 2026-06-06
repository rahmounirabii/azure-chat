import 'dart:io';

import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_theme.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/currency_chips.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Charge la police Cairo bundlée pour des goldens fidèles au rendu réel
/// (sans cela, flutter_test rend la police de test « Ahem »).
Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final weight in const ['400', '600', '700', '800']) {
    final bytes = File('assets/fonts/Cairo-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// Planche de composants figée par golden test : badges, cadres, boutons,
/// chips, avatars — toute dérive visuelle involontaire casse le test.
void main() {
  setUpAll(_loadFonts);

  testWidgets('planche des composants du design system', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 760));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        debugShowCheckedModeBanner: false,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.bg900,
            body: Padding(
              padding: EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      RankBadge(rank: 1),
                      RankBadge(rank: 2),
                      RankBadge(rank: 3),
                      VipBadge(level: 1),
                      VipBadge(level: 8),
                      WealthLevelBadge(level: 32),
                      CharmLevelBadge(level: 24),
                      GenderAgeChip(gender: Gender.male, age: 27),
                      GenderAgeChip(gender: Gender.female, age: 23),
                      CoinChip(amount: 66455),
                      DiamondChip(amount: 1850000),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.lg,
                    children: [
                      _FramedSwatch(tier: FrameTier.bronze),
                      _FramedSwatch(tier: FrameTier.silver),
                      _FramedSwatch(tier: FrameTier.gold),
                      _FramedSwatch(tier: FrameTier.diamond),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.lg,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppAvatar(initials: 'نو', size: 56),
                      AppAvatar(
                        initials: 'ري',
                        size: 56,
                        frameTier: FrameTier.gold,
                        showOnlineDot: true,
                        isOnline: true,
                      ),
                      AppAvatar(
                        initials: 'هد',
                        size: 56,
                        frameTier: FrameTier.diamond,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AzButton(label: 'اشحن الآن', onPressed: _noop),
                  SizedBox(height: AppSpacing.sm),
                  AzButton(
                    label: 'متابعة',
                    variant: AzButtonVariant.secondary,
                    onPressed: _noop,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  AzButton(label: 'معطَّل', onPressed: null),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/components_sheet.png'),
    );
  });
}

void _noop() {}

/// Échantillon encadré pour les 4 tiers d'OrnateFrame.
class _FramedSwatch extends StatelessWidget {
  const _FramedSwatch({required this.tier});

  final FrameTier tier;

  @override
  Widget build(BuildContext context) {
    return OrnateFrame(
      tier: tier,
      child: Container(
        width: 64,
        height: 64,
        color: AppColors.surface,
      ),
    );
  }
}
