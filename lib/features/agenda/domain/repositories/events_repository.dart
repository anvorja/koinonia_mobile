import '../entities/church_event.dart';

abstract interface class EventsRepository {
  Future<List<ChurchEvent>> upcoming();

  Future<OwnSignUps> ownSignUps();

  Future<void> signUp(String id);

  Future<void> leave(String id);
}
