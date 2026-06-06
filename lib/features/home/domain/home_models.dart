import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_models.freezed.dart';
part 'home_models.g.dart';

/// Type de carte de classement affichée en haut de l'accueil.
enum RankingType {
  /// Couples (CP) — magenta.
  cp,

  /// Clubs / salons — or.
  club,

  /// Richesse (Wealth) — cyan.
  wealth,
}

/// Résumé d'un classement pour la carte de l'accueil (top 3).
@freezed
abstract class RankingSummary with _$RankingSummary {
  /// Crée un résumé de classement.
  const factory RankingSummary({
    /// Type de classement.
    required RankingType type,

    /// Top 3 (ordre : 1er, 2e, 3e).
    required List<MiniUser> topUsers,
  }) = _RankingSummary;

  /// Désérialise depuis JSON.
  factory RankingSummary.fromJson(Map<String, dynamic> json) =>
      _$RankingSummaryFromJson(json);
}

/// Bannière promotionnelle du carrousel de l'accueil.
@freezed
abstract class HomeBanner with _$HomeBanner {
  /// Crée une bannière.
  const factory HomeBanner({
    /// Identifiant unique.
    required String id,

    /// Titre accrocheur (arabe).
    required String title,

    /// Emoji décoratif principal (l'illustration réelle viendra plus tard).
    required String emoji,

    /// Sous-titre optionnel.
    String? subtitle,
  }) = _HomeBanner;

  /// Désérialise depuis JSON.
  factory HomeBanner.fromJson(Map<String, dynamic> json) =>
      _$HomeBannerFromJson(json);
}
