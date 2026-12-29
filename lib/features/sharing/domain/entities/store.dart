import '../../../../core/dates/church_dates.dart';

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final each in json! as List<dynamic>) read(each as Map<String, dynamic>),
];

DateTime? _day(Object? json) =>
    json == null ? null : DateTime.parse(json as String);

DateTime _moment(Object? json) => toChurchTime(DateTime.parse(json! as String));

/// What kind of thing it is. The order is the one of the web.
enum Category {
  food('FOOD', 'Alimentos no perecederos y enlatados', dated: true),
  drinks('DRINKS', 'Agua y otras bebidas', dated: true),
  clothes('CLOTHES', 'Ropa y calzado', sized: true),
  hygiene('HYGIENE', 'Aseo'),
  diapers('DIAPERS', 'Pañales', sized: true),
  bedding('BEDDING', 'Colchonetas y cobijas'),
  medicines('MEDICINES', 'Medicinas', dated: true),
  firstAid('FIRST_AID', 'Botiquín: gasas, curas y vendas'),
  other('OTHER', 'Otros');

  const Category(
    this.code,
    this.label, {
    this.dated = false,
    this.sized = false,
  });

  /// One that this app does not know yet goes with the others.
  static Category of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => other);

  final String code;
  final String label;

  /// Its expiry date must be written.
  final bool dated;
  final bool sized;
}

enum Measure {
  unit('UNIT', 'unidad', 'unidades'),
  pack('PACK', 'paquete', 'paquetes'),
  box('BOX', 'caja', 'cajas'),
  bottle('BOTTLE', 'botella', 'botellas'),
  can('CAN', 'lata', 'latas'),
  bag('BAG', 'bolsa', 'bolsas'),
  kilo('KILO', 'kilo', 'kilos');

  const Measure(this.code, this.one, this.many);

  static Measure of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => unit);

  final String code;
  final String one;
  final String many;

  String amount(int quantity) => '$quantity ${quantity == 1 ? one : many}';
}

/// How much something is needed. The most urgent goes first.
enum Level {
  urgent('URGENT', 'Urgente'),
  needed('NEEDED', 'Se necesita'),
  enough('ENOUGH', 'Por ahora no, gracias');

  const Level(this.code, this.label);

  static Level of(Object? code) =>
      values.firstWhere((each) => each.code == code);

  final String code;
  final String label;
}

class Wanted {
  Wanted.fromJson(Map<String, dynamic> json)
    : category = Category.of(json['category']),
      level = Level.of(json['level']),
      note = json['note'] as String?;

  final Category category;
  final Level level;
  final String? note;
}

/// One thing, and how much of it.
class Supply {
  const Supply({
    required this.category,
    required this.name,
    required this.size,
    required this.measure,
    required this.quantity,
  });

  Supply.fromJson(Map<String, dynamic> json)
    : category = Category.of(json['category']),
      name = json['name'] as String,
      size = json['size'] as String?,
      measure = Measure.of(json['measure']),
      quantity = json['quantity'] as int;

  final Category category;
  final String name;
  final String? size;
  final Measure measure;
  final int quantity;

  String get title => switch (size) {
    null || '' => name,
    final size => '$name, talla $size',
  };

  String get amount => measure.amount(quantity);

  String get described => '$title: $amount';

  Map<String, Object?> toJson() => {
    'category': category.code,
    'name': name,
    'size': size ?? '',
    'measure': measure.code,
    'quantity': quantity,
  };
}

/// What the reader said they would bring.
class OwnOffer {
  OwnOffer.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      supply = Supply.fromJson(json),
      expected = json['status'] == 'EXPECTED',
      received = json['status'] == 'RECEIVED',
      reason = json['reason'] as String?;

  final String id;
  final Supply supply;
  final bool expected;
  final bool received;

  /// Why it was not received.
  final String? reason;
}

/// What the reader may do in the inventory.
class StoreAccess {
  StoreAccess.fromJson(Map<String, dynamic> json)
    : works = json['works'] == true,
      officer = json['officer'] == true,
      keeper = json['keeper'] == true,
      health = json['health'] == true,
      waiting = json['waiting'] as int;

  final bool works;

  /// Sees everything, and says what is needed.
  final bool officer;

  /// Sees everything but medicines.
  final bool keeper;

  /// Checks the medicines and hands them over.
  final bool health;
  final int waiting;

  List<Category> get categories => [
    for (final each in Category.values)
      if (officer || (each == Category.medicines ? health : keeper)) each,
  ];
}

