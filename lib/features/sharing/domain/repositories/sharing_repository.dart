import '../entities/sharing.dart';

typedef MedicineOffer = ({DateTime? expiresOn, bool prescription, bool fit});

abstract interface class SharingRepository {
  Future<Catalogue> catalogue();

  Future<OwnSharing> own();

  /// [medicine] is null for anything else.
  Future<void> give(String title, String details, {MedicineOffer? medicine});

  Future<void> withdrawGift(String id);

  /// Something of the list.
  Future<void> askFor(String giftId);

  /// Something that is not in the list.
  Future<void> ask(String what, {required bool medicine});

  Future<void> withdrawNeed(String id);

  Future<void> received(String needId);

  /// Offers something, or corrects [thing].
  Future<void> lend(
    String title,
    String details,
    String conditions, {
    OwnThing? thing,
  });

  Future<void> withdrawThing(String id);

  Future<void> borrow(
    String thingId,
    DateTime first,
    DateTime last,
    String message,
    String phone,
  );

  Future<void> answerLoan(String id, {required bool accepted, String? phone});

  Future<void> cancelLoan(String id);

  /// [back]: it came back. Otherwise, it was handed over.
  Future<void> confirmLoan(String id, {required bool back});

  Future<void> tellTrouble(String loanId, String text);

  Future<MedicinesToCheck> medicines();

  Future<void> approveMedicine(String id, {required bool prescription});

  Future<void> refuseMedicine(String id, String reason);

  /// For the pastors and the secretaries. Each reading is recorded.
  Future<SharingDesk> desk();

  Future<void> publishGift(OfferedGift gift);

  Future<void> returnGift(OfferedGift gift, String reason);

  Future<void> arrived(OfferedGift gift);

  Future<void> publishThing(OfferedThing thing);

  Future<void> returnThing(OfferedThing thing, String reason);

  Future<void> assign(AskedNeed need, String giftId);

  Future<void> release(AskedNeed need);

  Future<void> hand(AskedNeed need, {required bool prescriptionSeen});

  Future<void> decline(AskedNeed need, String reason);

  Future<void> review(
    LoanProblem problem,
    String outcome, {
    required bool ended,
  });
}
