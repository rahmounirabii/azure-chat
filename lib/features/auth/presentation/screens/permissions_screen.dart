import 'dart:async';
import 'dart:io';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/auth/data/remote_auth_repository.dart';
import 'package:azure_chat/features/auth/domain/auth_session.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

/// Priming des permissions (D1-8) : on **explique** micro et notifications
/// AVANT la demande système (meilleur taux d'acceptation, exigence stores).
///
/// Fin du flux d'auth : la **session est persistée ici** (les prochains
/// lancements iront droit à l'accueil). La vraie demande système se
/// branchera ici (permission_handler) plus tard.
class PermissionsScreen extends ConsumerWidget {
  /// Crée l'écran de priming.
  const PermissionsScreen({super.key});

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref, {
    bool requestPermissions = false,
  }) async {
    // Vraies demandes système (le priming vient d'expliquer pourquoi).
    // Mobile uniquement : pas de plugin en test (hôte Linux) ni sur web.
    if (requestPermissions &&
        !kIsWeb &&
        (Platform.isAndroid || Platform.isIOS)) {
      try {
        await [Permission.microphone, Permission.notification].request();
      } on Exception {
        // Refus/échec de plateforme : on continue sans bloquer le flux.
      }
    }
    final remote = ref.read(authRepositoryProvider);
    // En réel : persiste les jetons OIDC obtenus ; en mock : session locale.
    final session = remote is RemoteAuthRepository
        ? (remote.lastSession ?? const AuthSession(provider: 'mock'))
        : const AuthSession(provider: 'mock');
    await ref.read(authSessionProvider.notifier).signIn(session);
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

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
                Text(
                  l10n.permissionsTitle,
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.permissionsSubtitle,
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                _PermissionCard(
                  icon: Icons.mic,
                  gradient: AppGradients.gold,
                  title: l10n.permissionMicTitle,
                  subtitle: l10n.permissionMicSubtitle,
                ),
                const SizedBox(height: AppSpacing.md),
                _PermissionCard(
                  icon: Icons.notifications,
                  gradient: AppGradients.vip,
                  title: l10n.permissionNotifTitle,
                  subtitle: l10n.permissionNotifSubtitle,
                ),
                const Spacer(),
                AzButton(
                  label: l10n.allowAndContinue,
                  expand: true,
                  onPressed: () => unawaited(
                    _finish(context, ref, requestPermissions: true),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AzButton(
                  label: l10n.later,
                  variant: AzButtonVariant.ghost,
                  expand: true,
                  onPressed: () => unawaited(_finish(context, ref)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte explicative d'une permission.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Gradient gradient;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: const Color(0xFF231A05)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.title),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
