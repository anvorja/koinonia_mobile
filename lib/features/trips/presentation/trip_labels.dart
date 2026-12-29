import '../../../core/dates/church_dates.dart';
import '../../volunteers/domain/entities/volunteering.dart';
import '../domain/entities/trip.dart';

String countPlaces(int places) => places == 1 ? '1 cupo' : '$places cupos';

String describeFree(int spots) => switch (spots) {
  0 => 'Sin cupos libres',
  1 => '1 cupo libre',
  _ => '$spots cupos libres',
};

String describeLeaving(DateTime leavesAt) =>
    'Sale: ${formatDay(leavesAt)}, ${formatTime(leavesAt)}';

/// Where this person stands, or null when the trip is only an offer for them.
String? describeTrip(Trip trip) => switch (trip) {
  Trip(ended: ServiceState.cancelled) => 'Se canceló: ${trip.endedWhy ?? ''}',
  Trip(open: false) => 'Este viaje ya terminó',
  Trip(own: true) => 'Conduces tú',
  Trip(status: SeatStatus.confirmed) =>
    'Vas en este viaje, con ${countPlaces(trip.places)}',
  Trip(status: SeatStatus.declined) => 'Esta vez no hay cupo para ti',
  Trip(status: SeatStatus.asked, receives: true) =>
    'Pediste ${countPlaces(trip.places)}. Aún no responden',
  Trip(status: SeatStatus.asked) => 'El carro ya salió y no te confirmaron',
  _ => null,
};

/// Opens a map outside. The place is the only thing that leaves, and only when
/// someone presses it.
String directionsTo(String meeting) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': '$meeting, Cali'},
).toString();
