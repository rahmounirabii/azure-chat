import 'package:azure_chat/features/room/domain/mini_user.dart';

/// Vivier d'utilisateurs fictifs réalistes (noms arabes) partagé par toutes
/// les sources mock. Les avatars pointent vers `i.pravatar.cc` (cache +
/// repli automatique sur les initiales hors-ligne).
abstract final class MockUsers {
  static const _names = <String>[
    'ساره',
    'نور',
    'خالد',
    'محمد',
    'ريم',
    'هدى',
    'عبدالله',
    'فاطمة',
    'يوسف',
    'ليلى',
    'عمر',
    'مريم',
    'حسن',
    'جنى',
    'طارق',
    'دانة',
    'سلمان',
    'لمى',
    'راشد',
    'شهد',
    'ماجد',
    'رهف',
    'سيف',
    'غلا',
  ];

  /// Tous les utilisateurs fictifs.
  static final List<MiniUser> all = [
    for (var i = 0; i < _names.length; i++)
      MiniUser(
        id: 'u${i + 1}',
        name: _names[i],
        initials: _names[i].substring(0, 1),
        avatarUrl: 'https://i.pravatar.cc/150?img=${(i % 70) + 1}',
      ),
  ];

  /// Sous-liste cyclique stable (pour piles d'avatars variées).
  static List<MiniUser> pick(int start, int count) => [
        for (var i = 0; i < count; i++) all[(start + i) % all.length],
      ];
}
