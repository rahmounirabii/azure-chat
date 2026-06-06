import 'dart:async';
import 'dart:math' as math;

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/wallet/presentation/state/wallet_providers.dart';
import 'package:azure_chat/features/wallet/presentation/widgets/purchase_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lot d'un quartier de roue.
class _WheelPrize {
  const _WheelPrize(this.label, this.coins);

  /// Libellé affiché sur la roue.
  final String label;

  /// Gain en coins (0 = perdu).
  final int coins;
}

/// Roue de la chance (D9-46) 🎞️ — mise en coins, rotation animée,
/// **probabilités affichées** (exigence conformité).
class WheelScreen extends ConsumerStatefulWidget {
  /// Crée l'écran de la roue.
  const WheelScreen({super.key});

  @override
  ConsumerState<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends ConsumerState<WheelScreen>
    with SingleTickerProviderStateMixin {
  static const _spinCost = 100;
  static const _prizes = <_WheelPrize>[
    _WheelPrize('50', 50),
    _WheelPrize('🌹', 30),
    _WheelPrize('200', 200),
    _WheelPrize('💔', 0),
    _WheelPrize('500', 500),
    _WheelPrize('🧸', 80),
    _WheelPrize('💎', 300),
    _WheelPrize('2000', 2000),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3500),
  );
  late final Animation<double> _rotation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  final _random = math.Random();
  var _from = 0.0;
  var _to = 0.0;
  var _spinning = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    final l10n = AppLocalizations.of(context);
    if (_spinning) return;
    final ok = ref.read(coinsBalanceProvider.notifier).spend(_spinCost);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.insufficientCoins)),
      );
      return;
    }

    final target = _random.nextInt(_prizes.length);
    final segment = 2 * math.pi / _prizes.length;
    setState(() {
      _spinning = true;
      _from = _to % (2 * math.pi);
      // 5 tours complets + arrêt au centre du quartier gagnant (sous la
      // flèche, en haut).
      _to = _from + 2 * math.pi * 5 + (2 * math.pi - target * segment);
    });
    await _controller.forward(from: 0);
    if (!mounted) return;

    final prize = _prizes[target];
    setState(() => _spinning = false);
    if (prize.coins > 0) {
      ref.read(coinsBalanceProvider.notifier).add(prize.coins);
      ref.read(walletTxProvider.notifier).log(
            WalletTx(
              type: WalletTxType.reward,
              label: 'عجلة الحظ',
              amount: prize.coins,
              isCoins: true,
            ),
          );
      await showPurchaseCelebration(
        context,
        emoji: '🎡',
        title: l10n.youWon('${prize.coins} 🪙'),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('حظ أوفر! 💔')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final coins = ref.watch(coinsBalanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wheelTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: Center(
              child: Text(
                '🪙 $coins',
                style: AppTypography.bodyStrong
                    .copyWith(color: AppColors.gold400),
              ),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              // Roue + flèche.
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: AppSpacing.md,
                    ),
                    child: AnimatedBuilder(
                      animation: _rotation,
                      builder: (context, _) => Transform.rotate(
                        angle:
                            _from + (_to - _from) * _rotation.value,
                        child: CustomPaint(
                          size: const Size(300, 300),
                          painter: _WheelPainter(
                            labels: [
                              for (final p in _prizes) p.label,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Flèche fixe en haut.
                  const Icon(
                    Icons.arrow_drop_down,
                    size: 44,
                    color: AppColors.gold400,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Probabilités affichées (conformité).
              Text(
                l10n.wheelOddsNote,
                style: AppTypography.overline
                    .copyWith(color: AppColors.warning),
              ),
              const Spacer(),
              AzButton(
                label: l10n.spinLabel(_spinCost),
                expand: true,
                onPressed: _spinning ? null : () => unawaited(_spin()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Peint la roue : 8 quartiers alternés or/violet/magenta/cyan + libellés.
class _WheelPainter extends CustomPainter {
  _WheelPainter({required this.labels});

  final List<String> labels;

  static const _colors = <Color>[
    Color(0xFF8A6A1F),
    Color(0xFF5C3FA8),
    Color(0xFFB02D5C),
    Color(0xFF1F6E96),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segment = 2 * math.pi / labels.length;
    final paint = Paint();

    for (var i = 0; i < labels.length; i++) {
      // Le quartier i est centré sur l'angle i*segment, en partant du haut.
      final start = -math.pi / 2 + i * segment - segment / 2;
      paint.color = _colors[i % _colors.length];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        segment,
        true,
        paint,
      );
      // Libellé au milieu du quartier.
      final angle = -math.pi / 2 + i * segment;
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: AppTypography.bodyStrong
              .copyWith(color: AppColors.textHigh, fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final position = Offset(
        center.dx + math.cos(angle) * radius * 0.68 - textPainter.width / 2,
        center.dy + math.sin(angle) * radius * 0.68 - textPainter.height / 2,
      );
      textPainter.paint(canvas, position);
    }

    // Anneau extérieur or + moyeu.
    canvas
      ..drawCircle(
        center,
        radius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = AppColors.gold500,
      )
      ..drawCircle(center, 18, Paint()..color = AppColors.gold500)
      ..drawCircle(center, 8, Paint()..color = const Color(0xFF231A05));
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) => false;
}
