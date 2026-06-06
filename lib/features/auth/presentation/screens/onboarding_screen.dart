import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/ornate_frame.dart';
import 'package:azure_chat/core/widgets/sound_wave_bars.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

/// Onboarding immersif (D1-3) — narration en 3 actes :
/// **vivre** (salon live) → **briller** (cadeaux) → **jouer** (mini-jeux).
///
/// Direction artistique :
/// - le fond **morphe en continu** pendant le swipe (violet → magenta → cyan) ;
/// - chaque slide est une **mini-scène animée** composée des vrais
///   composants du design system (pas d'illustrations plates) ;
/// - **parallaxe** : scène et textes glissent à des vitesses différentes ;
/// - haptique au changement de page, CTA pulsant « ابدأ الآن » en finale.
class OnboardingScreen extends StatefulWidget {
  /// Crée l'onboarding.
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _index = 0;

  static const _pageCount = 3;

  /// Fond par acte — assombri pour laisser briller scènes et textes.
  static const _backgrounds = <List<Color>>[
    [Color(0xFF2A1B5E), Color(0xFF0B1026)], // acte 1 : violet nuit
    [Color(0xFF4A1230), Color(0xFF0B1026)], // acte 2 : magenta profond
    [Color(0xFF0E3A4A), Color(0xFF0B1026)], // acte 3 : cyan profond
  ];

