import '../entities/sharing.dart';
import '../entities/store.dart';

/// What someone counted at the church.
typedef Arrival = ({
  Supply supply,
  DateTime? expiresOn,
  bool prescription,
  bool fit,
});

abstract interface class StoreRepository {
  /// Anyone may read it, even without an account.
  Future<List<Wanted>> wanted();

  Future<void> saveWanted(Category category, Level level, String note);

  Future<List<OwnOffer>> ownOffers();

  /// [fit]: of a medicine, closed, in its box and without special care.
  Future<void> bring(Supply supply, {required bool fit});

  Future<void> withdraw(String offerId);

  Future<StoreAccess> access();

  Future<Store> store();

  /// [offerId] is null when nobody said they would bring it.
  Future<void> receive(Arrival arrival, {String? offerId});

  Future<void> refuse(String offerId, String reason);

  /// [quantity] is what is left on the shelf.
  Future<void> count(Lot lot, int quantity, String reason);

  /// [quantity] is what is thrown away.
  Future<void> discard(Lot lot, int quantity, String reason);

  Future<void> approve(String lotId, {required bool prescription});

  Future<void> reject(String lotId, String reason);

  Future<List<Movement>> movements(String lotId);

  Future<List<Delivery>> deliveries();

  Future<void> deliverToInstitution(
    String institution,
    String recipient,
    String role,
    List<Wish> wishes,
  );

  Future<void> deliverWithin(String purpose, List<Wish> wishes);

  /// Each reading is recorded.
  Future<List<Handover>> handovers();

  Future<void> hand(Handover handover, {required bool prescriptionSeen});

  /// Sets something apart for one person.
  Future<void> prepare(AskedNeed need, List<Wish> wishes);

  Future<List<Kit>> kits();

  /// [kit] is null for a new one.
  Future<void> saveKit(
    Kit? kit, {
    required String name,
    required int families,
    required List<Supply> supplies,
  });

  Future<void> deleteKit(String kitId);

  /// What is missing goes to the public list, without amounts.
  Future<void> askForKit(String kitId);

  /// What to take from the inventory. Nothing leaves yet.
  Future<List<Wish>> pickKit(String kitId, int families);
}
