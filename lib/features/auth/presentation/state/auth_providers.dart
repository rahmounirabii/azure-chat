import 'package:azure_chat/core/widgets/identity_chips.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Brouillon du profil en cours de création (écran « créer ton profil »).
///
/// Simple porteur d'état entre les écrans du flux d'auth — le vrai modèle
/// `User` complet arrive avec la feature profil (D6).
class ProfileDraft {
  /// Crée un brouillon.
  const ProfileDraft({
    this.nickname = '',
    this.gender = Gender.male,
    this.birthDate,
    this.countryCode = 'SA',
    this.phoneNumber = '',
  });

  /// Pseudo choisi.
  final String nickname;

  /// Genre choisi.
  final Gender gender;

  /// Date de naissance (contrôle d'âge côté backend plus tard).
  final DateTime? birthDate;

  /// Code pays (ISO).
  final String countryCode;

  /// Numéro de téléphone saisi (E.164 affichable sur l'écran OTP).
  final String phoneNumber;

  /// Copie modifiée.
  ProfileDraft copyWith({
    String? nickname,
    Gender? gender,
    DateTime? birthDate,
    String? countryCode,
    String? phoneNumber,
  }) {
    return ProfileDraft(
      nickname: nickname ?? this.nickname,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}

/// Gère le brouillon de profil du flux d'auth.
class ProfileDraftNotifier extends Notifier<ProfileDraft> {
  @override
  ProfileDraft build() => const ProfileDraft();

  /// Met à jour le brouillon.
  void update({
    String? nickname,
    Gender? gender,
    DateTime? birthDate,
    String? countryCode,
    String? phoneNumber,
  }) {
    state = state.copyWith(
      nickname: nickname,
      gender: gender,
      birthDate: birthDate,
      countryCode: countryCode,
      phoneNumber: phoneNumber,
    );
  }
}

/// Brouillon de profil du flux d'auth.
final profileDraftProvider =
    NotifierProvider<ProfileDraftNotifier, ProfileDraft>(
  ProfileDraftNotifier.new,
);
