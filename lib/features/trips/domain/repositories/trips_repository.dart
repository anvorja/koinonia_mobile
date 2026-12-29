import '../entities/trip.dart';

abstract interface class TripsRepository {
  Future<TripBoard> board();

  Future<void> ask(
    String id, {
    required int places,
    required String phone,
    required String message,
  });

  /// Frees the place, or takes back what was asked.
  Future<void> leave(String id);

  Future<void> publish(Destination event, TripDraft draft);

  Future<void> edit(Trip trip, TripDraft draft);

  Future<void> close(Trip trip);

  Future<void> cancel(Trip trip, String reason);

  /// Only for who drives.
  Future<List<Passenger>> people(String id);

  Future<void> answer(String id, String accountId, {required bool accepted});

  Future<void> dismiss(String id, String accountId);
}
