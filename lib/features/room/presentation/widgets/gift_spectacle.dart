import 'dart:async';
import 'dart:math';

import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// « الانفجار السماوي » — la **signature visuelle** des cadeaux
/// d'Azure Chat (docs/GIFTS_SYSTEM.md §6) : or dominant, accent **azur**
/// (la marque), magenta CP en pointe. Tout est proportionné à la valeur :
///
/// | Palier | Prix | Mise en scène |
/// |---|---|---|
/// | 0 | < 100 | pop scintillant (gerbe courte, 10 étincelles) |
/// | 1 | 100-999 | trajectoire vers la scène + onde de choc + 22 étincelles |
/// | 2 | ≥ 1000 | rideau sombre, soleil d'or tournant, 3 ondes de choc,
/// |   |        | double gerbe (36), pluie d'emojis, sortie au zoom |
///
/// 100 % code (CustomPainter + flutter_animate) : c'est le **fallback
/// définitif** sous les assets Rive/Lottie à venir (8.4e) — le modèle ne
/// change pas, seule la couche visuelle s'enrichira.
class GiftSpectacle extends StatefulWidget {
  /// Crée le spectacle pour [event].
  const GiftSpectacle({required this.event, super.key});

  /// Événement de cadeau à mettre en scène.
  final GiftEvent event;

  @override
  State<GiftSpectacle> createState() => _GiftSpectacleState();
}

class _GiftSpectacleState extends State<GiftSpectacle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  GiftEvent get _event => widget.event;

  int get _tier => switch (_event.priceCoins) {
        >= 1000 => 2,
        >= 100 => 1,
        _ => 0,
      };

  Duration get _duration => Duration(
        milliseconds: switch (_tier) { 2 => 3400, 1 => 2000, _ => 1300 },
      );

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void didUpdateWidget(GiftSpectacle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.event.id != _event.id) _play();
  }

  void _play() {
    // Le « poids » du cadeau se sent dans la main.
    if (_tier == 2) {
      Feel.heavy();
    } else if (_tier == 1) {
      Feel.success();
    }
    _controller.duration = _duration;
    unawaited(_controller.forward(from: 0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return LayoutBuilder(
            builder: (context, constraints) => Stack(
              alignment: Alignment.center,
              children: [
                // ─── Rideau sombre (luxe) : la salle s'efface ───
                if (_tier == 2)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: 0.5 *
                            _window(t, 0, .10) *
                            (1 - _window(t, .82, 1)),
                      ),
                    ),
                  ),
                // ─── Soleil d'or tournant (luxe) ───
                if (_tier == 2)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SunburstPainter(progress: t),
                    ),
                  ),
                // ─── Ondes de choc ───
                if (_tier >= 1)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShockwavePainter(
                        progress: t,
                        rings: _tier == 2 ? 3 : 2,
                      ),
                    ),
                  ),
                // ─── Gerbe d'étincelles (or + azur + magenta) ───
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BurstPainter(
                      progress: t,
                      seed: _event.id,
                      count: switch (_tier) { 2 => 36, 1 => 22, _ => 10 },
                      secondWave: _tier == 2,
                    ),
                  ),
                ),
                // ─── Pluie d'emojis (luxe) ───
                if (_tier == 2)
                  ..._rain(constraints.maxWidth, constraints.maxHeight),
                // ─── Le cadeau : trajectoire → impact → sortie ───
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _emoji(t),
                    const SizedBox(height: AppSpacing.sm),
                    if (_event.comboCount > 1) _comboPill(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// L'emoji du cadeau : il **monte vers la scène** (paliers 1-2), tape
  /// (easeOutBack), vit, puis sort au zoom-fondu.
  Widget _emoji(double t) {
    final size = switch (_tier) { 2 => 150.0, 1 => 110.0, _ => 84.0 };
    final entry = Curves.easeOutBack.transform(_window(t, 0, .20));
    final travel = _tier >= 1
        ? (1 - Curves.easeOutCubic.transform(_window(t, 0, .22))) * 240
        : 0.0;
    final exit = _window(t, .86, 1);
    return Transform.translate(
      offset: Offset(0, travel),
      child: Opacity(
        opacity: 1 - exit,
        child: Transform.scale(
          scale: entry * (1 + exit * .7),
          child: Text(_event.emoji, style: TextStyle(fontSize: size)),
        ),
      ),
    );
  }

  /// Pilule de combo ×N — elle **chauffe** avec la rafale :
  /// magenta CP → or (×5) → braise magenta-or (×10, le jackpot visuel).
  Widget _comboPill() {
    final combo = _event.comboCount;
    final gradient = switch (combo) {
      >= 10 => const LinearGradient(
          colors: [AppColors.cpMagenta, AppColors.gold400],
        ),
      >= 5 => const LinearGradient(
          colors: [AppColors.gold600, AppColors.gold400],
        ),
      _ => const LinearGradient(
          colors: [AppColors.cpMagenta, AppColors.premiumViolet],
        ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: combo >= 5 ? AppShadows.goldGlow : null,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          '×$combo',
          style: AppTypography.h1.copyWith(color: AppColors.textHigh),
        ),
      ),
    )
        .animate(key: ValueKey('combo-$combo'))
        .scale(
          begin: const Offset(0.4, 0.4),
          curve: Curves.elasticOut,
          duration: 500.ms,
        )
        .shimmer(delay: 200.ms, duration: 600.ms);
  }

  /// Pluie d'emojis du cadeau (luxe) — densité liée à la quantité.
  List<Widget> _rain(double width, double height) {
    final drops = min(4 + _event.qty, 12);
    final random = Random(_event.id);
    return [
      for (var i = 0; i < drops; i++)
        Positioned(
          top: -60,
          left: width * (0.06 + random.nextDouble() * 0.88),
          child: Text(
            _event.emoji,
            style: TextStyle(fontSize: 22 + random.nextInt(14).toDouble()),
          )
              .animate(key: ValueKey('rain-${_event.id}-$i'))
              .fadeIn(delay: (250 + i * 130).ms, duration: 150.ms)
              .moveY(
                delay: (250 + i * 130).ms,
                begin: 0,
                end: height * (0.55 + random.nextDouble() * 0.35),
                duration: 1700.ms,
                curve: Curves.easeIn,
              )
              .fadeOut(delay: (1500 + i * 130).ms, duration: 380.ms),
        ),
    ];
  }
}

