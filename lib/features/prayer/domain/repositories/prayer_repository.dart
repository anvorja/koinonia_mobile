import '../entities/prayer.dart';

abstract interface class PrayerRepository {
  Future<PrayerBoard> board();

  /// Puts it in the private list, or takes it out.
  Future<void> keep(String id, {required bool saved});

  /// Asks a pastor to read it again.
  Future<void> flag(String id);

  Future<void> remind({required bool wanted});

  Future<List<OwnPrayer>> own();

  /// Where this person may share one.
  Future<List<PrayerGroup>> groups();

  /// With [before] it changes that one; without it, it adds another.
  Future<void> save(PrayerDraft draft, {OwnPrayer? before});

  Future<void> renew(OwnPrayer prayer);

  Future<void> end(OwnPrayer prayer);

  Future<void> delete(String id);
}
