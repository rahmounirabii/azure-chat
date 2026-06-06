import 'dart:async';

import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Onboarding (D1-3) : 3 slides illustrées de la proposition de valeur,
/// avec « تخطي » (skip) permanent.
class OnboardingScreen extends StatefulWidget {
  /// Crée l'onboarding.
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    final slides = <(String, String, String, Gradient)>[
      (
        l10n.onboarding1Title,
        l10n.onboarding1Subtitle,
        '🎙️',
        AppGradients.vip,
      ),
      (l10n.onboarding2Title, l10n.onboarding2Subtitle, '🎁', AppGradients.cp),
      (
        l10n.onboarding3Title,
        l10n.onboarding3Subtitle,
        '🎲',
        AppGradients.wealth,
      ),
    ];

    final isLast = _index == slides.length - 1;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Column(
            children: [
              // Skip en haut côté fin.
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
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: slides.length,
                  itemBuilder: (context, i) {
                    final (title, subtitle, emoji, gradient) = slides[i];
                    return Padding(
                      padding:
                          const EdgeInsetsDirectional.all(AppSpacing.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Illustration provisoire : médaillon gradient +
                          // emoji (les vraies illustrations en Phase 3).
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              gradient: gradient,
                              shape: BoxShape.circle,
                              boxShadow: AppShadows.card,
                            ),
                            child: Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 72),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          Text(
                            title,
                            style: AppTypography.h1,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            subtitle,
                            style: AppTypography.body
                                .copyWith(color: AppColors.textMedium),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Points de pagination.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsetsDirectional.symmetric(
                        horizontal: 3,
                      ),
                      width: i == _index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.gold400
                            : AppColors.textDisabled,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                child: AzButton(
                  label: l10n.continueLabel,
                  expand: true,
                  onPressed: () {
                    if (isLast) {
                      context.go(AppRoutes.authLogin);
                    } else {
                      unawaited(
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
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
    );
  }
}
