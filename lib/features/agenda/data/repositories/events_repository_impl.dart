import '../../../../core/network/api_client.dart';
import '../../domain/entities/church_event.dart';
import '../../domain/repositories/events_repository.dart';

class EventsRepositoryImpl implements EventsRepository {
  const EventsRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<ChurchEvent>> upcoming() async {
    final items = await _api.get<List<dynamic>>(
      '/api/v1/events?cancelled=true',
    );
    return [
      for (final item in items)
        ChurchEvent.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<OwnSignUps> ownSignUps() async => OwnSignUps.fromJson(
    await _api.get<Map<String, dynamic>>('/api/v1/events/sign-ups'),
  );

  @override
  Future<void> signUp(String id) =>
      _api.put<Object?>('/api/v1/events/$id/sign-up', const {});

  @override
  Future<void> leave(String id) => _api.delete('/api/v1/events/$id/sign-up');
}