  /// Position de scroll continue (0..2) pour le morphing et la parallaxe.
  double get _page =>
      _controller.hasClients ? (_controller.page ?? 0) : _index.toDouble();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  LinearGradient _morphedBackground() {
    final page = _page.clamp(0.0, (_pageCount - 1).toDouble());
    final from = _backgrounds[page.floor()];
    final to = _backgrounds[page.ceil()];
    final t = page - page.floor();
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(from[0], to[0], t)!,
        Color.lerp(from[1], to[1], t)!,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLast = _index == _pageCount - 1;

    final slides = <_SlideData>[
      _SlideData(
        tag: l10n.onboarding1Tag,
        title: l10n.onboarding1Title,
        subtitle: l10n.onboarding1Subtitle,
        accent: AppColors.premiumViolet,
        scene: const _LiveRoomScene(),
        particles: const ['🎙️', '💬', '👋', '✨'],
      ),
      _SlideData(
        tag: l10n.onboarding2Tag,
        title: l10n.onboarding2Title,
        subtitle: l10n.onboarding2Subtitle,
        accent: AppColors.cpMagenta,
        scene: const _GiftScene(),
        particles: const ['❤️', '🪙', '💎', '✨'],
      ),
      _SlideData(
        tag: l10n.onboarding3Tag,
        title: l10n.onboarding3Title,
        subtitle: l10n.onboarding3Subtitle,
        accent: AppColors.wealthCyan,
        scene: const _GamesScene(),
        particles: const ['🎲', '🏆', '⭐', '✨'],
      ),
    ];

    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => DecoratedBox(
          decoration: BoxDecoration(gradient: _morphedBackground()),
          child: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                    child: AzButton(
                      label: l10n.skip,
                      variant: AzButtonVariant.ghost,
                      onPressed: () => context.go(AppRoutes.authLogin),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (i) {
                      // Micro-feel : retour haptique au swipe.
                      unawaited(HapticFeedback.lightImpact());
                      setState(() => _index = i);
                    },
                    itemCount: slides.length,
                    itemBuilder: (context, i) => _SlidePage(
                      data: slides[i],
                      // Décalage -1..1 du slide vs viewport (parallaxe).
                      offset: (_page - i).clamp(-1.0, 1.0),
                    ),
                  ),
                ),
                // Points de progression.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsetsDirectional.symmetric(
                          horizontal: 3,
                        ),
                        width: i == _index ? 22 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          gradient: i == _index ? AppGradients.gold : null,
                          color: i == _index ? null : AppColors.textDisabled,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                  child: _Cta(
                    label: isLast ? l10n.startNow : l10n.continueLabel,
                    pulsing: isLast,
                    onPressed: () {
                      if (isLast) {
                        context.go(AppRoutes.authLogin);
                      } else {
                        unawaited(
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Données d'un slide.
class _SlideData {
  const _SlideData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.scene,
    required this.particles,
  });

  final String tag;
  final String title;
  final String subtitle;
  final Color accent;
  final Widget scene;
  final List<String> particles;
}

/// Un slide : particules en fond, scène centrale, textes — chacun avec sa
/// propre vitesse de parallaxe.
class _SlidePage extends StatelessWidget {
  const _SlidePage({required this.data, required this.offset});

  final _SlideData data;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Particules : couche la plus lente (loin). Positioned.fill doit
        // rester enfant direct du Stack ; la parallaxe s'applique dedans.
        Positioned.fill(
          child: IgnorePointer(
            child: Transform.translate(
              offset: Offset(offset * 30, 0),
              child: _ParticlesLayer(emojis: data.particles),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            // La scène absorbe la hauteur restante (≈ 240 px de textes),
            // bornée pour rester belle du petit au grand écran.
            final sceneHeight = (constraints.maxHeight - 240).clamp(
              120.0,
              270.0,
            );
            return Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xl,
              ),
              child: Column(
                children: [
                  const Spacer(),
                  // Scène : vitesse moyenne.
                  Transform.translate(
                    offset: Offset(offset * 60, 0),
                    child: SizedBox(height: sceneHeight, child: data.scene),
                  ),
                  const Spacer(),
                  // Textes : couche rapide (proche).
                  Transform.translate(
                    offset: Offset(offset * 90, 0),
                    child: Column(
                      children: [
                        // Tag pilule accentuée.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: data.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: data.accent.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            child: Text(
                              data.tag,
                              style: AppTypography.overline.copyWith(
                                color: AppColors.textHigh,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          data.title,
                          style: AppTypography.display,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          data.subtitle,
                          style: AppTypography.body.copyWith(
                            color: AppColors.textMedium,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// CTA principal, avec pulsation de lueur sur le dernier slide.
class _Cta extends StatelessWidget {
  const _Cta({
    required this.label,
    required this.pulsing,
    required this.onPressed,
  });

  final String label;
  final bool pulsing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final button = AzButton(label: label, expand: true, onPressed: onPressed);
    if (!pulsing) return button;
    return button
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 1, end: 1.03, duration: 700.ms)
        .boxShadow(
          begin: const BoxShadow(
            color: Color(0x40E6B450),
            blurRadius: 12,
            spreadRadius: 1,
          ),
          end: const BoxShadow(
            color: Color(0x8CE6B450),
            blurRadius: 28,
            spreadRadius: 3,
          ),
          duration: 700.ms,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        );
  }
}

/// Emoji flottant en boucle (dérive verticale + fondu), position fractionnelle.
class _FloatingEmoji extends StatelessWidget {
  const _FloatingEmoji(
    this.emoji, {
    required this.dx,
    required this.dy,
    this.size = 22,
    this.delayMs = 0,
  });

  final String emoji;

  /// Position fractionnelle (0..1) dans la couche.
  final double dx;

  /// Position fractionnelle (0..1) dans la couche.
  final double dy;

  final double size;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: FractionalOffset(dx, dy),
      child: Text(emoji, style: TextStyle(fontSize: size))
          .animate(
            onPlay: (c) => c.repeat(reverse: true),
            delay: delayMs.ms,
          )
          .moveY(begin: 0, end: -18, duration: 2200.ms, curve: Curves.easeInOut)
          .fade(begin: 0.35, end: 0.9, duration: 2200.ms),
    );
  }
}

/// Couche de particules thématiques d'un slide.
class _ParticlesLayer extends StatelessWidget {
  const _ParticlesLayer({required this.emojis});

  final List<String> emojis;

  @override
  Widget build(BuildContext context) {
    // Positions fixes choisies à la main (équilibre visuel, déterministe),
    // confinées aux 2/3 supérieurs : la zone des titres reste lisible.
    const spots = <(double, double, double, int)>[
      (0.08, 0.12, 24, 0),
      (0.92, 0.18, 18, 400),
      (0.15, 0.55, 16, 800),
      (0.88, 0.5, 26, 200),
      (0.04, 0.38, 18, 600),
      (0.96, 0.62, 16, 1000),
      (0.5, 0.06, 16, 300),
      (0.3, 0.62, 20, 900),
    ];

    // NB : le parent (_SlidePage) fournit Positioned.fill + IgnorePointer.
    return Stack(
      children: [
        for (var i = 0; i < spots.length; i++)
          _FloatingEmoji(
            emojis[i % emojis.length],
            dx: spots[i].$1,
            dy: spots[i].$2,
            size: spots[i].$3,
            delayMs: spots[i].$4,
          ),
      ],
    );
  }
}

/// Acte 1 — un salon audio vivant : micro central avec ondes radar,
/// sièges-avatars autour dont certains « parlent », bulles de chat.
class _LiveRoomScene extends StatelessWidget {
  const _LiveRoomScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ondes radar pulsantes derrière le micro.
        for (final delay in [0, 600, 1200])
          Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold400, width: 1.5),
                ),
              )
              .animate(
                onPlay: (c) => c.repeat(),
                delay: delay.ms,
              )
              .scaleXY(begin: 1, end: 2.1, duration: 1800.ms)
              .fadeOut(duration: 1800.ms, curve: Curves.easeOut),
        // Micro central or.
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            gradient: AppGradients.gold,
            shape: BoxShape.circle,
            boxShadow: AppShadows.goldGlow,
          ),
          child: const Icon(Icons.mic, size: 42, color: Color(0xFF231A05)),
        ),
        // Sièges autour (positions manuelles équilibrées).
        const Align(
          alignment: FractionalOffset(0.16, 0.18),
          child: _Seat(initials: 'نو', speaking: true, tier: FrameTier.gold),
        ),
        const Align(
          alignment: FractionalOffset(0.84, 0.14),
          child: _Seat(initials: 'سا'),
        ),
        const Align(
          alignment: FractionalOffset(0.06, 0.7),
          child: _Seat(initials: 'خا'),
        ),
        const Align(
          alignment: FractionalOffset(0.94, 0.66),
          child: _Seat(
            initials: 'ري',
            speaking: true,
            tier: FrameTier.diamond,
          ),
        ),
        // Bulles de chat flottantes.
        Align(
          alignment: const FractionalOffset(0.26, 0.95),
          child: const _ChatBubble('أهلاً وسهلاً 👋')
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 4, end: -6, duration: 1900.ms),
        ),
        Align(
          alignment: const FractionalOffset(0.78, 0.9),
          child: const _ChatBubble('🔥🔥🔥')
              .animate(
                onPlay: (c) => c.repeat(reverse: true),
                delay: 500.ms,
              )
              .moveY(begin: 2, end: -8, duration: 2100.ms),
        ),
      ],
    );
  }
}

