import '../../../volunteers/domain/entities/volunteering.dart';

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final each in json! as List<dynamic>) read(each as Map<String, dynamic>),
];

DateTime? _day(Object? json) =>
    json == null ? null : DateTime.parse(json as String);

typedef Days = ({DateTime first, DateTime last});

Days _days(Map<String, dynamic> json) => (
  first: DateTime.parse(json['firstDay'] as String),
  last: DateTime.parse(json['lastDay'] as String),
);

typedef AvailableGift = ({String id, String title, String? details});

/// Something that someone of the community lends.
class AvailableThing {
  AvailableThing.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      details = json['details'] as String?,
      conditions = json['conditions'] as String,
      owner = json['owner'] as String? ?? 'Sin nombre',
      mine = json['mine'] == true,
      taken = _list(json['taken'], _days);

  final String id;
  final String title;
  final String? details;
  final String conditions;
  final String owner;
  final bool mine;

  /// When someone else has it.
  final List<Days> taken;
}

/// What the community sees. Medicines are never here.
class Catalogue {
  Catalogue.fromJson(Map<String, dynamic> json)
    : gifts = _list(
        json['gifts'],
        (each) => (
          id: each['id'] as String,
          title: each['title'] as String,
          details: each['details'] as String?,
        ),
      ),
      things = _list(json['things'], AvailableThing.fromJson);

  final List<AvailableGift> gifts;
  final List<AvailableThing> things;
}

enum GiftState {
  waiting('WAITING'),
  available('AVAILABLE'),
  returned('RETURNED'),
  assigned('ASSIGNED'),
  handed('HANDED');

  const GiftState(this.code);

  static GiftState of(Object? code) =>
      values.firstWhere((each) => each.code == code);

  final String code;
}

class OwnGift {
  OwnGift.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      state = GiftState.of(json['status']),
      atChurch = json['atChurch'] == true,
      expiresOn = _day(json['expiresOn']),
      reason = json['reason'] as String?;

  final String id;
  final String title;
  final GiftState state;
  final bool atChurch;

  /// Only of a medicine.
  final DateTime? expiresOn;

  /// Why it was not accepted.
  final String? reason;
}

enum NeedState {
  waiting('WAITING'),
  assigned('ASSIGNED'),
  handed('HANDED'),
  confirmed('CONFIRMED'),
  declined('DECLINED');

  const NeedState(this.code);

  static NeedState of(Object? code) =>
      values.firstWhere((each) => each.code == code);

  final String code;
}

class OwnNeed {
  OwnNeed.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      what = json['what'] as String,
      state = NeedState.of(json['status']),
      gift = json['gift'] as String?,
      ready = json['ready'] == true,
      prescription = json['prescription'] == true,
      reason = json['reason'] as String?;

  final String id;
  final String what;
  final NeedState state;

  /// What they receive, once the church chooses it.
  final String? gift;

  /// They may come for it.
  final bool ready;

  /// They have to show one.
  final bool prescription;
  final String? reason;
}

enum ThingState {
  waiting('WAITING'),
  available('AVAILABLE'),
  returned('RETURNED'),

  /// It stays only because of its loans.
  withdrawn('WITHDRAWN');

  const ThingState(this.code);

  static ThingState of(Object? code) =>
      values.firstWhere((each) => each.code == code);

  final String code;
}

class OwnThing {
  OwnThing.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      details = json['details'] as String?,
      conditions = json['conditions'] as String,
      state = ThingState.of(json['status']),
      reason = json['reason'] as String?,
      version = json['version'] as int;

  final String id;
  final String title;
  final String? details;
  final String conditions;
  final ThingState state;
  final String? reason;
  final int version;
}

enum LoanState {
  asked('ASKED'),
  accepted('ACCEPTED'),
  declined('DECLINED'),
  cancelled('CANCELLED'),
  lent('LENT'),
  back('BACK');

  const LoanState(this.code);

  static LoanState of(Object? code) =>
      values.firstWhere((each) => each.code == code);

  final String code;
}

typedef LoanTrouble = ({String text, bool mine, String? outcome});

class Loan {
  Loan.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      conditions = json['conditions'] as String,
      other = json['other'] as String? ?? 'la otra persona',
      days = _days(json),
      message = json['message'] as String?,
      state = LoanState.of(json['status']),
      iSaid = json['iSaid'] == true,
      otherSaid = json['otherSaid'] == true,
      out = json['out'] == true,
      phone = json['phone'] as String?,
      troubles = _list(
        json['problems'],
        (each) => (
          text: each['text'] as String,
          mine: each['mine'] == true,
          outcome: each['outcome'] as String?,
        ),
      );

  final String id;
  final String title;
  final String conditions;

