import 'dart:async';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/app/router.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/widgets/otp_input.dart';
import 'package:azure_chat/features/auth/presentation/state/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Vérification OTP (D1-6) : 6 cases, minuteur de renvoi, état d'erreur.
///
/// Maquette : le code accepté est `123456` (indiqué à l'écran), tout autre
/// code montre l'état d'erreur.
class OtpScreen extends ConsumerStatefulWidget {
  /// Crée l'écran OTP.
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpKey = GlobalKey<OtpInputState>();
  Timer? _ticker;
  var _secondsLeft = 60;
  var _verifying = false;
  var _hasError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsLeft = 60;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsLeft -= 1;
        if (_secondsLeft <= 0) timer.cancel();
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    setState(() {
      _verifying = true;
      _hasError = false;
    });
    final ok = await ref.read(authRepositoryProvider).verifyOtp(code);
    if (!mounted) return;
    if (ok) {
      context.go(AppRoutes.authProfile);
    } else {
      setState(() {
        _verifying = false;
        _hasError = true;
      });
      _otpKey.currentState?.clear();
    }
  }

  Future<void> _resend() async {
    final draft = ref.read(profileDraftProvider);
    setState(_startTimer);
    await ref.read(authRepositoryProvider).sendOtp(draft.phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    final draft = ref.watch(profileDraftProvider);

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
                Text(l10n.otpTitle, style: AppTypography.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.otpSubtitle(draft.phoneNumber),
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.xl),
                OtpInput(
                  key: _otpKey,
                  hasError: _hasError,
                  onCompleted: (code) => unawaited(_verify(code)),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_hasError)
                  Text(
                    l10n.otpWrong,
                    style: AppTypography.caption
                        .copyWith(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                if (_verifying) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Center(child: CircularProgressIndicator()),
                ],
                const SizedBox(height: AppSpacing.lg),
                // Indication maquette (sera retirée au câblage réel).
                Text(
                  l10n.otpHintMock,
                  style: AppTypography.overline
                      .copyWith(color: AppColors.textDisabled),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                Center(
                  child: _secondsLeft > 0
                      ? Text(
                          l10n.otpResendIn(_secondsLeft),
                          style: AppTypography.caption,
                        )
                      : TextButton(
                          onPressed: () => unawaited(_resend()),
                          child: Text(
                            l10n.otpResend,
                            style: AppTypography.bodyStrong
                                .copyWith(color: AppColors.gold400),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
