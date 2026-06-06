import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jour courant du cycle de check-in (mock : 4ᵉ jour, index 3).
const checkInTodayIndex = 3;

/// Récompenses des 7 jours du cycle (coins ; le 7ᵉ est le jackpot).
const checkInRewards = <int>[50, 80, 100, 150, 200, 300, 1000];

/// Jours déjà réclamés du cycle de check-in (mock : J1..J3 faits).
class CheckInNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => {0, 1, 2};

  /// Réclame le jour du jour. Renvoie la récompense (0 si déjà fait).
  int claimToday() {
    if (state.contains(checkInTodayIndex)) return 0;
    state = {...state, checkInTodayIndex};
    return checkInRewards[checkInTodayIndex];
  }
}

/// Check-in quotidien.
final checkInProvider = NotifierProvider<CheckInNotifier, Set<int>>(
  CheckInNotifier.new,
);

/// Quête (quotidienne ou hebdomadaire).
class Quest {
  /// Crée une quête.
  const Quest({
    required this.id,
    required this.emoji,
    required this.title,
    required this.progress,
    required this.goal,
    required this.rewardCoins,
    required this.isDaily,
    this.claimed = false,
  });

  /// Identifiant.
  final String id;

  /// Emoji illustratif.
  final String emoji;

  /// Intitulé (arabe).
  final String title;

  /// Avancement actuel.
  final int progress;

  /// Objectif.
  final int goal;

  /// Récompense en coins.
  final int rewardCoins;

  /// Quotidienne (vrai) ou hebdomadaire (faux).
  final bool isDaily;

  /// Déjà réclamée.
  final bool claimed;

  /// Réclamable (objectif atteint, pas encore prise).
  bool get claimable => progress >= goal && !claimed;

  /// Copie réclamée.
  Quest asClaimed() => Quest(
        id: id,
        emoji: emoji,
        title: title,
        progress: progress,
        goal: goal,
        rewardCoins: rewardCoins,
        isDaily: isDaily,
        claimed: true,
      );
}

/// Quêtes mock (certaines complètes → réclamables).
class QuestsNotifier extends Notifier<List<Quest>> {
  @override
  List<Quest> build() => const [
        Quest(
          id: 'q1',
          emoji: '🎙️',
          title: 'ادخل غرفة صوتية',
          progress: 1,
          goal: 1,
          rewardCoins: 50,
          isDaily: true,
        ),
        Quest(
          id: 'q2',
          emoji: '🎁',
          title: 'أرسل 3 هدايا',
          progress: 1,
          goal: 3,
          rewardCoins: 100,
          isDaily: true,
        ),
        Quest(
          id: 'q3',
          emoji: '💬',
          title: 'أرسل 10 رسائل في الغرف',
          progress: 10,
          goal: 10,
          rewardCoins: 80,
          isDaily: true,
        ),
        Quest(
          id: 'q4',
          emoji: '🕐',
          title: 'اقضِ 60 دقيقة في الغرف هذا الأسبوع',
          progress: 42,
          goal: 60,
          rewardCoins: 500,
          isDaily: false,
        ),
        Quest(
          id: 'q5',
          emoji: '💞',
          title: 'اكسب 5 متابعين جدد',
          progress: 5,
          goal: 5,
          rewardCoins: 300,
          isDaily: false,
        ),
      ];

  /// Réclame [questId]. Renvoie la récompense (0 si non réclamable).
  int claim(String questId) {
    final quest = state.firstWhere((q) => q.id == questId);
    if (!quest.claimable) return 0;
    state = [
      for (final q in state)
        if (q.id == questId) q.asClaimed() else q,
    ];
    return quest.rewardCoins;
  }
}

/// Quêtes.
final questsProvider = NotifierProvider<QuestsNotifier, List<Quest>>(
  QuestsNotifier.new,
);
