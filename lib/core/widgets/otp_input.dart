import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Saisie de code OTP en cases (6 chiffres par défaut).
///
/// Un seul champ invisible pilote l'affichage : focus/clavier fiables, et
/// les cases se remplissent de gauche à droite quel que soit le sens de
/// l'interface (un code se lit toujours en chiffres latins).
class OtpInput extends StatefulWidget {
  /// Crée la saisie OTP.
  const OtpInput({
    required this.onCompleted,
    this.length = 6,
    this.hasError = false,
    super.key,
  });

  /// Appelé quand les [length] chiffres sont saisis.
  final ValueChanged<String> onCompleted;

  /// Nombre de chiffres.
  final int length;

  /// Vrai pour afficher l'état d'erreur (bordures rouges).
  final bool hasError;

  @override
  State<OtpInput> createState() => OtpInputState();
}

/// État public — permet à l'écran d'appeler [clear] après un code refusé.
class OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// Vide la saisie (après une erreur) et redonne le focus.
  void clear() {
    _controller.clear();
    _focusNode.requestFocus();
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.text;

    return Stack(
      children: [
        // Champ réel, invisible : reçoit le focus et le clavier numérique.
        Opacity(
          opacity: 0,
          child: TextField(
            key: const ValueKey('otpField'),
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: TextInputType.number,
            maxLength: widget.length,
            autofocus: true,
            onChanged: (text) {
              setState(() {});
              if (text.length == widget.length) {
                widget.onCompleted(text);
              }
            },
          ),
        ),
        // Cases visibles.
        GestureDetector(
          onTap: _focusNode.requestFocus,
          child: Directionality(
            // Les chiffres d'un code se remplissent toujours LTR.
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.bg800,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: widget.hasError
                            ? AppColors.error
                            : i == value.length
                                ? AppColors.gold500
                                : AppColors.outline,
                        width: i == value.length ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      i < value.length ? value[i] : '',
                      style: AppTypography.h2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