/// Siège d'avatar de la scène 1 (avec onde sous les parleurs).
class _Seat extends StatelessWidget {
  const _Seat({required this.initials, this.speaking = false, this.tier});

  final String initials;
  final bool speaking;
  final FrameTier? tier;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppAvatar(
          initials: initials,
          size: 46,
          frameTier: tier,
          showOnlineDot: true,
          isOnline: true,
        ),
        const SizedBox(height: 4),
        if (speaking)
          const SoundWaveBars(size: 10)
        else
          const SizedBox(height: 10),
      ],
    );
  }
}

/// Bulle de chat de la scène 1.
class _ChatBubble extends StatelessWidget {
  const _ChatBubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(text, style: AppTypography.caption),
      ),
    );
  }
}

/// Acte 2 — le cadeau qui « claque » : écrin diamant, halo tournant,
/// badge combo ×99 qui pope, gemmes en orbite.
class _GiftScene extends StatelessWidget {
  const _GiftScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo conique tournant (rayons de lumière).
        Container(
          width: 210,
          height: 210,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                Color(0x00FF3D77),
                Color(0x33FF3D77),
                Color(0x00FF3D77),
                Color(0x33E6B450),
                Color(0x00FF3D77),
              ],
            ),
          ),
        ).animate(onPlay: (c) => c.repeat()).rotate(duration: 6000.ms),
        // Écrin diamant + cadeau.
        OrnateFrame.circle(
          tier: FrameTier.diamond,
          borderWidth: 3,
          child: Container(
            width: 130,
            height: 130,
            color: AppColors.surfaceElevated,
            child: Center(
              child: const Text('🎁', style: TextStyle(fontSize: 64))
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(
                    begin: 0.95,
                    end: 1.1,
                    duration: 900.ms,
                    curve: Curves.easeInOut,
                  ),
            ),
          ),
        ),
        // Badge combo ×99 qui pope en boucle.
        Align(
          alignment: const FractionalOffset(0.8, 0.16),
          child:
              DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppGradients.cp,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        '×99',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textHigh,
                        ),
                      ),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(
                    begin: 0.85,
                    end: 1.15,
                    duration: 600.ms,
                    curve: Curves.easeOutBack,
                  ),
        ),
        // Gemmes en orbite.
        Align(
          alignment: const FractionalOffset(0.12, 0.3),
          child: const Text('💎', style: TextStyle(fontSize: 26))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -12, duration: 1600.ms),
        ),
        Align(
          alignment: const FractionalOffset(0.18, 0.85),
          child: const Text('🪙', style: TextStyle(fontSize: 22))
              .animate(
                onPlay: (c) => c.repeat(reverse: true),
                delay: 400.ms,
              )
              .moveY(begin: 0, end: -10, duration: 1400.ms),
        ),
      ],
    );
  }
}

