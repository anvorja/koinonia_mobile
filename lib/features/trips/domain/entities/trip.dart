import '../../../volunteers/domain/entities/volunteering.dart';

enum SeatStatus {
  asked('ASKED'),
  confirmed('CONFIRMED'),
  declined('DECLINED');

  const SeatStatus(this.code);

  final String code;

  static SeatStatus? of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull;
}

/// Only for who drives and who was confirmed, while the trip is open.
class InsideTrip {
  const InsideTrip({
    required this.meeting,
    required this.car,
    this.phone,
    this.chat,
  });

  factory InsideTrip.fromJson(Map<String, dynamic> json) => InsideTrip(
    meeting: json['meeting'] as String,
    car: json['car'] as String,
    phone: json['phone'] as String?,
    chat: json['chat'] as String?,
  );

  final String meeting;
  final String car;
  final String? phone;
  final String? chat;
}

class Trip {
  const Trip({
    required this.id,
    required this.event,
    required this.eventStartsAt,
    required this.sector,
    required this.leavesAt,
    required this.seats,
    required this.spots,
    required this.receives,
    required this.version,
    this.driver,
    this.note,
    this.ended,
    this.endedWhy,
    this.status,
    this.places = 1,
    this.own = false,
    this.waiting = 0,
    this.inside,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    event: json['event'] as String,
    eventStartsAt: DateTime.parse(json['eventStartsAt'] as String),
    sector: json['sector'] as String,
    leavesAt: DateTime.parse(json['leavesAt'] as String),
    seats: json['seats'] as int,
    spots: json['spots'] as int,
    receives: json['receives'] == true,
    version: json['version'] as int,
    driver: json['driver'] as String?,
    note: json['note'] as String?,
    ended: ServiceState.of(json['ended']),
    endedWhy: json['endedWhy'] as String?,
    status: SeatStatus.of(json['status']),
    places: json['places'] as int? ?? 1,
    own: json['own'] == true,
    waiting: json['waiting'] as int,
    inside: switch (json['inside']) {
      final Map<String, dynamic> inside => InsideTrip.fromJson(inside),
      _ => null,
    },
  );

  final String id;
  final String event;
  final DateTime eventStartsAt;
  final String sector;
  final DateTime leavesAt;
  final int seats;
  final int spots;
  final bool receives;
  final int version;
  final String? driver;
  final String? note;

  /// Null while it is open.
  final ServiceState? ended;
  final String? endedWhy;

  /// What this person asked for, or null.
  final SeatStatus? status;
  final int places;

  /// This person drives.
  final bool own;

  /// How many wait for an answer, only for who drives.
  final int waiting;
  final InsideTrip? inside;

  bool get open => ended == null;
}

/// An event that people can be taken to.
class Destination {
  const Destination({
    required this.id,
    required this.title,
    required this.startsAt,
  });

  factory Destination.fromJson(Map<String, dynamic> json) => Destination(
    id: json['id'] as String,
    title: json['title'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
  );

  final String id;
  final String title;
  final DateTime startsAt;
}

class TripBoard {
  const TripBoard({
    required this.trips,
    this.events = const [],
    this.driving = false,
    this.need,
  });

  factory TripBoard.fromJson(Map<String, dynamic> json) => TripBoard(
    trips: [
      for (final item in json['trips'] as List<dynamic>)
        Trip.fromJson(item as Map<String, dynamic>),
    ],
    events: [
      for (final item in json['events'] as List<dynamic>)
        Destination.fromJson(item as Map<String, dynamic>),
    ],
    driving: json['driving'] == true,
    need: VolunteerNeed.of(json['need']),
  );

  final List<Trip> trips;

  /// Where this person may take others; empty when they do not drive.
  final List<Destination> events;

  /// A pastor lets this person take others.
  final bool driving;
  final VolunteerNeed? need;
}

class TripDraft {
  const TripDraft({
    required this.sector,
    required this.leavesAt,
    required this.seats,
    required this.note,
    required this.meeting,
    required this.car,
    required this.phone,
    required this.chat,
  });

  final String sector;

  /// yyyy-MM-ddTHH:mm in the time of the church.
  final String leavesAt;
  final int seats;
  final String note;
  final String meeting;
  final String car;
  final String phone;
  final String chat;
}

class Passenger {
  const Passenger({
    required this.accountId,
    required this.name,
    required this.code,
    required this.places,
    required this.status,
    this.message,
    this.phone,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) => Passenger(
    accountId: json['accountId'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    places: json['places'] as int,
    status: SeatStatus.of(json['status']) ?? SeatStatus.asked,
    message: json['message'] as String?,
    phone: json['phone'] as String?,
  );

  final String accountId;
  final String name;
  final String code;
  final int places;
  final SeatStatus status;
  final String? message;

  /// Only once confirmed, and if the person shares it.
  final String? phone;
}
