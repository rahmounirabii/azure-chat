import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/localization/locale_provider.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin_provider.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_session_provider.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:azure_chat/features/safety/presentation/state/teen_mode_provider.dart';
import 'package:azure_chat/mock/mock_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Paramètres (D12-51) : compte, confidentialité, notifications, langue,
/// thème saisonnier, mode jeune, aide, déconnexion, suppression.
class SettingsScreen extends ConsumerStatefulWidget {
  /// Crée l'écran des paramètres.
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  var _invisible = false;
  var _notifRooms = true;
  var _notifMessages = true;
  var _notifEvents = false;
  var _whoCanMessage = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final locale = ref.watch(localeProvider);
    final currentSkin = ref.watch(seasonalSkinProvider);

    final whoOptions = [l10n.everyone, l10n.friendsOnly, l10n.nobody];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            // ─── Compte & sécurité ───
            _Section(title: l10n.settingsAccount),
            _Tile(
              icon: Icons.link,
              label: l10n.settingsLinkedAccounts,
              trailing: 'Google',
              onTap: () {},
            ),
            _Tile(
              icon: Icons.phone_iphone,
              label: l10n.settingsPhone,
              trailing: '+966 5• ••• ••78',
              onTap: () {},
            ),

            // ─── Confidentialité ───
            _Section(title: l10n.settingsPrivacy),
            _Tile(
              icon: Icons.chat_bubble_outline,
              label: l10n.settingsWhoCanMessage,
              trailing: whoOptions[_whoCanMessage],
              onTap: () => unawaited(_pickWhoCanMessage(whoOptions)),
            ),
            _Tile(
              icon: Icons.block,
              label: l10n.settingsBlockList,
              onTap: () =>
                  unawaited(context.push(AppRoutes.blockList)),
            ),
            _SwitchTile(
              icon: Icons.visibility_off,
              label: l10n.settingsInvisible,
              value: _invisible,
              onChanged: (v) => setState(() => _invisible = v),
            ),

            // ─── Notifications ───
            _Section(title: l10n.settingsNotifications),
            _SwitchTile(
              icon: Icons.mic,
              label: l10n.notifRooms,
              value: _notifRooms,
              onChanged: (v) => setState(() => _notifRooms = v),
            ),
            _SwitchTile(
              icon: Icons.chat,
              label: l10n.notifMessages,
              value: _notifMessages,
              onChanged: (v) => setState(() => _notifMessages = v),
            ),
            _SwitchTile(
              icon: Icons.celebration,
              label: l10n.notifEvents,
              value: _notifEvents,
              onChanged: (v) => setState(() => _notifEvents = v),
            ),

            // ─── Apparence & langue ───
            _Section(title: l10n.settingsLanguage),
            _Tile(
              icon: Icons.language,
              label: l10n.settingsLanguage,
              trailing: locale.languageCode == 'ar' ? 'العربية' : 'English',
              onTap: () => unawaited(_pickLanguage()),
            ),
            _Tile(
              icon: Icons.auto_awesome,
              label: l10n.settingsSeasonalTheme,
              trailing: currentSkin.name == 'ramadan'
                  ? l10n.themeRamadan
                  : l10n.themeRoyal,
              onTap: () => unawaited(_pickTheme()),
            ),
            _SwitchTile(
              icon: Icons.family_restroom,
              label: l10n.settingsTeenMode,
              // Mode mineurs réel (9.4) : bloque recharge, boutique et
              // envoi de cadeaux tant qu'il est actif.
              value: ref.watch(teenModeProvider),
              onChanged: (v) =>
                  ref.read(teenModeProvider.notifier).set(v),
            ),

            // ─── Aide ───
            _Section(title: l10n.settingsHelp),
            _Tile(
              icon: Icons.help_outline,
              label: l10n.settingsHelp,
              onTap: () => _toast(l10n.comingSoon),
            ),
            _Tile(
              icon: Icons.bug_report,
              label: l10n.settingsReportProblem,
              onTap: () => _toast(l10n.reportedToast),
            ),
            _Tile(
              icon: Icons.info_outline,
              label: l10n.settingsAbout,
              trailing: 'v0.1.0',
              onTap: () {},
            ),

