import 'dart:async';

import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/agency/data/agency_api.dart';
import 'package:flutter/material.dart';

/// Panneau de **retrait des diamants** (Phase 10) : statut hôte, barème
/// serveur, demande, et historique avec statuts. Les montants sont
/// toujours ceux du serveur — l'app ne calcule rien.
Future<void> showWithdrawSheet(
  BuildContext context, {
  required AgencyApi api,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceElevated,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.82,
    ),
    builder: (context) => _WithdrawSheet(api: api),
  );
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet({required this.api});

  final AgencyApi api;

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  final _amount = TextEditingController();
  HostStatus? _status;
  List<Withdrawal> _requests = const [];
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final status = await widget.api.me();
    final requests =
        status.isHost ? await widget.api.myWithdrawals() : <Withdrawal>[];
    if (!mounted) return;
    setState(() {
      _status = status;
      _requests = requests;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final diamonds = int.tryParse(_amount.text.trim()) ?? 0;
    setState(() => _busy = true);
    final error = await widget.api.requestWithdrawal(diamonds);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error == null) {
      Feel.success();
      _amount.clear();
      await _load();
      if (!mounted) return;
      // Message important → fermeture par CLIC uniquement (règle UX
      // client du 06/06/2026, jamais d'auto-fermeture).
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          content: Text(l10n.withdrawSuccess, style: AppTypography.body),
          actions: [
            AzButton(
              label: l10n.doneLabel,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
      return;
    }
    final message = switch (error) {
      'kyc' => l10n.withdrawKycNeeded,
      'min' => l10n.withdrawErrorMin,
      'balance' => l10n.withdrawErrorBalance,
      _ => l10n.withdrawNote,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = _status;

    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.lg,
          end: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom:
              MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: status == null
            ? const Padding(
                padding: EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  Text(l10n.withdrawTitle, style: AppTypography.h2),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Pas hôte : comment ça marche ───
                  if (!status.isHost)
                    Text(l10n.withdrawNote, style: AppTypography.body)
                  else ...[
                    // ─── Mon agence + solde ───
                    Row(
                      children: [
                        Text(
                          status.agencyBadge ?? '🏷️',
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          status.agencyName ?? '',
                          style: AppTypography.bodyStrong,
                        ),
                        const Spacer(),
                        Text('💎 ${status.diamonds}',
                            style: AppTypography.title),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.withdrawRateLabel(
                        (status.usdCentsPer1000 / 100)
                            .toStringAsFixed(2),
                      ),
                      style: AppTypography.caption,
                    ),
                    Text(
                      l10n.withdrawMinLabel(status.minDiamonds),
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ─── KYC manquant ───
                    if (!status.kycVerified)
                      Text(
                        l10n.withdrawKycNeeded,
                        style: AppTypography.body
                            .copyWith(color: AppColors.warning),
                      )
                    else ...[
                      TextField(
                        controller: _amount,
                        keyboardType: TextInputType.number,
                        style: AppTypography.body,
                        decoration: InputDecoration(
                          hintText: l10n.withdrawAmountHint,
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.lg),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AzButton(
                        label: l10n.withdrawSubmit,
                        expand: true,
                        onPressed: _busy ? null : () => unawaited(_submit()),
                      ),
                    ],

                    // ─── Historique ───
                    if (_requests.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xl),
                      Text(l10n.withdrawMyRequests,
                          style: AppTypography.bodyStrong),
                      const SizedBox(height: AppSpacing.sm),
                      for (final request in _requests)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: _WithdrawalTile(request: request),
                        ),
                    ],
                  ],
                ],
              ),
      ),
    );
  }
}

/// Ligne d'une demande : montant, équivalent USD, statut coloré.
class _WithdrawalTile extends StatelessWidget {
  const _WithdrawalTile({required this.request});

  final Withdrawal request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (request.status) {
      'approved' => (l10n.withdrawStatusApproved, AppColors.info),
      'paid' => (l10n.withdrawStatusPaid, AppColors.success),
      'rejected' => (l10n.withdrawStatusRejected, AppColors.error),
      _ => (l10n.withdrawStatusPending, AppColors.warning),
    };
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          children: [
            Text('💎 ${request.diamonds}', style: AppTypography.bodyStrong),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '≈ \$${(request.amountUsdCents / 100).toStringAsFixed(2)}',
              style: AppTypography.caption,
            ),
            const Spacer(),
            Text(label,
                style: AppTypography.caption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
