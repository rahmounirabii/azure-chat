import 'package:azure_chat/features/home/domain/home_models.dart';
import 'package:azure_chat/mock/mock_users.dart';

/// Contenu éditorial fictif de l'accueil (bannières + podiums).
abstract final class MockHomeContent {
  /// Bannières du carrousel promotionnel.
  static const banners = <HomeBanner>[
    HomeBanner(
      id: 'b1',
      title: 'استلم ايدي مميز خاص بك',
      subtitle: 'أرقام ذهبية لفترة محدودة',
      emoji: '🆔',
    ),
    HomeBanner(
      id: 'b2',
      title: 'حدث الموسم الكبير',
      subtitle: 'جوائز يومية وهدايا حصرية',
      emoji: '🎁',
    ),
    HomeBanner(
      id: 'b3',
      title: 'اشحن واربح ×٢',
      subtitle: 'ضاعف عملاتك في أول شحنة',
      emoji: '🪙',
    ),
  ];

  /// Top 3 des trois classements (CP / Club / Wealth).
  static final rankingSummaries = <RankingSummary>[
    RankingSummary(type: RankingType.cp, topUsers: MockUsers.pick(0, 3)),
    RankingSummary(type: RankingType.club, topUsers: MockUsers.pick(5, 3)),
    RankingSummary(type: RankingType.wealth, topUsers: MockUsers.pick(10, 3)),
  ];
}
