import '../../../../core/network/api_client.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  const TripsRepositoryImpl(this._api);

  static const _board = '/api/v1/community/trips';

  final ApiClient _api;

  @override
  Future<TripBoard> board() async =>
      TripBoard.fromJson(await _api.get<Map<String, dynamic>>(_board));

  @override
  Future<void> ask(
    String id, {
    required int places,
    required String phone,
    required String message,
  }) => _api.post<Object?>('$_board/$id/seat', {
    'places': places,
    'phone': phone,
    'message': message,
  });

  @override
  Future<void> leave(String id) => _api.delete('$_board/$id/seat');

  @override
  Future<void> publish(Destination event, TripDraft draft) =>
      _api.post<Object?>(_board, {'eventId': event.id, ..._body(draft)});

  @override
  Future<void> edit(Trip trip, TripDraft draft) => _api.put<Object?>(
    '$_board/${trip.id}',
    {..._body(draft), 'version': trip.version},
  );

  @override
  Future<void> close(Trip trip) => _api.post<Object?>(
    '$_board/${trip.id}/closure',
    {'version': trip.version},
  );

  @override
  Future<void> cancel(Trip trip, String reason) => _api.post<Object?>(
    '$_board/${trip.id}/cancellation',
    {'reason': reason, 'version': trip.version},
  );

  @override
  Future<List<Passenger>> people(String id) async => [
    for (final item in await _api.get<List<dynamic>>('$_board/$id/people'))
      Passenger.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> answer(String id, String accountId, {required bool accepted}) =>
      _api.post<Object?>('$_board/$id/people/$accountId/answer', {
        'accepted': accepted,
      });

  @override
  Future<void> dismiss(String id, String accountId) =>
      _api.delete('$_board/$id/people/$accountId');

  static Map<String, Object?> _body(TripDraft draft) => {
    'sector': draft.sector,
    'leavesAt': draft.leavesAt,
    'seats': draft.seats,
    'note': draft.note,
    'meeting': draft.meeting,
    'car': draft.car,
    'phone': draft.phone,
    'chat': draft.chat,
  };
}
