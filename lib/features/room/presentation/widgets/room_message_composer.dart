import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Ouvre le **composer flottant** de message du salon.
///
/// UX (cf. étude) : la barre d'action ne porte qu'un déclencheur ; la saisie
/// réelle se fait dans cette feuille flottante qui glisse au-dessus du
/// clavier. Adaptatif : pleine largeur sur mobile, **560 dp centré sur
/// tablette/iPad** (une saisie ne doit jamais s'étirer sur 10 pouces).
Future<void> showRoomMessageComposer(
  BuildContext context, {
  required ValueChanged<String> onSend,
}) {
  final screenWidth = MediaQuery.sizeOf(context).width;
  final isTablet = screenWidth >= 600;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    constraints: isTablet ? const BoxConstraints(maxWidth: 560) : null,
    builder: (context) => _Composer(onSend: onSend),
  );
}

/// Pilule flottante : champ multiligne + bouton d'envoi joaillerie.
class _Composer extends StatefulWidget {
  const _Composer({required this.onSend});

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
    widget.onSend(_controller.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      // Colle le composer au-dessus du clavier.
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
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: l10n.chatHint,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xs,
                ),
                child: _SendButton(enabled: _hasText, onTap: _send),
              ),
            ],
          ),
        )
            // Entrée animée : glisse + fond (le « flottement » demandé).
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

/// Bouton d'envoi joaillerie : or + glow quand actif, icône orientée RTL,
/// micro-échelle au press 🎞️.
class _SendButton extends StatefulWidget {
  const _SendButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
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
              // L'icône « envoyer » pointe dans le sens de lecture.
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
