import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Connexion (D1-4) : Téléphone / Google / Apple / Invité + CGU.
///
/// En maquette, Google/Apple/Invité « réussissent » après un court délai et
/// mènent à la création de profil (ou à l'accueil pour l'invité).
class LoginScreen extends ConsumerStatefulWidget {
  /// Crée l'écran de connexion.
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  var _busy = false;

  Future<void> _run(Future<void> Function() action, String route) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) context.go(route);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final auth = ref.read(authRepositoryProvider);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                // Logo.
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.gold,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.goldGlow,
                    ),
                    child: const Icon(
                      Icons.mic,
                      size: 38,
                      color: Color(0xFF231A05),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.loginWelcome,
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.loginSubtitle,
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                if (_busy)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  AzButton(
                    label: l10n.loginWithPhone,
                    icon: Icons.phone_iphone,
                    expand: true,
                    onPressed: () => context.go(AppRoutes.authPhone),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AzButton(
                    label: l10n.loginWithGoogle,
                    icon: Icons.g_mobiledata,
                    variant: AzButtonVariant.secondary,
                    expand: true,
                    onPressed: () => unawaited(
                      _run(auth.signInWithGoogle, AppRoutes.authProfile),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AzButton(
                    label: l10n.loginWithApple,
                    icon: Icons.apple,
                    variant: AzButtonVariant.secondary,
                    expand: true,
                    onPressed: () => unawaited(
                      _run(auth.signInWithApple, AppRoutes.authProfile),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AzButton(
                    label: l10n.loginAsGuest,
                    variant: AzButtonVariant.ghost,
                    expand: true,
                    onPressed: () =>
                        unawaited(_run(auth.signInAsGuest, AppRoutes.home)),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.loginTerms,
                  style: AppTypography.overline
                      .copyWith(color: AppColors.textDisabled),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
