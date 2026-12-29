enum AdKind {
  business('BUSINESS'),
  job('JOB');

  const AdKind(this.code);

  final String code;

  static AdKind of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

/// How someone is hired, with the names used in Colombia.
enum Contract {
  indefinite('INDEFINITE', 'Término indefinido'),
  fixedTerm('FIXED_TERM', 'Término fijo'),
  task('TASK', 'Obra o labor'),
  services('SERVICES', 'Prestación de servicios'),
  apprentice('APPRENTICE', 'Aprendizaje'),
  byDay('BY_DAY', 'Por días');

  const Contract(this.code, this.label);

  final String code;
  final String label;

  static Contract? of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull;
}

enum AdState {
  waiting('WAITING'),
  published('PUBLISHED'),
  rejected('REJECTED'),
  closed('CLOSED');

  const AdState(this.code);

  final String code;

  static AdState of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

enum ApplicationState {
  sent('SENT'),
  chosen('CHOSEN'),
  declined('DECLINED');

  const ApplicationState(this.code);

  final String code;

  static ApplicationState of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

/// A business has [paid] and maybe [contact]. A job has the other four.
class AdDetails {
  const AdDetails({
    required this.kind,
    required this.title,
    required this.about,
    required this.neighborhood,
    this.paid,
    this.contact,
    this.employer,
    this.schedule,
    this.contract,
    this.pay,
  });

  factory AdDetails.fromJson(Map<String, dynamic> json) => AdDetails(
    kind: AdKind.of(json['kind']),
    title: json['title'] as String,
    about: json['about'] as String,
    neighborhood: json['neighborhood'] as String,
    paid: json['paid'] as bool?,
    contact: json['contact'] as String?,
    employer: json['employer'] as String?,
    schedule: json['schedule'] as String?,
    contract: Contract.of(json['contract']),
    pay: json['pay'] as String?,
  );

  final AdKind kind;
  final String title;
  final String about;
  final String neighborhood;
  final bool? paid;
  final String? contact;
  final String? employer;
  final String? schedule;
  final Contract? contract;
  final String? pay;

  bool get isJob => kind == AdKind.job;

  Map<String, Object?> toJson() => {
    'kind': kind.code,
    'title': title,
    'about': about,
    'neighborhood': neighborhood,
    'paid': paid,
    'contact': contact,
    'employer': employer,
    'schedule': schedule,
    'contract': contract?.code,
    'pay': pay,
  };
}

DateTime? _day(Object? day) =>
    day == null ? null : DateTime.parse(day as String);

class Ad {
  const Ad({
    required this.id,
    required this.details,
    required this.owner,
    required this.ownerId,
    this.lastDay,
  });

  factory Ad.fromJson(Map<String, dynamic> json) => Ad(
    id: json['id'] as String,
    details: AdDetails.fromJson(json),
    owner: json['owner'] as String,
    ownerId: json['ownerId'] as String,
    lastDay: _day(json['lastDay']),
  );

  final String id;
  final AdDetails details;
  final String owner;
  final String ownerId;
  final DateTime? lastDay;
}

class OwnAd {
  const OwnAd({
    required this.id,
    required this.details,
    required this.status,
    required this.version,
    this.answer,
    this.lastDay,
    this.lapsed = false,
    this.mayConfirm = false,
    this.applications = 0,
  });

  factory OwnAd.fromJson(Map<String, dynamic> json) => OwnAd(
    id: json['id'] as String,
    details: AdDetails.fromJson(json),
    status: AdState.of(json['status']),
    version: json['version'] as int,
    answer: json['answer'] as String?,
    lastDay: _day(json['lastDay']),
    lapsed: json['lapsed'] == true,
    mayConfirm: json['mayConfirm'] == true,
    applications: json['applications'] as int,
  );

  final String id;
  final AdDetails details;
  final AdState status;
  final int version;

  /// Why the office did not publish it, or took it back.
  final String? answer;
  final DateTime? lastDay;

  /// Nobody sees it because its time passed.
  final bool lapsed;
  final bool mayConfirm;
  final int applications;

  /// People applied to what a published job said, so it does not change.
  bool get mayEdit =>
      status != AdState.closed &&
      !(details.isJob && status == AdState.published);
}

class SentApplication {
  const SentApplication({
    required this.id,
    required this.jobId,
    required this.title,
    required this.employer,
    required this.message,
    required this.status,
    this.reply,
    this.closed = false,
  });

  factory SentApplication.fromJson(Map<String, dynamic> json) =>
      SentApplication(
        id: json['id'] as String,
        jobId: json['jobId'] as String,
        title: json['title'] as String,
        employer: json['employer'] as String,
        message: json['message'] as String,
        status: ApplicationState.of(json['status']),
        reply: json['reply'] as String?,
        closed: json['closed'] == true,
      );

  final String id;
  final String jobId;
  final String title;
  final String employer;
  final String message;
  final ApplicationState status;
  final String? reply;

  /// The job is over.
  final bool closed;
}

/// Only for who published the job.
class ReceivedApplication {
  const ReceivedApplication({
    required this.id,
    required this.name,
    required this.accountId,
    required this.message,
    required this.status,
    this.phone,
    this.reply,
  });

  factory ReceivedApplication.fromJson(Map<String, dynamic> json) =>
      ReceivedApplication(
        id: json['id'] as String,
        name: json['name'] as String,
        accountId: json['accountId'] as String,
        message: json['message'] as String,
        status: ApplicationState.of(json['status']),
        phone: json['phone'] as String?,
        reply: json['reply'] as String?,
      );

  final String id;
  final String name;
  final String accountId;
  final String message;
  final ApplicationState status;
  final String? phone;
  final String? reply;
}

List<T> _all<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final each in json! as List<dynamic>) read(each as Map<String, dynamic>),
];

class Market {
  const Market({
    this.needsConsent = false,
    this.needsAdult = false,
    this.ads = const [],
    this.own = const [],
    this.applications = const [],
  });

  factory Market.fromJson(Map<String, dynamic> json) => Market(
    needsConsent: json['need'] == 'CONSENT',
    needsAdult: json['need'] == 'ADULT',
    ads: _all(json['ads'], Ad.fromJson),
    own: _all(json['own'], OwnAd.fromJson),
    applications: _all(json['applications'], SentApplication.fromJson),
  );

  final bool needsConsent;
  final bool needsAdult;
  final List<Ad> ads;
  final List<OwnAd> own;
  final List<SentApplication> applications;
}

/// An ad as the office sees it: how many applied, never who.
class ReviewedAd {
  const ReviewedAd({
    required this.ad,
    required this.status,
    required this.version,
    this.applications = 0,
    this.own = false,
  });

  factory ReviewedAd.fromJson(Map<String, dynamic> json) => ReviewedAd(
    ad: Ad.fromJson(json['ad'] as Map<String, dynamic>),
    status: AdState.of(json['status']),
    version: json['version'] as int,
    applications: json['applications'] as int,
    own: json['own'] == true,
  );

  final Ad ad;
  final AdState status;
  final int version;
  final int applications;
  final bool own;

  bool get waiting => status == AdState.waiting;
}