/// Fenêtre temporelle normalisée : 0 avant [a], 1 après [b].
double _window(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0, 1);

/// Gerbe d'étincelles radiale — la matière de l'explosion : disques et
/// éclats 4 branches, palette **or / azur / magenta** (la marque),
/// gravité légère, déterministe par cadeau (même spectacle pour tous).
class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.seed,
    required this.count,
    required this.secondWave,
  });

  final double progress;
  final int seed;
  final int count;
  final bool secondWave;

  static const List<Color> _palette = [
    AppColors.gold400,
    AppColors.gold500,
    AppColors.gold400,
    AppColors.wealthCyan, // l'accent azur — Azure Chat.
    AppColors.cpMagenta,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);
    final maxRadius = size.shortestSide * .46;
    _wave(canvas, center, maxRadius, _window(progress, .06, .78), seed);
    if (secondWave) {
      _wave(
        canvas,
        center,
        maxRadius * .8,
        _window(progress, .30, .95),
        seed + 1,
      );
    }
  }

  void _wave(
    Canvas canvas,
    Offset center,
    double maxRadius,
    double t,
    int waveSeed,
  ) {
    if (t <= 0 || t >= 1) return;
    final random = Random(waveSeed);
    final eased = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < count; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = .35 + random.nextDouble() * .65;
      final radius = 2.5 + random.nextDouble() * 5.5;
      final color = _palette[random.nextInt(_palette.length)];
      final sparkle = random.nextDouble() > .55;
      final gravity = 70 * t * t;
      final position = center +
          Offset(cos(angle), sin(angle)) * (eased * maxRadius * speed) +
          Offset(0, gravity);
      final paint = Paint()
        ..color = color.withValues(alpha: (1 - t).clamp(0, 1));
      if (sparkle) {
        // Éclat 4 branches : deux traits croisés qui tournent.
        final length = radius * 2.6 * (1 - t * .5);
        final spin = t * 3 + i;
        for (final tilt in [spin, spin + pi / 2]) {
          canvas.drawLine(
            position - Offset(cos(tilt), sin(tilt)) * length,
            position + Offset(cos(tilt), sin(tilt)) * length,
            paint..strokeWidth = 1.8,
          );
        }
      } else {
        canvas.drawCircle(position, radius * (1 - t * .4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Ondes de choc : anneaux d'or qui s'évasent depuis l'impact.
class _ShockwavePainter extends CustomPainter {
  _ShockwavePainter({required this.progress, required this.rings});

  final double progress;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);
    for (var i = 0; i < rings; i++) {
      final t = _window(progress, .04 + i * .09, .6 + i * .12);
      if (t <= 0 || t >= 1) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * (1 - t) + .5
        ..color = AppColors.gold400.withValues(alpha: (1 - t) * .75);
      canvas.drawCircle(center, t * size.shortestSide * .52, paint);
    }
  }

  @override
  bool shouldRepaint(_ShockwavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Soleil d'or : 12 rayons en rotation lente derrière le cadeau (luxe) —
/// l'iconographie « trône » des salons opulents.
class _SunburstPainter extends CustomPainter {
  _SunburstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final visibility =
        _window(progress, .04, .22) * (1 - _window(progress, .72, .95));
    if (visibility <= 0) return;
    final center = Offset(size.width / 2, size.height / 2 - 40);
    final length = size.shortestSide * .62;
    final paint = Paint()
      ..color = AppColors.gold500.withValues(alpha: .14 * visibility);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(progress * pi * .5);
    for (var i = 0; i < 12; i++) {
      canvas
        ..rotate(pi / 6)
        ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(length * .12, -length)
            ..lineTo(-length * .12, -length)
            ..close(),
          paint,
        );
    }
    canvas
      ..restore()
      // Halo radial au cœur de l'impact.
      ..drawCircle(
        center,
        size.shortestSide * .30,
        Paint()
          ..shader = RadialGradient(
            colors: [
              AppColors.gold400.withValues(alpha: .30 * visibility),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: center,
              radius: size.shortestSide * .30,
            ),
          ),
      );
  }

  @override
  bool shouldRepaint(_SunburstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
