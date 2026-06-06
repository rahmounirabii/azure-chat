import 'package:azure_chat/features/gifts/domain/gift.dart';

/// Catalogue de cadeaux — **interface** dont dépend l'UI.
///
/// `MockGiftRepository` aujourd'hui ; le backend (catalogue dynamique,
/// prix édités par l'admin) demain, sans toucher l'UI.
// ignore: one_member_abstracts — grandira (mon sac, historique d'envois).
abstract interface class GiftRepository {
  /// Catalogue complet, tous rayons confondus.
  Future<List<Gift>> fetchCatalog();
}