/// Acte 3 — le jeu : dé qui rebondit, pions colorés, trophée étoilé.
class _GamesScene extends StatelessWidget {
  const _GamesScene();

  static const _tokens = <Color>[
    AppColors.error,
    AppColors.success,
    AppColors.warning,
    AppColors.wealthCyan,
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Plateau stylisé.
        Container(
          width: 190,
          height: 190,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.outline),
            boxShadow: AppShadows.card,
          ),
        ),
        // Dé qui rebondit avec rotation.
        const Text('🎲', style: TextStyle(fontSize: 72))
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: 10, end: -22, duration: 700.ms, curve: Curves.easeOut)
            .rotate(begin: -0.06, end: 0.06, duration: 700.ms),
        // Pions aux quatre coins du plateau.
        for (var i = 0; i < _tokens.length; i++)
          Align(
            alignment: [
              const FractionalOffset(0.26, 0.22),
              const FractionalOffset(0.74, 0.22),
              const FractionalOffset(0.26, 0.78),
              const FractionalOffset(0.74, 0.78),
            ][i],
            child:
                Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _tokens[i],
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.textHigh, width: 2),
                        boxShadow: AppShadows.card,
                      ),
                    )
                    .animate(
                      onPlay: (c) => c.repeat(reverse: true),
                      delay: (i * 200).ms,
                    )
                    .moveY(begin: 0, end: -8, duration: 900.ms),
          ),
        // Trophée.
        Align(
          alignment: const FractionalOffset(0.92, 0.1),
          child: const Text('🏆', style: TextStyle(fontSize: 34))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.92, end: 1.08, duration: 1100.ms)
              .shimmer(duration: 1800.ms, color: AppColors.gold400),
        ),
      ],
    );
  }
}
