import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Enveloppe un enfant tappable d'une micro-échelle au press 🎞️
/// (les cartes « répondent » sous le doigt, comme les boutons).
class PressableScale extends StatefulWidget {
  /// Crée l'enveloppe.
  const PressableScale({required this.child, super.key});

  /// Contenu (doit contenir son propre InkWell/GestureDetector).
  final Widget child;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: AppMotion.micro,
        curve: AppMotion.standard,
        child: widget.child,
      ),
    );
  }
}
