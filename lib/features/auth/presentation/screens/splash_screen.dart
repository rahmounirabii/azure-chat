import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Splash (D1-1) : logo animé sur fond saisonnier, puis routage selon la
/// **session persistée** : connecté → accueil directement ; sinon → choix
/// de langue. Le contrôle version/maintenance se branchera ici aussi.
class SplashScreen extends ConsumerStatefulWidget {
  /// Crée le splash.
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1900), () async {
      if (!mounted) return;
      // Attend le chargement de la session (Keystore) avant de router.
      final session = await ref.read(authSessionProvider.future);
      if (!mounted) return;
      context.go(
        session != null ? AppRoutes.home : AppRoutes.authLanguage,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pastille logo or + glow, animée (scale + fade + shimmer).
              Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.gold,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.goldGlow,
                    ),
                    child: const Icon(
                      Icons.mic,
                      size: 44,
                      color: Color(0xFF231A05),
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    duration: 600.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 400.ms)
                  .then()
                  .shimmer(duration: 900.ms, color: AppColors.gold400),
              const SizedBox(height: 24),
              Text(l10n.appTitle, style: AppTypography.display)
                  .animate(delay: 300.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.3, curve: Curves.easeOutCubic),
            ],
          ),
        ),
      ),
    );
  }
}
