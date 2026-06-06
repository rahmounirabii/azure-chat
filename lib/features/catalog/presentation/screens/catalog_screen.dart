import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin_provider.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/currency_chips.dart';
import 'package:azure_chat/core/widgets/global_states.dart';
import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:azure_chat/core/widgets/level_badges.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/rank_badge.dart';
import 'package:azure_chat/core/widgets/vip_badge.dart';
import 'package:azure_chat/features/auth/presentation/widgets/social_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Catalogue interne du design system (storybook) — **outil de dev**, ne fera
/// pas partie de l'app finale.
///
/// Expose tokens et composants dans tous leurs états pour la **revue
/// visuelle humaine** exigée à chaque phase. Les libellés sont en arabe
/// (l'app est AR-first, le rendu doit se juger en conditions réelles) mais
/// volontairement hors `.arb` : écran de dev uniquement.
class CatalogScreen extends ConsumerWidget {
  /// Crée le catalogue.
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = ref.watch(seasonalSkinProvider);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(AppLocalizations.of(context).catalogTitle),
                pinned: true,
                flexibleSpace: DecoratedBox(
                  decoration: BoxDecoration(gradient: skin.headerGradient),
                ),
                actions: [
                  // Bascule d'habillage saisonnier (preuve que le re-skin
                  // à chaud fonctionne).
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.md,
                    ),
                    child: AzIconButton(
                      icon: skin.name == 'ramadan'
                          ? Icons.nightlight
                          : Icons.auto_awesome,
                      color: skin.accent,
                      onPressed: () {
                        final next = skin.name == 'ramadan'
                            ? SeasonalSkin.royalNight
                            : SeasonalSkin.ramadan;
                        ref.read(seasonalSkinProvider.notifier).set(next);
                      },
                    ),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                sliver: SliverList.list(
                  children: const [
                    _SectionTitle('الألوان'),
                    _ColorsSection(),
                    _SectionTitle('التدرّجات'),
                    _GradientsSection(),
                    _SectionTitle('الخطوط'),
                    _TypographySection(),
                    _SectionTitle('الأزرار'),
                    _ButtonsSection(),
                    _SectionTitle('أزرار التواصل'),
                    _SocialButtonsSection(),
                    _SectionTitle('الشارات'),
                    _BadgesSection(),
                    _SectionTitle('العملات'),
                    _CurrencySection(),
                    _SectionTitle('الإطارات المزخرفة'),
                    _FramesSection(),
                    _SectionTitle('الصور الرمزية'),
                    _AvatarsSection(),
                    _SectionTitle('الحالات العامة'),
                    _GlobalStatesSection(),
                    SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titre de section du catalogue.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.xl,
        bottom: AppSpacing.md,
      ),
      child: Row(
        children: [
          Text(title, style: AppTypography.h2),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

/// Pastilles de la palette avec leurs noms de token.
class _ColorsSection extends StatelessWidget {
  const _ColorsSection();

  static const _entries = <(String, Color)>[
    ('bg/900', AppColors.bg900),
    ('bg/800', AppColors.bg800),
    ('surface', AppColors.surface),
    ('elevated', AppColors.surfaceElevated),
    ('gold/400', AppColors.gold400),
    ('gold/500', AppColors.gold500),
    ('gold/600', AppColors.gold600),
    ('CP', AppColors.cpMagenta),
    ('Wealth', AppColors.wealthCyan),
    ('VIP', AppColors.premiumViolet),
    ('Charm', AppColors.charmRoseGold),
    ('bronze', AppColors.tierBronze),
    ('argent', AppColors.tierSilver),
    ('or', AppColors.tierGold),
    ('diamant', AppColors.tierDiamond),
    ('success', AppColors.success),
    ('warning', AppColors.warning),
    ('error', AppColors.error),
    ('info', AppColors.info),
    ('homme', AppColors.male),
    ('femme', AppColors.female),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, color) in _entries)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.outline, width: 0.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(name, style: AppTypography.overline),
            ],
          ),
      ],
    );
  }
}

/// Échantillons des gradients récurrents.
class _GradientsSection extends StatelessWidget {
  const _GradientsSection();

  static const _entries = <(String, Gradient)>[
    ('or', AppGradients.gold),
    ('diamant', AppGradients.diamond),
    ('bronze', AppGradients.bronze),
    ('argent', AppGradients.silver),
    ('CP', AppGradients.cp),
    ('Wealth', AppGradients.wealth),
    ('VIP', AppGradients.vip),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, gradient) in _entries)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 40,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
              const SizedBox(height: 2),
              Text(name, style: AppTypography.overline),
            ],
          ),
      ],
    );
  }
}

/// L'échelle typographique sur du vrai texte arabe.
class _TypographySection extends StatelessWidget {
  const _TypographySection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('عرض Display — أهلاً وسهلاً', style: AppTypography.display),
        Text('عنوان H1 — صالونات الدردشة', style: AppTypography.h1),
        Text('عنوان H2 — الأكثر شعبية', style: AppTypography.h2),
        Text('عنوان بطاقة — صالون النجوم ⭐', style: AppTypography.title),
        Text(
          'نص عادي — مرحباً بك في أزور شات، المكان الأجمل '
          'للدردشة الصوتية مع الأصدقاء.',
          style: AppTypography.body,
        ),
        Text('نص مُشدَّد — انضم الآن!', style: AppTypography.bodyStrong),
        Text('شرح صغير — ٤٥ مستمعاً في الغرفة', style: AppTypography.caption),
        Text('تسمية علوية — جديد', style: AppTypography.overline),
      ],
    );
  }
}

