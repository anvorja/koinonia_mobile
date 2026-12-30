import '../entities/home_offer.dart';

abstract interface class HomesRepository {
  Future<OwnHome> own();

  /// Without [before] it is a new one.
  Future<void> offer(HomeTerms terms, HomeOffer? before);

  Future<void> pause(HomeOffer offer, {required bool stop});

  /// It is erased.
  Future<void> withdraw();

  Future<HomeDesk> desk();

  Future<void> approve(OfferedHome home);

  /// Who offers it reads [reason].
  Future<void> giveBack(OfferedHome home, String reason);
}
