import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/az_button.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_providers.dart';
import 'package:azure_chat/features/auth/presentation/widgets/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Saisie du téléphone (D1-5) : indicatif pays (bottom sheet) + numéro,
/// validation locale puis envoi (mock) du code.
class PhoneScreen extends ConsumerStatefulWidget {
  /// Crée l'écran de saisie du téléphone.
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController();
  Country _country = countries.first;
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) {
      setState(() => _error = l10n.phoneInvalid);
      return;
    }
    setState(() {
      _error = null;
      _sending = true;
    });
    final phone = '${_country.dialCode}$digits';
    try {
      await ref.read(authRepositoryProvider).sendOtp(phone);
      ref.read(profileDraftProvider.notifier).update(
            phoneNumber: phone,
            countryCode: _country.code,
          );
      if (mounted) context.go(AppRoutes.authOtp);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;

    return Scaffold(
      appBar: AppBar(),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.phoneTitle, style: AppTypography.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.phoneSubtitle, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    // Sélecteur d'indicatif.
                    InkWell(
                      onTap: () async {
                        final picked = await showCountryPicker(context);
                        if (picked != null) {
                          setState(() => _country = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        height: 52,
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bg800,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _country.flag,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              _country.dialCode,
                              style: AppTypography.bodyStrong,
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Numéro.
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        autofocus: true,
                        style: AppTypography.title,
                        decoration: InputDecoration(
                          hintText: l10n.phoneHint,
                          errorText: _error,
                        ),
                        onSubmitted: (_) => unawaited(_send()),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                AzButton(
                  label: l10n.sendCode,
                  expand: true,
                  onPressed: _sending ? null : () => unawaited(_send()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