/// Toutes les variantes du bouton, y compris l'état désactivé.
class _ButtonsSection extends StatelessWidget {
  const _ButtonsSection();

  @override
  Widget build(BuildContext context) {
    void noop() {}

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AzButton(label: 'اشحن الآن', icon: Icons.bolt, onPressed: noop),
        AzButton(
          label: 'متابعة',
          variant: AzButtonVariant.secondary,
          onPressed: noop,
        ),
        AzButton(
          label: 'لاحقاً',
          variant: AzButtonVariant.ghost,
          onPressed: noop,
        ),
        AzButton(
          label: 'طرد',
          variant: AzButtonVariant.danger,
          icon: Icons.gavel,
          onPressed: noop,
        ),
        const AzButton(label: 'معطَّل', onPressed: null),
        AzIconButton(icon: Icons.share, onPressed: noop),
        AzIconButton(
          icon: Icons.favorite,
          color: AppColors.cpMagenta,
          onPressed: noop,
        ),
      ],
    );
  }
}

/// Pastilles de connexion sociale (couleurs officielles des marques).
class _SocialButtonsSection extends StatelessWidget {
  const _SocialButtonsSection();

  @override
  Widget build(BuildContext context) {
    void noop() {}

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SocialCircleButton(
          provider: SocialProvider.google,
          onPressed: noop,
        ),
        const SizedBox(width: AppSpacing.xl),
        SocialCircleButton(
          provider: SocialProvider.facebook,
          onPressed: noop,
        ),
        const SizedBox(width: AppSpacing.xl),
        SocialCircleButton(
          provider: SocialProvider.apple,
          onPressed: noop,
        ),
      ],
    );
  }
}

/// Badges de rang, VIP, niveaux, genre, pays.
class _BadgesSection extends StatelessWidget {
  const _BadgesSection();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        RankBadge(rank: 1),
        RankBadge(rank: 2),
        RankBadge(rank: 3),
        VipBadge(level: 1),
        VipBadge(level: 5),
        VipBadge(level: 8),
        VipBadge(level: 12),
        WealthLevelBadge(level: 32),
        CharmLevelBadge(level: 24),
        GenderAgeChip(gender: Gender.male, age: 27),
        GenderAgeChip(gender: Gender.female, age: 23),
        CountryFlagChip(flag: '🇸🇦', label: 'SAU'),
        CountryFlagChip(flag: '🇪🇬', label: 'EGY'),
        CountryFlagChip(flag: '🇲🇦'),
      ],
    );
  }
}

/// Chips de monnaies (coins / diamants) avec formatage compact.
class _CurrencySection extends StatelessWidget {
  const _CurrencySection();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        CoinChip(amount: 980),
        CoinChip(amount: 66455),
        CoinChip(amount: 12500000),
        DiamondChip(amount: 4200),
        DiamondChip(amount: 1850000),
      ],
    );
  }
}

/// Les 4 tiers d'OrnateFrame autour de fausses couvertures de salon.
class _FramesSection extends StatelessWidget {
  const _FramesSection();

  static const _rooms = <(FrameTier, String, Gradient)>[
    (FrameTier.bronze, 'صالون الأصحاب', AppGradients.bronze),
    (FrameTier.silver, 'ليالي الطرب', AppGradients.wealth),
    (FrameTier.gold, 'قصر الملوك 👑', AppGradients.cp),
    (FrameTier.diamond, 'نجوم الخليج 💎', AppGradients.vip),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.lg,
      children: [
        for (final (tier, name, cover) in _rooms)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OrnateFrame(
                tier: tier,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(gradient: cover),
                  child: Center(
                    child: Text(
                      name,
                      style: AppTypography.title,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(tier.name, style: AppTypography.overline),
            ],
          ),
      ],
    );
  }
}

/// États globaux : bannière hors-ligne + maintenance (D12-52).
class _GlobalStatesSection extends StatelessWidget {
  const _GlobalStatesSection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        OfflineBanner(),
        SizedBox(height: AppSpacing.md),
        SizedBox(height: 220, child: MaintenanceView()),
      ],
    );
  }
}

/// Avatars : tailles, cadres par tier, présence.
class _AvatarsSection extends StatelessWidget {
  const _AvatarsSection();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.lg,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AppAvatar(initials: 'سا', size: 40),
        AppAvatar(initials: 'نو', showOnlineDot: true, isOnline: true),
        AppAvatar(initials: 'خا', showOnlineDot: true),
        AppAvatar(initials: 'مر', size: 56, frameTier: FrameTier.bronze),
        AppAvatar(initials: 'عب', size: 56, frameTier: FrameTier.silver),
        AppAvatar(
          initials: 'ري',
          size: 64,
          frameTier: FrameTier.gold,
          showOnlineDot: true,
          isOnline: true,
        ),
        AppAvatar(initials: 'هد', size: 72, frameTier: FrameTier.diamond),
      ],
    );
  }
}
