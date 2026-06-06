import 'dart:math' as math;

import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Barres d'onde sonore animées 🎞️ — l'indicateur « ça parle ici » des
/// cartes de salon et des sièges (exigence explicite du cahier des charges).
///
/// Mock : l'animation est pseudo-aléatoire (sinusoïdes déphasées) ; en phase
/// audio réelle, l'amplitude suivra le volume du SDK.
class SoundWaveBars extends StatefulWidget {
  /// Crée l'indicateur d'onde.
  const SoundWaveBars({
    this.color = AppColors.gold400,
    this.size = 14,
    this.barCount = 4,
    super.key,
  });

  /// Couleur des barres.
  final Color color;

  /// Hauteur totale du widget (la largeur s'en déduit).
  final double size;

  /// Nombre de barres.
  final int barCount;

  @override
  State<SoundWaveBars> createState() => _SoundWaveBarsState();
}

class _SoundWaveBarsState extends State<SoundWaveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.size * 0.9 * widget.barCount / 2, widget.size),
          painter: _WavePainter(
            progress: _controller.value,
            color: widget.color,
            barCount: widget.barCount,
          ),
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.progress,
    required this.color,
    required this.barCount,
  });

  final double progress;
  final Color color;
  final int barCount;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width / (barCount * 2)
      ..strokeCap = StrokeCap.round;

    final gap = size.width / (barCount - 1);
    for (var i = 0; i < barCount; i++) {
      // Chaque barre suit une sinusoïde déphasée : effet d'égaliseur vivant.
      final phase = progress * 2 * math.pi + i * 1.7;
      final amplitude = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase));
      final barHeight = size.height * amplitude;
      final x = i * gap;
      canvas.drawLine(
        Offset(x, (size.height - barHeight) / 2 + barHeight),
        Offset(x, (size.height - barHeight) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