class ExpectedOffer {
  ExpectedOffer.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      supply = Supply.fromJson(json),
      giver = json['giver'] as String? ?? 'alguien sin nombre',
      mine = json['mine'] == true,
      createdAt = _moment(json['createdAt']);

  final String id;
  final Supply supply;
  final String giver;
  final bool mine;
  final DateTime createdAt;
}

/// What arrived together, with one expiry date.
class Lot {
  Lot.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      supply = Supply.fromJson(json),
      expiresOn = _day(json['expiresOn']),
      expired = json['expired'] == true,
      soon = json['soon'] == true,
      prescription = json['prescription'] == true,
      needsCheck = json['needsCheck'] == true,
      version = json['version'] as int;

  final String id;
  final Supply supply;
  final DateTime? expiresOn;
  final bool expired;

  /// In less than a month.
  final bool soon;
  final bool prescription;
  final bool needsCheck;
  final int version;

  bool get canLeave => !expired && !needsCheck;
}

class Store {
  Store.fromJson(Map<String, dynamic> json)
    : offers = _list(json['offers'], ExpectedOffer.fromJson),
      lots = _list(json['lots'], Lot.fromJson);

  final List<ExpectedOffer> offers;
  final List<Lot> lots;

  /// How much of a category there is. What is counted in another way is not
  /// mixed.
  String totalOf(Category category) {
    final totals = <Measure, int>{};
    for (final Lot(:supply) in lots) {
      if (supply.category == category) {
        totals.update(
          supply.measure,
          (sum) => sum + supply.quantity,
          ifAbsent: () => supply.quantity,
        );
      }
    }
    return [
      for (final MapEntry(:key, :value) in totals.entries) key.amount(value),
    ].join(', ');
  }
}

class Movement {
  Movement.fromJson(Map<String, dynamic> json)
    : kind = json['kind'] as String,
      change = json['change'] as int,
      reason = json['reason'] as String?,
      who = json['who'] as String? ?? 'Koinonía',
      when = _moment(json['when']);

  final String kind;
  final int change;
  final String? reason;
  final String who;
  final DateTime when;
}

class DeliveryLine {
  DeliveryLine.fromJson(Map<String, dynamic> json)
    : supply = Supply.fromJson(json),
      expiresOn = _day(json['expiresOn']);

  final Supply supply;
  final DateTime? expiresOn;
}

/// What an institution took, or what was given out in the church.
class Delivery {
  Delivery.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      number = json['number'] as int,
      outside = json['kind'] == 'INSTITUTION',
      destination = json['destination'] as String,
      recipient = json['recipient'] as String?,
      role = json['role'] as String?,
      who = json['who'] as String? ?? 'Sin nombre',
      createdAt = _moment(json['createdAt']),
      lines = _list(json['lines'], DeliveryLine.fromJson);

  final String id;
  final int number;
  final bool outside;
  final String destination;
  final String? recipient;
  final String? role;
  final String who;
  final DateTime createdAt;
  final List<DeliveryLine> lines;
}

/// Something set apart for one person.
class Handover {
  Handover.fromJson(Map<String, dynamic> json)
    : needId = json['needId'] as String,
      person = json['person'] as String? ?? 'Sin nombre',
      mine = json['mine'] == true,
      able = json['able'] == true,
      prescription = json['prescription'] == true,
      lines = _list(json['lines'], DeliveryLine.fromJson),
      version = json['version'] as int;

  final String needId;
  final String person;
  final bool mine;

  /// The reader may hand it over.
  final bool able;
  final bool prescription;
  final List<DeliveryLine> lines;
  final int version;
}

/// How much is taken of a lot.
typedef Wish = ({String lotId, int quantity});

/// One thing of a [Kit]. The quantity of [supply] is for one family.
class KitLine {
  KitLine.fromJson(Map<String, dynamic> json)
    : supply = Supply.fromJson(json),
      have = json['have'] as int,
      missing = json['missing'] as int;

  final Supply supply;
  final int have;

  /// To reach every family.
  final int missing;

  String get stock => missing > 0
      ? 'Hay $have. Falta: ${supply.measure.amount(missing)}'
      : 'Hay $have. Alcanza';
}

/// What each family receives, and for how many there is enough today.
class Kit {
  Kit.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      families = json['families'] as int,
      complete = json['complete'] as int,
      lines = _list(json['lines'], KitLine.fromJson),
      version = json['version'] as int;

  final String id;
  final String name;

  /// How many the church wants to reach.
  final int families;
  final int complete;
  final List<KitLine> lines;
  final int version;
}
