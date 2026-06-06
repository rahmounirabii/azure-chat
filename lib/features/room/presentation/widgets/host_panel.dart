import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/room/presentation/state/room_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ouvre le panneau de gestion hôte 🔒 (menu ⋯ du salon).
Future<void> showHostPanel(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _HostPanel(),
  );
}

/// Panneau hôte : réglages, annonce, musique, lucky bag, mute all,
/// mode micro, PK.
class _HostPanel extends ConsumerWidget {
  const _HostPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(roomSessionProvider);
    final notifier = ref.read(roomSessionProvider.notifier);
    if (session == null) return const SizedBox.shrink();

    final entries = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.settings,
        l10n.roomSettings,
        AppColors.textHigh,
        () {
          Navigator.of(context).pop();
          unawaited(showRoomSettingsSheet(context));
        }
      ),
      (
        Icons.campaign,
        l10n.announcement,
        AppColors.info,
        () {
          Navigator.of(context).pop();
          unawaited(_editAnnouncement(context, ref));
        }
      ),
      (
        Icons.music_note,
        l10n.music,
        AppColors.premiumViolet,
        () {
          Navigator.of(context).pop();
          unawaited(showMusicSheet(context));
        }
      ),
      (
        Icons.redeem,
        l10n.luckyBag,
        AppColors.cpMagenta,
        () {
          Navigator.of(context).pop();
          unawaited(showLuckyBagSheet(context));
        }
      ),
      (
        Icons.volume_off,
        l10n.muteAll,
        AppColors.warning,
        () {
          notifier.hostMuteAll();
          Navigator.of(context).pop();
        }
      ),
      (
        session.isMicModeFree ? Icons.front_hand : Icons.mic,
        session.isMicModeFree ? l10n.micModeInvite : l10n.micModeFree,
        AppColors.success,
        () {
          notifier.hostToggleMicMode();
          Navigator.of(context).pop();
        }
      ),
      (
        Icons.sports_kabaddi,
        session.pk == null ? l10n.pkStart : l10n.pkStop,
        AppColors.error,
        () {
          if (session.pk == null) {
            notifier.startPk();
          } else {
            notifier.stopPk();
          }
          Navigator.of(context).pop();
        }
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.hostPanelTitle, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.lg,
              alignment: WrapAlignment.center,
              children: [
                for (final (icon, label, color, onTap) in entries)
                  InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              color: AppColors.bg800,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox(
                              width: 52,
                              height: 52,
                              child: Icon(icon, color: color),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            label,
                            style: AppTypography.overline,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editAnnouncement(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final session = ref.read(roomSessionProvider);
    if (session == null) return;
    final controller = TextEditingController(text: session.announcement);

    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.announcement),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: AppTypography.body,
          decoration: InputDecoration(hintText: l10n.announcementLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (text != null && text.trim().isNotEmpty) {
      ref
          .read(roomSessionProvider.notifier)
          .hostUpdateSettings(announcement: text.trim());
    }
    controller.dispose();
  }
}

/// Feuille des paramètres du salon (nom, verrou, tags).
Future<void> showRoomSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _RoomSettingsSheet(),
  );
}

class _RoomSettingsSheet extends ConsumerStatefulWidget {
  const _RoomSettingsSheet();

  @override
  ConsumerState<_RoomSettingsSheet> createState() =>
      _RoomSettingsSheetState();
}

class _RoomSettingsSheetState extends ConsumerState<_RoomSettingsSheet> {
  late final TextEditingController _name;
  late bool _locked;
  late Set<String> _tags;

  static const _availableTags = ['وكالة', 'VIP', 'TAG', 'MAX', 'Week Top ⭐'];