            const SizedBox(height: AppSpacing.lg),
            AzButton(
              label: l10n.logout,
              variant: AzButtonVariant.secondary,
              expand: true,
              onPressed: () => unawaited(
                _confirmAndGo(
                  l10n.logoutConfirm,
                  AppRoutes.authLogin,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AzButton(
              label: l10n.deleteAccount,
              variant: AzButtonVariant.danger,
              expand: true,
              onPressed: () => unawaited(
                _confirmAndGo(
                  l10n.deleteAccountConfirm,
                  AppRoutes.splash,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickWhoCanMessage(List<String> options) async {
    final picked = await _pickFromList(options, _whoCanMessage);
    if (picked != null) setState(() => _whoCanMessage = picked);
  }

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.read(localeProvider).languageCode == 'ar' ? 0 : 1;
    final picked = await _pickFromList(
      [l10n.languageArabic, l10n.languageEnglish],
      current,
    );
    if (picked == 0) {
      ref.read(localeProvider.notifier).setArabic();
    } else if (picked == 1) {
      ref.read(localeProvider.notifier).setEnglish();
    }
  }

  Future<void> _pickTheme() async {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.read(seasonalSkinProvider).name == 'ramadan' ? 1 : 0;
    final picked = await _pickFromList(
      [l10n.themeRoyal, l10n.themeRamadan],
      current,
    );
    if (picked == 0) {
      ref.read(seasonalSkinProvider.notifier).set(SeasonalSkin.royalNight);
    } else if (picked == 1) {
      ref.read(seasonalSkinProvider.notifier).set(SeasonalSkin.ramadan);
    }
  }

  Future<int?> _pickFromList(List<String> options, int current) {
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < options.length; i++)
              ListTile(
                title: Text(options[i], style: AppTypography.body),
                trailing: i == current
                    ? const Icon(
                        Icons.check_circle,
                        color: AppColors.gold500,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(i),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndGo(String message, String route) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message, style: AppTypography.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      // Déconnexion réelle : efface la session persistée.
      await ref.read(authSessionProvider.notifier).signOut();
      if (!mounted) return;
      context.go(route);
    }
  }
}

/// Titre de section.
class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        title,
        style:
            AppTypography.overline.copyWith(color: AppColors.gold400),
      ),
    );
  }
}

/// Ligne de réglage.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, size: 20, color: AppColors.textMedium),
          title: Text(label, style: AppTypography.body),
          trailing: trailing != null
              ? Text(
                  trailing!,
                  style: AppTypography.caption
                      .copyWith(color: AppColors.textMedium),
                )
              : null,
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}

/// Ligne avec interrupteur.
class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SwitchListTile(
          secondary: Icon(icon, size: 20, color: AppColors.textMedium),
          title: Text(label, style: AppTypography.body),
          value: value,
          onChanged: onChanged,
          dense: true,
          activeTrackColor: AppColors.gold500,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}

/// Liste de blocage (D12) : déblocage en un tap. En mode API, la liste
/// vient du **serveur** (Phase 9.1) ; en démo, vitrine mock.
class BlockListScreen extends ConsumerStatefulWidget {
  /// Crée la liste de blocage.
  const BlockListScreen({super.key});

  @override
  ConsumerState<BlockListScreen> createState() => _BlockListScreenState();
}

class _BlockListScreenState extends ConsumerState<BlockListScreen> {
  late List<MiniUser> _blocked = [...MockUsers.pick(9, 3)];

  @override
  void initState() {
    super.initState();
    final safety = ref.read(safetyApiProvider);
    if (safety != null) {
      // Mode API : la vérité serveur remplace la vitrine mock.
      unawaited(
        safety.blocks().then((ids) {
          if (!mounted) return;
          setState(() {
            _blocked = [
              for (final id in ids)
                MockUsers.all.firstWhere(
                  (u) => u.id == id,
                  orElse: () => MiniUser(
                    id: id,
                    name: id,
                    initials: id.isEmpty ? '؟' : id.substring(0, 1),
                  ),
                ),
            ];
          });
        }),
      );
    }
  }

  void _unblock(int index) {
    final user = _blocked[index];
    final safety = ref.read(safetyApiProvider);
    if (safety != null) unawaited(safety.unblock(user.id));
    setState(() => _blocked.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsBlockList)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: _blocked.isEmpty
            ? EmptyStateView(
                icon: Icons.block,
                title: l10n.blockListEmpty,
              )
            : ListView.separated(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                itemCount: _blocked.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: ListTile(
                    leading: AppAvatar(
                      initials: _blocked[i].initials,
                      imageUrl: _blocked[i].avatarUrl,
                      size: 42,
                    ),
                    title: Text(
                      _blocked[i].name,
                      style: AppTypography.bodyStrong,
                    ),
                    trailing: AzButton(
                      label: l10n.unblock,
                      dense: true,
                      variant: AzButtonVariant.secondary,
                      onPressed: () => _unblock(i),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
