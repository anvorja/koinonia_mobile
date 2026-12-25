import '../entities/church_event.dart';

abstract interface class EventsRepository {
  Future<List<ChurchEvent>> upcoming();
}