  @override
  void initState() {
    super.initState();
    final session = ref.read(roomSessionProvider)!;
    _name = TextEditingController(text: session.room.name);
    _locked = session.room.isLocked;
    _tags = session.room.tags.toSet();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(l10n.roomSettings, style: AppTypography.h2),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.roomNameLabel, style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              TextField(controller: _name, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                value: _locked,
                onChanged: (v) => setState(() => _locked = v),
                title: Text(l10n.lockRoomLabel, style: AppTypography.body),
                contentPadding: EdgeInsets.zero,
                activeTrackColor: AppColors.gold500,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.tagsLabel, style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final tag in _availableTags)
                    FilterChip(
                      label: Text(tag),
                      selected: _tags.contains(tag),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _tags.add(tag);
                        } else {
                          _tags.remove(tag);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AzButton(
                label: l10n.save,
                expand: true,
                onPressed: () {
                  if (_name.text.trim().isEmpty) return;
                  ref.read(roomSessionProvider.notifier).hostUpdateSettings(
                        name: _name.text.trim(),
                        isLocked: _locked,
                        tags: _tags.toList(),
                      );
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Feuille musique de fond (maquette : liste fixe de pistes).
Future<void> showMusicSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _MusicSheet(),
  );
}

class _MusicSheet extends ConsumerWidget {
  const _MusicSheet();

  static const _tracks = <String>[
    'ليالي الأنس',
    'عود وسمر',
    'إيقاع خليجي',
    'سهرة طرب',
    'همسات الليل',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.watch(roomSessionProvider.select((s) => s?.currentTrack));
    final notifier = ref.read(roomSessionProvider.notifier);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Text(l10n.music, style: AppTypography.h2),
          ),
          for (final track in _tracks)
            ListTile(
              leading: Icon(
                current == track ? Icons.graphic_eq : Icons.music_note,
                color: current == track
                    ? AppColors.gold400
                    : AppColors.textMedium,
              ),
              title: Text(track, style: AppTypography.body),
              trailing: current == track
                  ? Text(
                      l10n.nowPlaying,
                      style: AppTypography.overline
                          .copyWith(color: AppColors.gold400),
                    )
                  : null,
              onTap: () {
                notifier.setTrack(track);
                Navigator.of(context).pop();
              },
            ),
          if (current != null)
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: AzButton(
                label: l10n.stopMusic,
                variant: AzButtonVariant.ghost,
                onPressed: () {
                  notifier.stopMusic();
                  Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Feuille d'envoi de sac de la chance.
Future<void> showLuckyBagSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    builder: (context) => const _LuckyBagSheet(),
  );
}

class _LuckyBagSheet extends ConsumerStatefulWidget {
  const _LuckyBagSheet();

  @override
  ConsumerState<_LuckyBagSheet> createState() => _LuckyBagSheetState();
}

class _LuckyBagSheetState extends ConsumerState<_LuckyBagSheet> {
  var _amount = 1000;
  var _claims = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧧', style: TextStyle(fontSize: 44)),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.luckyBag, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.lg),
            _OptionRow(
              label: l10n.luckyBagAmount,
              options: const [500, 1000, 5000],
              selected: _amount,
              onSelect: (v) => setState(() => _amount = v),
            ),
            const SizedBox(height: AppSpacing.md),
            _OptionRow(
              label: l10n.luckyBagClaims,
              options: const [5, 10, 20],
              selected: _claims,
              onSelect: (v) => setState(() => _claims = v),
            ),
            const SizedBox(height: AppSpacing.lg),
            AzButton(
              label: l10n.dropBag,
              expand: true,
              onPressed: () {
                ref.read(roomSessionProvider.notifier).dropLuckyBag(
                      totalCoins: _amount,
                      claims: _claims,
                    );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Rangée d'options numériques en pilules.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final List<int> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.body)),
        for (final option in options) ...[
          ChoiceChip(
            label: Text('$option'),
            selected: option == selected,
            labelStyle: AppTypography.overline.copyWith(
              color: option == selected
                  ? const Color(0xFF231A05)
                  : AppColors.textHigh,
            ),
            onSelected: (_) => onSelect(option),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ],
    );
  }
}
