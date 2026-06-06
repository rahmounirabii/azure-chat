import 'package:azure_chat/features/auth/domain/auth_repository.dart';

/// Implémentation **mock** de [AuthRepository] (phase maquette).
///
/// Le code OTP de démonstration est [demoCode] (`123456`) : tout autre code
/// est refusé, ce qui permet de juger visuellement l'état d'erreur.
class MockAuthRepository implements AuthRepository {
  /// Crée le repository mock.
  const MockAuthRepository();

  /// Code OTP accepté en maquette.
  static const demoCode = '123456';

  @override
  Future<void> sendOtp(String phoneNumber) =>
      Future<void>.delayed(const Duration(milliseconds: 900));

  @override
  Future<bool> verifyOtp(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return code == demoCode;
  }

  @override
  Future<void> signInWithGoogle() =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<void> signInWithApple() =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<void> signInWithFacebook() =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<void> signInAsGuest() =>
      Future<void>.delayed(const Duration(milliseconds: 300));
}