  /// Name of the other person.
  final String other;
  final Days days;
  final String? message;
  final LoanState state;

  /// This person confirmed the step that both have to confirm.
  final bool iSaid;
  final bool otherSaid;

  /// It is not with its owner.
  final bool out;

  /// Of the other person.
  final String? phone;
  final List<LoanTrouble> troubles;
}

class OwnSharing {
  OwnSharing.fromJson(Map<String, dynamic> json)
    : need = VolunteerNeed.of(json['requirement']),
      gifts = _list(json['gifts'], OwnGift.fromJson),
      needs = _list(json['needs'], OwnNeed.fromJson),
      things = _list(json['things'], OwnThing.fromJson),
      lent = _list(json['lent'], Loan.fromJson),
      borrowed = _list(json['borrowed'], Loan.fromJson);

  /// What this person has to do before taking part.
  final VolunteerNeed? need;
  final List<OwnGift> gifts;
  final List<OwnNeed> needs;
  final List<OwnThing> things;
  final List<Loan> lent;
  final List<Loan> borrowed;
}

class MedicineToCheck {
  MedicineToCheck.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      details = json['details'] as String?,
      expiresOn = DateTime.parse(json['expiresOn'] as String),
      prescription = json['prescription'] == true;

  final String id;
  final String title;
  final String? details;
  final DateTime expiresOn;

  /// Who gave it said that it demands one.
  final bool prescription;
}

/// Null when a pastor has not cleared this person to check them.
typedef MedicinesToCheck = List<MedicineToCheck>?;

MedicinesToCheck medicinesFromJson(Map<String, dynamic> json) =>
    json['cleared'] == true
    ? _list(json['waiting'], MedicineToCheck.fromJson)
    : null;

/// A gift, as the office sees it.
class OfferedGift {
  OfferedGift.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      details = json['details'] as String?,
      giver = json['giver'] as String? ?? 'Sin nombre',
      mine = json['mine'] == true,
      state = GiftState.of(json['status']),
      atChurch = json['atChurch'] == true,
      expiresOn = _day(json['expiresOn']),
      prescription = json['prescription'] == true,
      checked = json['checked'] == true,
      version = json['version'] as int;

  final String id;
  final String title;
  final String? details;
  final String giver;
  final bool mine;
  final GiftState state;
  final bool atChurch;
  final DateTime? expiresOn;
  final bool prescription;
  final bool checked;
  final int version;
}

class AskedNeed {
  AskedNeed.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      person = json['person'] as String? ?? 'Sin nombre',
      mine = json['mine'] == true,
      what = json['what'] as String,
      medicine = json['medicine'] == true,
      state = NeedState.of(json['status']),
      giftId = json['giftId'] as String?,
      gift = json['gift'] as String?,
      ready = json['ready'] == true,
      prepared = json['prepared'] == true,
      prescription = json['prescription'] == true,
      createdAt = DateTime.parse(json['createdAt'] as String),
      version = json['version'] as int;

  final String id;
  final String person;
  final bool mine;
  final String what;
  final bool medicine;
  final NeedState state;

  /// What they chose or receive.
  final String? giftId;
  final String? gift;
  final bool ready;

  /// It is set apart in the inventory, and it is handed over from there.
  final bool prepared;
  final bool prescription;
  final DateTime createdAt;
  final int version;
}

class OfferedThing {
  OfferedThing.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      details = json['details'] as String?,
      conditions = json['conditions'] as String,
      owner = json['owner'] as String? ?? 'Sin nombre',
      mine = json['mine'] == true,
      version = json['version'] as int;

  final String id;
  final String title;
  final String? details;
  final String conditions;
  final String owner;
  final bool mine;
  final int version;
}

class LoanProblem {
  LoanProblem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      owner = json['owner'] as String? ?? 'el dueño',
      borrower = json['borrower'] as String? ?? 'quien lo pidió',
      fromOwner = json['fromOwner'] == true,
      text = json['text'] as String,
      out = json['out'] == true;

  final String id;
  final String title;
  final String owner;
  final String borrower;
  final bool fromOwner;
  final String text;
  final bool out;
}

class SharingDesk {
  SharingDesk.fromJson(Map<String, dynamic> json)
    : gifts = _list(json['gifts'], OfferedGift.fromJson),
      needs = _list(json['needs'], AskedNeed.fromJson),
      things = _list(json['things'], OfferedThing.fromJson),
      problems = _list(json['problems'], LoanProblem.fromJson),
      medicinesChecked = json['medicinesChecked'] == true;

  final List<OfferedGift> gifts;
  final List<AskedNeed> needs;
  final List<OfferedThing> things;
  final List<LoanProblem> problems;

  /// Someone of the health field may check medicines.
  final bool medicinesChecked;
}
