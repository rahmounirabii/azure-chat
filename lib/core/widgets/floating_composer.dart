import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// **Composer flottant** du design system 🎞️ — LE pattern de saisie de
/// texte de l'app (salon, chat privé, commentaires) :
///
/// - glisse au-dessus du clavier (slide + fade), autofocus, multiligne ;
/// - **adaptatif** : pleine largeur mobile, **560 dp centré ≥ 600 dp**
///   (une saisie ne s'étire jamais sur une tablette) ;
/// - bouton d'envoi joaillerie : or + glow seulement quand il y a du
///   texte, icône orientée selon le sens de lecture, micro-échelle.
///
/// Usage : `showFloatingComposer(context, hint: …, onSend: …)`.
Future<void> showFloatingComposer(
  BuildContext context, {
  required String hint,
  required ValueChanged<String> onSend,
}) {
  final isTablet = MediaQuery.sizeOf(context).width >= 600;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    constraints: isTablet ? const BoxConstraints(maxWidth: 560) : null,
    builder: (context) => _Composer(hint: hint, onSend: onSend),
  );
}

/// Pilule **déclencheur** assortie (la saisie réelle se fait dans le
/// composer flottant — jamais dans une barre figée).
class ComposerTrigger extends StatelessWidget {
  /// Crée le déclencheur.
  const ComposerTrigger({
    required this.hint,
    required this.onTap,
    super.key,
  });

  /// Texte d'invite affiché.
  final String hint;

  /// Ouvre le composer.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Feel.select();
        onTap();
      },
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 40,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.bg800,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.outline, width: 0.5),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            hint,
            style:
                AppTypography.caption.copyWith(color: AppColors.textDisabled),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer({required this.hint, required this.onSend});

  final String hint;
  final ValueChanged<String> onSend;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _controller = TextEditingController();

  bool get _hasText => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasText) return;
    Feel.success();
    widget.onSend(_controller.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Container(
          margin: const EdgeInsetsDirectional.all(AppSpacing.md),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.outline, width: 0.5),
            boxShadow: AppShadows.elevated,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 4,
                  style: AppTypography.body,
                  // Champ multiligne : la touche clavier fait (et
                  // AFFICHE) un retour à la ligne — l'envoi, c'est le
                  // bouton or, sans ambiguïté (retour UX client).
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: (_) => setState(() {}),
                  // Pas d'onSubmitted : la touche clavier ne fait que
                  // le retour à la ligne, l'envoi passe par le bouton.
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding:
                    const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
                child: ComposerSendButton(enabled: _hasText, onTap: _send),
              ),
            ],
          ),
        )
            .animate()
            .slideY(
              begin: 0.4,
              end: 0,
              duration: 280.ms,
              curve: Curves.easeOutCubic,
            )
            .fadeIn(duration: 220.ms),
      ),
    );
  }
}

/// Bouton d'envoi joaillerie (or + glow quand actif, flip RTL, press-scale).
class ComposerSendButton extends StatefulWidget {
  /// Crée le bouton.
  const ComposerSendButton({
    required this.enabled,
    required this.onTap,
    super.key,
  });

  /// Actif (du texte est saisi).
  final bool enabled;

  /// Envoi.
  final VoidCallback onTap;

  @override
  State<ComposerSendButton> createState() => _ComposerSendButtonState();
}

class _ComposerSendButtonState extends State<ComposerSendButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedScale(
      scale: _pressed ? 0.88 : 1,
      duration: AppMotion.micro,
      curve: AppMotion.standard,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: widget.enabled ? AppGradients.gold : null,
          color: widget.enabled ? null : AppColors.bg800,
          shape: BoxShape.circle,
          boxShadow: widget.enabled ? AppShadows.goldGlow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.enabled ? widget.onTap : null,
            customBorder: const CircleBorder(),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Center(
              child: Transform.flip(
                flipX: isRtl,
                child: Icon(
                  Icons.send_rounded,
                  size: 20,
                  color: widget.enabled
                      ? const Color(0xFF231A05)
                      : AppColors.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
