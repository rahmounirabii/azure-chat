import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/features/rankings/domain/rankings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Top 10 d'un tableau sur une portée (mock en démo, agrégats du grand
/// livre en mode API).
// ignore: specify_nonobvious_property_types — type interne de Riverpod.
final rankingBoardProvider = FutureProvider.autoDispose
    .family<List<RankingEntry>, (RankingBoard, RankingScope)>((ref, key) {
  return ref.watch(rankingsRepositoryProvider).fetchBoard(key.$1, key.$2);
});
