import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/widgets/labeled_field.dart';
import 'package:koinonia_mobile/features/manual/domain/entities/chapter.dart';
import 'package:koinonia_mobile/features/manual/domain/repositories/manual_repository.dart';
import 'package:koinonia_mobile/features/manual/presentation/providers/manual_providers.dart';
import 'package:koinonia_mobile/app/koinonia_app.dart';
import 'package:koinonia_mobile/core/dates/church_dates.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/features/agenda/domain/entities/church_event.dart';
import 'package:koinonia_mobile/features/agenda/domain/repositories/events_repository.dart';
import 'package:koinonia_mobile/features/agenda/presentation/providers/events_providers.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/community_person.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/own_data.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/privacy.dart';
import 'package:koinonia_mobile/features/privacy/domain/repositories/privacy_repository.dart';
import 'package:koinonia_mobile/features/privacy/presentation/providers/privacy_providers.dart';
import 'package:koinonia_mobile/features/profile/domain/entities/theme_preference.dart';
import 'package:koinonia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:koinonia_mobile/features/profile/domain/repositories/theme_repository.dart';
import 'package:koinonia_mobile/features/profile/presentation/providers/profile_providers.dart';
import 'package:koinonia_mobile/features/profile/presentation/widgets/invitation_form.dart';
import 'package:koinonia_mobile/features/safety/domain/entities/safety_report.dart';
import 'package:koinonia_mobile/features/safety/domain/repositories/safety_repository.dart';
import 'package:koinonia_mobile/features/safety/presentation/providers/safety_providers.dart';
import 'package:koinonia_mobile/features/family/domain/entities/family.dart';
import 'package:koinonia_mobile/features/family/domain/repositories/family_repository.dart';
import 'package:koinonia_mobile/features/family/presentation/providers/family_providers.dart';
import 'package:koinonia_mobile/features/nearby/domain/entities/nearby.dart';
import 'package:koinonia_mobile/features/nearby/domain/repositories/nearby_repository.dart';
import 'package:koinonia_mobile/features/nearby/presentation/providers/nearby_providers.dart';
import 'package:koinonia_mobile/features/nearby/presentation/widgets/area_map.dart';
import 'package:koinonia_mobile/features/notices/domain/entities/notice.dart';
import 'package:koinonia_mobile/features/notices/domain/entities/notice_choice.dart';
import 'package:koinonia_mobile/features/notices/domain/repositories/notices_repository.dart';
import 'package:koinonia_mobile/features/groups/domain/entities/group.dart';
import 'package:koinonia_mobile/features/groups/domain/entities/meeting.dart';
import 'package:koinonia_mobile/features/groups/domain/repositories/groups_repository.dart';
import 'package:koinonia_mobile/features/hymnal/presentation/pages/hymnal_page.dart';
import 'package:koinonia_mobile/features/groups/presentation/providers/groups_providers.dart';
import 'package:koinonia_mobile/features/newcomers/domain/entities/newcomer.dart';
import 'package:koinonia_mobile/features/newcomers/domain/repositories/newcomers_repository.dart';
import 'package:koinonia_mobile/features/newcomers/presentation/providers/newcomers_providers.dart';
import 'package:koinonia_mobile/features/trips/domain/entities/trip.dart';
import 'package:koinonia_mobile/features/trips/domain/repositories/trips_repository.dart';
import 'package:koinonia_mobile/features/trips/presentation/providers/trips_providers.dart';
import 'package:koinonia_mobile/features/volunteers/domain/entities/volunteering.dart';
import 'package:koinonia_mobile/features/volunteers/domain/repositories/volunteers_repository.dart';
import 'package:koinonia_mobile/features/volunteers/presentation/providers/volunteers_providers.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/notices_providers.dart';
import 'package:koinonia_mobile/features/notices/domain/repositories/push_repository.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/push_providers.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/prayer/domain/entities/prayer.dart';
import 'package:koinonia_mobile/features/prayer/domain/repositories/prayer_repository.dart';
import 'package:koinonia_mobile/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:koinonia_mobile/features/talents/domain/entities/contact.dart';
import 'package:koinonia_mobile/features/talents/domain/entities/talent.dart';
import 'package:koinonia_mobile/features/talents/domain/repositories/talents_repository.dart';
import 'package:koinonia_mobile/features/talents/presentation/providers/talents_providers.dart';
import 'package:koinonia_mobile/features/verification/domain/entities/declaration.dart';
import 'package:koinonia_mobile/features/verification/domain/repositories/declaration_repository.dart';
import 'package:koinonia_mobile/features/verification/presentation/providers/declaration_providers.dart';

import 'package:koinonia_mobile/features/visits/domain/entities/visit.dart';
import 'package:koinonia_mobile/features/visits/domain/repositories/visits_repository.dart';
import 'package:koinonia_mobile/features/visits/presentation/providers/visits_providers.dart';

import 'accessible.dart';

const _visitor = Account(
  displayName: null,
  code: '4AB37C9D',
  communityAccess: false,
);

Account _secretary({required bool secondFactorNeeded}) => Account.fromJson({
  'displayName': 'Ximena',
  'code': '00000011',
  'communityAccess': true,
  'roles': ['SECRETARY'],
  'secondFactorNeeded': secondFactorNeeded,
});

class _Auth implements AuthRepository {
  bool session = false;
  Object? failure;
  Account account = _visitor;
  @override
  Future<bool> hasSession() async => session;
  @override
  Future<bool> signIn({bool secondFactor = false}) async {
    if (secondFactor) account = _secretary(secondFactorNeeded: false);
    return session = true;
  }

  @override
  Future<bool> changePassword() async {
    if (failure case final error?) throw error;
    passwords++;
    return session = passwordChanged;
  }

  int passwords = 0;
  bool passwordChanged = true;
  @override
  Future<void> signOut() async => session = false;
  @override
  Future<void> expel() async => session = false;
  @override
  Future<String?> email() async => 'ana@ejemplo.test';
  @override
  Future<Account> fetchAccount() async {
    if (failure case final error?) throw error;
    return account;
  }
}

class _Events implements EventsRepository {
  Object? failure;
  int reads = 0;
  int? spots;
  bool signedUp = false;
  SignUpNeed? need;
  @override
  Future<OwnSignUps> ownSignUps() async =>
      OwnSignUps(events: {if (signedUp) 'retiro'}, need: need);
  @override
  Future<void> signUp(String id) async => signedUp = true;
  @override
  Future<void> leave(String id) async => signedUp = false;
  @override
  Future<List<ChurchEvent>> upcoming() async {
    reads++;
    if (failure case final error?) throw error;
    return [
      if (spots != null)
        ChurchEvent.fromJson({
          'id': 'retiro',
          'title': 'Retiro',
          'startsAt': '2099-01-03T14:00:00Z',
          'open': true,
          'spots': spots,
        }),
      ChurchEvent(
        id: '1',
        title: 'Culto de celebración',
        startsAt: DateTime.utc(2099, 1, 4, 14),
        place: 'Sede principal',
        description: 'Nos reunimos toda la comunidad.',
      ),
      ChurchEvent.fromJson(const {
        'id': 'e9',
        'title': 'Vigilia',
        'startsAt': '2099-01-05T02:00:00Z',
        'audience': 'PUBLIC',
        'cancelled': true,
      }),
    ];
  }
}

class _Profile implements ProfileRepository {
  _Profile(this.auth);

  final _Auth auth;

  @override
  Future<void> closeAccount(String word) async =>
      auth.failure = const AppFailure(
        status: 403,
        code: 'ACCOUNT_CLOSED_BY_OWNER',
        message: 'Pediste borrar tu cuenta.',
      );

  @override
  Future<void> recoverAccount() async => auth.failure = null;

  @override
  Future<Account> rename(String displayName) async {
    if (displayName.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID',
        message: 'Revisa los datos.',
        details: {'displayName': 'Escribe tu nombre.'},
      );
    }
    return Account(
      displayName: displayName,
      code: '4AB37C9D',
      communityAccess: false,
    );
  }

  @override
  Future<Account> acceptInvitation(String code) async {
    if (code != 'ABCD-1234-EFGH-5678') {
      throw const AppFailure(
        status: 422,
        code: 'INVITATION_NOT_VALID',
        message: 'Esta invitación no es válida.',
      );
    }
    return const Account(
      displayName: 'Ana',
      code: '4AB37C9D',
      communityAccess: true,
    );
  }
}

class _Privacy implements PrivacyRepository {
  final given = <Purpose>{};
  final versions = <int?>[];
  PersonalData? saved;
  OfficialRecord? official;

  @override
  Future<Policy> policy() async => Policy(
    version: 1,
    title: 'Política de datos',
    body: 'Qué guardamos\nLo que escribes.\n\nTus derechos\nVerlos.',
    publishedAt: DateTime.utc(2026, 12, 25, 12),
  );

  @override
  Future<Privacy> privacy() async => Privacy(
    policyVersion: 1,
    choices: [
      for (final purpose in Purpose.values)
        Choice(
          purpose: purpose,
          forCommunity: purpose.code.startsWith('COMMUNITY'),
          given: given.contains(purpose),
          requires: purpose == Purpose.personalData
              ? null
              : Purpose.personalData,
        ),
    ],
  );

  @override
  Future<void> decide(
    Purpose purpose, {
    required bool granted,
    required int? policyVersion,
  }) async {
    versions.add(policyVersion);
    if (granted) {
      given.add(purpose);
    } else {
      given.clear();
      saved = null;
    }
  }

  @override
  Future<OwnData> ownData() async => OwnData(
    personal: saved,
    official: official,
    hiddenReason: 'Nadie de la comunidad puede ver tu perfil.',
  );

  @override
  Future<PersonalData?> save(PersonalData data) async {
    if (data.phone == '1') {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_DATA',
        message: 'Revisa el teléfono.',
      );
    }
    return saved = data;
  }

  @override
  Future<OfficialRecord?> updateRecord({
    required String? neighborhood,
    required String? occupation,
    required int version,
  }) async {
    if (occupation == 'x') {
      throw const AppFailure(
        status: 409,
        code: 'RECORD_CHANGED',
        message: 'Otra persona cambió estos datos.',
      );
    }
    return official = OfficialRecord(
      legalName: 'Ana Prueba',
      membership: 'Miembro',
      neighborhood: neighborhood,
      occupation: occupation,
      version: version + 1,
    );
  }

  @override
  Future<void> ask(RequestKind kind, String message) async {}
}

class _Declarations implements DeclarationRepository {
  SentDeclaration? sent;
  @override
  Future<SentDeclaration?> own() async => sent;
  @override
  Future<void> send(Declaration declaration) async {
    if (declaration.birthDate == null) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_DATA',
        message: 'Escribe tu fecha de nacimiento.',
      );
    }
    sent = SentDeclaration(
      content: declaration,
      sentOn: DateTime.utc(2026, 12, 25),
    );
  }

  @override
  Future<void> withdraw() async => sent = null;
}

class _Safety implements SafetyRepository {
  final sent = <NewReport>[];
  final apart = <String>{};

  @override
  Future<CommunityPerson> person(String id) async => CommunityPerson(
    accountId: id,
    name: 'Paola',
    about: 'Me gusta cantar',
    facts: const ['Miembro desde 2019'],
  );

  @override
  Future<List<SafetyReport>> reports() async => [
    for (final each in sent)
      SafetyReport(
        category: each.category,
        description: each.description,
        status: 'Terminada',
        sentAt: DateTime.utc(2026, 12, 25, 15),
        person: each.person,
        answer: 'Ya hablamos con la persona',
      ),
  ];

  @override
  Future<void> report(NewReport report) async {
    if (report.description.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_REPORT',
        message: 'Qué pasó: escribe al menos 10 caracteres.',
      );
    }
    sent.add(report);
  }

  @override
  Future<List<BlockedPerson>> blocked() async => [
    for (final id in apart) BlockedPerson(accountId: id, name: 'Paola'),
  ];

  @override
  Future<void> block(String accountId) async => apart.add(accountId);

  @override
  Future<void> unblock(String accountId) async => apart.remove(accountId);
}

class _Prayers implements PrayerRepository {
  List<OwnPrayer> mine = [];
  bool reminded = false;
  final kept = <String>{};
  final flagged = <String>[];
  List<PrayerGroup> shareable = [];

  @override
  Future<List<PrayerGroup>> groups() async => shareable;

  @override
  Future<PrayerBoard> board() async => PrayerBoard(
    prayers: [
      SharedPrayer(
        id: 'p1',
        text: 'Por mi trabajo',
        saved: kept.contains('p1'),
      ),
    ],
    reminded: reminded,
  );

  @override
  Future<void> keep(String id, {required bool saved}) async =>
      saved ? kept.add(id) : kept.remove(id);

  @override
  Future<void> flag(String id) async => flagged.add(id);

  @override
  Future<void> remind({required bool wanted}) async => reminded = wanted;

  @override
  Future<List<OwnPrayer>> own() async => mine;

  @override
  Future<void> save(PrayerDraft draft, {OwnPrayer? before}) async => mine = [
    OwnPrayer(
      id: 'm1',
      about: draft,
      status: PrayerStatus.open,
      version: (before?.version ?? 0) + 1,
    ),
  ];

  @override
  Future<void> renew(OwnPrayer prayer) async {}

  @override
  Future<void> end(OwnPrayer prayer) async {}

  @override
  Future<void> delete(String id) async => mine = [];
}

class _Groups implements GroupsRepository {
  static const north = GroupAbout(
    name: 'Grupo Prueba',
    about: 'Leemos y oramos',
    zone: 'Centro',
    day: GroupDay.thursday,
    time: '19:30',
  );

  GroupNeed? need;
  MemberStatus? status;
  List<OwnGroup> mine = [];
  final sent = <Object?>[];

  static OwnGroup group({
    GroupState state = GroupState.official,
    MemberStatus? status,
    bool leading = false,
    bool hosting = false,
    bool hostAgreed = true,
    String? place,
    int waiting = 0,
    String? pausedWhy,
    String? chat,
  }) => OwnGroup(
    chat: chat,
    paused: pausedWhy != null,
    pausedWhy: pausedWhy,
    id: 'g1',
    about: north,
    capacity: 8,
    spots: 2,
    leaders: const ['Marcela'],
    state: state,
    version: 3,
    status: status,
    leading: leading,
    hosting: hosting,
    hostAgreed: hostAgreed,
    place: place,
    waiting: waiting,
  );

  MeetingAgenda agenda = const MeetingAgenda(meetings: []);

  @override
  Future<MeetingAgenda> meetings(String id) async => agenda;

  @override
  Future<void> plan(String id, MeetingPlan plan) async =>
      sent.add((plan.day, plan.toJson()));

  @override
  Future<void> attend(String id, DateTime day, {required bool? going}) async {
    sent.add(going);
    agenda = MeetingAgenda(
      member: true,
      meetings: [Meeting(day: day, time: '19:30', going: going)],
    );
  }

  @override
  Future<GroupBoard> board() async => GroupBoard(
    need: need,
    groups: [
      CommunityGroup(
        id: 'g1',
        about: north,
        spots: 2,
        leaders: const ['Marcela'],
        status: status,
      ),
    ],
  );

  @override
  Future<void> ask(String id, String message) async {
    sent.add(message);
    status = MemberStatus.asked;
  }

  @override
  Future<void> leave(String id) async => mine = [];

  @override
  Future<List<OwnGroup>> own() async => mine;

  @override
  Future<void> propose(GroupDraft draft, GroupHome home) async =>
      sent.add({...draft.toJson(), ...home.toJson()});

  @override
  Future<void> edit(OwnGroup group, GroupDraft draft) async =>
      sent.add(draft.toJson());

  @override
  Future<void> move(OwnGroup group, GroupHome home) async =>
      sent.add(home.toJson());

  @override
  Future<void> withdraw(String id) async => mine = [];

  @override
  Future<void> host(String id, String place) async {
    sent.add(place);
    mine = [group(hosting: true, place: place)];
  }

  @override
  Future<void> stopHosting(String id) async => mine = [];

  @override
  Future<void> linkChat(String id, String link) async => sent.add(link);

  @override
  Future<List<GroupMember>> members(String id) async => [
    GroupMember(
      accountId: 'a1',
      name: 'Beto',
      code: '0000BETO',
      status: MemberStatus.asked,
      since: DateTime.utc(2026, 12, 27, 15),
      message: 'Vivo cerca',
    ),
  ];

  @override
  Future<void> answer(
    String id,
    String accountId, {
    required bool accepted,
  }) async => sent.add((accountId, accepted));

  @override
  Future<void> remove(String id, String accountId) async => sent.add(accountId);
}

class _Volunteers implements VolunteersRepository {
  VolunteerNeed? need;
  List<Service> services = [];
  List<OrganizedService> organized = [];
  List<Volunteer> offered = [];
  final sent = <Object?>[];

  static final about = ServiceAbout(
    title: 'Coro',
    tasks: 'Acompañar los ensayos',
    schedule: 'Sábados',
    place: 'Sede',
    capacity: 3,
    until: DateTime(2027, 2),
  );

  @override
  Future<VolunteerBoard> board() async => VolunteerBoard(
    services: services,
    need: need,
    cleared: [
      OwnClearance(
        risk: Risk.money,
        until: DateTime(2027, 6),
        basis: 'Entrevista hecha',
      ),
    ],
  );
  @override
  Future<void> offer(String id, String message) async => sent.add(message);
  @override
  Future<void> leave(String id) async => sent.add('leave $id');
  @override
  Future<ServiceDesk> desk() async => ServiceDesk(
    ministries: const [Ministry(id: 'm1', name: 'Alabanza')],
    services: organized,
  );
  @override
  Future<void> publish(Ministry ministry, Risk risk, ServiceDraft draft) async {
    if (draft.title.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_SERVICE',
        message: 'Título: escribe al menos 3 caracteres.',
      );
    }
    sent.add((ministry.id, risk, draft.title, draft.capacity));
  }

  @override
  Future<void> edit(OrganizedService service, ServiceDraft draft) async =>
      sent.add((service.version, draft.title));
  @override
  Future<void> close(OrganizedService service) async => sent.add('close');
  @override
  Future<void> cancel(OrganizedService service, String reason) async =>
      sent.add('cancel $reason');
  @override
  Future<List<Volunteer>> people(String id) async => offered;
  @override
  Future<void> answer(
    String id,
    String accountId, {
    required bool accepted,
  }) async => sent.add((accountId, accepted));
  @override
  Future<void> dismiss(String id, String accountId) async =>
      sent.add('dismiss $accountId');
}

class _Trips implements TripsRepository {
  TripBoard current = const TripBoard(trips: []);
  List<Passenger> going = [];
  final sent = <Object?>[];

  static Trip trip({
    String sector = 'Meléndez',
    SeatStatus? status,
    bool own = false,
    int waiting = 0,
  }) => Trip(
    id: 't1',
    driver: 'Andrés',
    event: 'Culto',
    eventStartsAt: DateTime.utc(2099, 1, 4, 15),
    sector: sector,
    leavesAt: DateTime.utc(2099, 1, 4, 14),
    seats: 3,
    spots: 2,
    receives: true,
    version: 4,
    status: status,
    own: own,
    waiting: waiting,
    inside: own || status == SeatStatus.confirmed
        ? const InsideTrip(
            meeting: 'Portería de Unicentro',
            car: 'Renault gris',
            phone: '+573001234567',
          )
        : null,
  );

  @override
  Future<TripBoard> board() async => current;
  @override
  Future<void> ask(
    String id, {
    required int places,
    required String phone,
    required String message,
  }) async => sent.add((places, phone, message));
  @override
  Future<void> leave(String id) async => sent.add('leave');
  @override
  Future<void> publish(Destination event, TripDraft draft) async =>
      sent.add((event.id, draft.leavesAt, draft.seats));
  @override
  Future<void> edit(Trip trip, TripDraft draft) async =>
      sent.add((trip.version, draft.leavesAt, draft.meeting));
  @override
  Future<void> close(Trip trip) async => sent.add('close');
  @override
  Future<void> cancel(Trip trip, String reason) async => sent.add(reason);
  @override
  Future<List<Passenger>> people(String id) async => going;
  @override
  Future<void> answer(
    String id,
    String accountId, {
    required bool accepted,
  }) async => sent.add((accountId, accepted));
  @override
  Future<void> dismiss(String id, String accountId) async =>
      sent.add('dismiss $accountId');
}

class _Newcomers implements NewcomersRepository {
  Company? company;
  List<Newcomer> people = [];
  List<Companion> team = [];
  final sent = <Object?>[];

  @override
  Future<Company?> own() async => company;
  @override
  Future<void> ask(Reach reach, String message, {required bool adult}) async =>
      sent.add((reach.channel, reach.phone, reach.wishes, message, adult));
  @override
  Future<void> leave() async => sent.add('leave');
  @override
  Future<NewcomerDesk> desk() async => NewcomerDesk(people: people, team: team);
  @override
  Future<void> register(
    String name,
    Reach reach, {
    required bool allowed,
  }) async => sent.add((name, reach.channel, allowed));
  @override
  Future<void> give(Newcomer person, {String? companion}) async =>
      sent.add(('give', person.id, companion));
  @override
  Future<void> release(Newcomer person) async =>
      sent.add(('release', person.id));
  @override
  Future<void> contacted(Newcomer person, String nextStep) async =>
      sent.add((person.id, nextStep));
  @override
  Future<void> end(Newcomer person) async => sent.add(('end', person.id));
}

class _Talents implements TalentsRepository {
  OwnTalents mine = const OwnTalents(shown: false, talents: []);
  List<Contact> all = [];
  final searches = <(TalentFilters, String?)>[];
  final asked = <(String, String, bool)>[];
  final answered = <(String, bool, bool)>[];

  static const plumber = TalentDraft(
    kind: TalentKind.trade,
    category: TalentCategory.homeRepair,
    title: 'Plomería',
    terms: Terms.paid,
  );

  @override
  Future<OwnTalents> own() async => mine;

  @override
  Future<void> save(TalentDraft draft, {OwnTalent? before}) async {
    if (draft.title.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_TALENT',
        message: 'Nombre: escribe al menos 3 caracteres.',
      );
    }
    mine = OwnTalents(
      shown: true,
      talents: [OwnTalent(id: 't1', about: draft, version: 1)],
    );
  }

  @override
  Future<void> delete(String id) async =>
      mine = const OwnTalents(shown: false, talents: []);

  @override
  Future<void> askReview(String id) async => mine = OwnTalents(
    shown: true,
    talents: [
      OwnTalent(
        id: id,
        about: mine.talents.single.about,
        version: 2,
        review: Review.asked,
      ),
    ],
  );

  @override
  Future<TalentPage> search(TalentFilters filters, String? after) async {
    searches.add((filters, after));
    return TalentPage(
      found: [
        if (filters.text != 'nada')
          FoundTalent(
            talent: Talent(
              id: after ?? 't0',
              about: plumber,
              verified: after != null,
            ),
            accountId: 'p-00000005',
            name: 'Paola',
            neighborhood: 'Ingenio',
          ),
      ],
      next: after == null && filters == noFilters ? 't1' : null,
    );
  }

  @override
  Future<List<Talent>> ofPerson(String accountId) async => const [
    Talent(id: 't1', about: plumber),
  ];

  @override
  Future<List<Contact>> contacts() async => all;

  @override
  Future<void> ask({
    required String talentId,
    required String message,
    required bool sharePhone,
  }) async {
    if (message.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_TALENT',
        message: 'Mensaje: escribe al menos 10 caracteres.',
      );
    }
    asked.add((talentId, message, sharePhone));
  }

  @override
  Future<void> answer(
    String contactId, {
    required bool accepted,
    required String text,
    required bool sharePhone,
  }) async {
    answered.add((contactId, accepted, sharePhone));
    all = [_contact(status: ContactStatus.accepted, phone: '+573001234567')];
  }

  @override
  Future<void> end(String contactId) async =>
      all = [_contact(status: ContactStatus.ended)];

  @override
  Future<void> result(String contactId, {required bool? done}) async =>
      all = [_contact(status: all.single.status, done: done)];
}

class _Family implements FamilyRepository {
  Family mine = const Family();
  final sent = <Object?>[];

  static final child = Minor.fromJson(const {
    'id': 'm1',
    'kind': 'PARENT',
    'status': 'CONFIRMED',
    'legalName': 'Sofía Fernanda Prueba Ejemplo',
    'birthDate': '2015-03-10',
    'attendingSince': '2019-02-03',
  });

  static final past = PastFamily.fromJson(const {
    'id': 'p1',
    'name': 'Casa de la abuela',
    'kind': null,
    'since': '2026-01-05T15:00:00Z',
    'until': '2026-10-01T15:00:00Z',
  });

  static final confirmed = Relative.fromJson(const {
    'id': 'r3',
    'name': 'Paola',
    'kind': 'STEP_PARENT',
    'status': 'CONFIRMED',
    'sent': true,
    'since': '2026-10-01T15:00:00Z',
    'change': null,
  });

  /// Something of everything, with long names.
  static final full = Family(
    relatives: const [
      Relative(
        id: 'r1',
        name: 'Paola',
        kind: TieKind.stepParent,
        confirmed: false,
        sent: false,
      ),
      Relative(
        id: 'r2',
        name: 'Luis Alberto Fernández de la Espriella',
        kind: TieKind.halfSibling,
        confirmed: true,
        sent: true,
        change: TieChange(kind: TieKind.stepSibling, sent: false),
      ),
    ],
    past: [past],
    home: const Home(
      name: 'Casa de los Pérez',
      residents: [
        Resident(id: 'h1', name: 'Ana', self: true, removable: true),
        Resident(id: 'h2', name: 'Marta', active: false, removable: true),
      ],
    ),
    invitations: const [
      HomeInvitation(id: 'i1', home: 'Casa de la abuela', by: 'Paola'),
    ],
    minors: [child],
  );

  @override
  Future<Family> read() async => mine;

  @override
  Future<void> propose(String code, TieKind kind) async {
    if (code != '00000005') {
      throw const AppFailure(
        status: 404,
        code: 'PERSON_NOT_FOUND',
        message: 'No encontramos a nadie con ese código.',
      );
    }
    sent.add((code, kind));
  }

  @override
  Future<void> answerRelative(String id, {required bool accepted}) async {
    sent.add((id, accepted));
    mine = const Family();
  }

  @override
  Future<void> bring(String minorId) async => sent.add(minorId);

  @override
  Future<void> correctRelative(String id, TieKind kind) async =>
      sent.add((id, kind));

  @override
  Future<void> answerCorrection(String id, {required bool accepted}) async =>
      sent.add(('cambio $id', accepted));

  @override
  Future<void> deletePast(String id) async {
    sent.add('borrar $id');
    mine = const Family();
  }

  @override
  Future<void> renameHome(String name) async => sent.add('nombre $name');

  @override
  Future<void> openHome(String name) async => mine = Family(
    home: Home(
      name: name,
      residents: const [
        Resident(id: 'h1', name: 'Ana', self: true, removable: true),
      ],
    ),
  );

  @override
  Future<void> removeFromHome(String residentId) async => mine = const Family();

  @override
  Future<void> declareMinor(MinorDraft draft) async => sent.add(draft.toJson());

  @override
  Future<void> endRelative(String id) async => sent.add(id);

  @override
  Future<void> invite(String code) async => sent.add(code);

  @override
  Future<void> answerInvitation(String id, {required bool accepted}) async =>
      sent.add((id, accepted));

  @override
  Future<void> withdrawMinor(String id) async => sent.add(id);
}

Contact _contact({
  ContactStatus status = ContactStatus.pending,
  String? phone,
  bool? done,
}) => Contact(
  id: 'c1',
  sent: false,
  name: 'Paola',
  talent: 'Guitarra',
  message: '¿Me enseñas a tocar?',
  status: status,
  askedAt: DateTime.utc(2026, 12, 25, 15),
  accountId: 'p-00000005',
  phone: phone,
  done: done,
  otherDone: false,
);

class _Manual implements ManualRepository {
  @override
  Future<List<Chapter>> chapters() async => [
    Chapter.fromJson({
      'title': 'Empezar',
      'topics': [
        {'title': 'Crear tu cuenta', 'text': '1. Pulsa «Ingresar».'},
      ],
    }),
  ];
}

class _Theme implements ThemeRepository {
  ThemePreference saved = ThemePreference.system;
  @override
  ThemePreference read() => saved;
  @override
  Future<void> save(ThemePreference preference) async => saved = preference;
}

class _Unlocked implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Nearby implements NearbyRepository {
  OwnNearby mine = const OwnNearby(need: NearbyNeed.home);
  final marked = <Place>[];
  final searches = <Closeness>[];

  static const shared = Place(3.4001, -76.5001);

  @override
  Future<OwnNearby> own() async => mine;

  @override
  Future<void> markHome(Place home) async {
    marked.add(home);
    mine = OwnNearby(home: home);
  }

  @override
  Future<void> forgetHome() async =>
      mine = const OwnNearby(need: NearbyNeed.home);

  @override
  Future<Neighbours> search(Closeness within) async {
    searches.add(within);
    if (within == Closeness.steps) return const Neighbours();
    return const Neighbours(
      found: [
        Neighbour(
          accountId: 'p1',
          name: 'Paola',
          neighborhood: 'Ingenio',
          point: shared,
          closeness: Closeness.steps,
        ),
        Neighbour(
          accountId: 'p2',
          name: 'Luis',
          point: shared,
          closeness: Closeness.steps,
        ),
        Neighbour(
          accountId: 'p3',
          name: 'Rosa',
          point: Place(3.404, -76.504),
          closeness: Closeness.oneKm,
        ),
      ],
      more: true,
    );
  }

  @override
  Future<Neighbours> everyone() async => const Neighbours(
    found: [
      Neighbour(
        accountId: 'p1',
        name: 'Paola',
        neighborhood: 'Meléndez',
        point: shared,
      ),
      Neighbour(accountId: 'p3', name: 'Rosa', point: Place(3.45, -76.52)),
    ],
  );

  @override
  Future<String> mapStyle({required bool dark}) async => '{}';
}

class _Visits implements VisitsRepository {
  OwnVisit? mine;
  List<AssignedVisit> waiting = [];
  final readings = <String>[];

  @override
  Future<OwnVisit?> own() async => mine;

  @override
  Future<void> ask() async => mine = const OwnVisit(assigned: false);

  @override
  Future<void> withdraw() async => mine = null;

  @override
  Future<List<AssignedVisit>> assigned() async => waiting;

  @override
  Future<HomeAddress> address(String visitId) async {
    readings.add(visitId);
    return const HomeAddress(address: 'Calle 1 # 2-3');
  }

  @override
  Future<void> finish(String visitId) async => waiting = [];
}

class _Notices implements NoticesRepository {
  @override
  Future<Inbox> inbox() async => Inbox.empty;

  @override
  Future<void> markRead(DateTime until) async {}

  @override
  Future<List<NoticeChoice>> choices() async => [];

  @override
  Future<void> choose(String topic, {required bool on}) async {}
}

class _NoPush implements PushRepository {
  @override
  Future<bool> isAvailable() async => false;
  @override
  bool get isOn => false;
  @override
  Future<bool> turnOn() async => false;
  @override
  Future<void> turnOff() async {}
  @override
  Future<void> refresh() async {}
  @override
  Stream<void> get arrivals => const Stream.empty();
  @override
  Stream<void> get openings => const Stream.empty();
}

void main() {
  late _Auth auth;
  late _Events events;
  late _Theme theme;
  late _Privacy privacy;
  late _Declarations declarations;
  late _Safety safety;
  late _Prayers prayers;
  late _Groups groups;
  late _Volunteers volunteers;
  late _Trips trips;
  late _Newcomers newcomers;
  late _Talents talents;
  late _Family family;
  late _Nearby nearby;
  late _Visits visits;
  AreaMapView? map;

  setUpAll(() => initializeDateFormatting('es_CO'));
  setUp(() {
    auth = _Auth();
    events = _Events();
    theme = _Theme();
    privacy = _Privacy();
    declarations = _Declarations();
    safety = _Safety();
    prayers = _Prayers();
    groups = _Groups();
    volunteers = _Volunteers();
    trips = _Trips();
    newcomers = _Newcomers();
    talents = _Talents();
    family = _Family();
    nearby = _Nearby();
    visits = _Visits();
    map = null;
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1220, 2712);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final overrides = <Override>[
      authRepositoryProvider.overrideWithValue(auth),
      eventsRepositoryProvider.overrideWithValue(events),
      profileRepositoryProvider.overrideWithValue(_Profile(auth)),
      themeRepositoryProvider.overrideWithValue(theme),
      privacyRepositoryProvider.overrideWithValue(privacy),
      declarationRepositoryProvider.overrideWithValue(declarations),
      safetyRepositoryProvider.overrideWithValue(safety),
      prayerRepositoryProvider.overrideWithValue(prayers),
      groupsRepositoryProvider.overrideWithValue(groups),
      volunteersRepositoryProvider.overrideWithValue(volunteers),
      tripsRepositoryProvider.overrideWithValue(trips),
      newcomersRepositoryProvider.overrideWithValue(newcomers),
      talentsRepositoryProvider.overrideWithValue(talents),
      familyRepositoryProvider.overrideWithValue(family),
      nearbyRepositoryProvider.overrideWithValue(nearby),
      visitsRepositoryProvider.overrideWithValue(visits),
      noticesRepositoryProvider.overrideWithValue(_Notices()),
      pushRepositoryProvider.overrideWithValue(_NoPush()),
      phoneLockProvider.overrideWithValue(_Unlocked()),
      areaMapProvider.overrideWithValue((view) {
        map = view;
        return const SizedBox.expand();
      }),
      manualRepositoryProvider.overrideWithValue(_Manual()),
    ];
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides,
        child: const KoinoniaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    if (find.text(text).evaluate().isEmpty) {
      // It may be above: lists only build what is near the screen.
      final list = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(list, const Offset(0, 5000));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(text), 200, scrollable: list);
    }
    // Twice: a list learns how long it is while it scrolls.
    for (var time = 0; time < 2; time++) {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
    }
    if (find.text(text).hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(
        tester.element(find.text(text)),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(NavigationBar))).brightness;

  testWidgets('a visitor signs in, chooses a name and signs out', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Ingresar');
    // The page stays where it was: the question is at the top.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo quieres que te llamemos?'), findsOneWidget);

    await tapText(tester, 'Guardar nombre');
    // The field is above its button.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu nombre.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ana');
    await tapText(tester, 'Guardar nombre');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana'), findsOneWidget);

    await tapText(tester, 'Perfil');
    await tapText(tester, 'Cerrar sesión');
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('the profile shows the roles this version knows', (tester) async {
    auth
      ..session = true
      ..account = Account.fromJson({
        'displayName': 'Esteban',
        'code': '00000010',
        'communityAccess': true,
        'roles': ['PASTOR', 'FUTURE_ROLE', 'CARE_TEAM'],
      });
    await open(tester);
    await tapText(tester, 'Perfil');
    expect(find.text('Pastor, Equipo de protección'), findsOneWidget);
    expect(find.text('Código 00000010'), findsOneWidget);
    expect(find.text('ana@ejemplo.test'), findsOneWidget);
    expect(find.byTooltip('Copiar tu código'), findsOneWidget);
  });

  testWidgets('the account that runs the platform takes no part', (
    tester,
  ) async {
    auth
      ..session = true
      ..account = Account.fromJson({
        'displayName': 'Kandres',
        'code': '00000013',
        'communityAccess': false,
        'roles': ['SUPER_ADMIN'],
      });
    await open(tester);
    expect(find.text('Cuidas la comunidad sin participar'), findsOneWidget);
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Oración'), findsOneWidget);
    expect(find.text('Talentos'), findsOneWidget);
    for (final (section, action) in const [
      ('Grupos en hogares', 'Pedir ingreso'),
      ('Voluntariado', 'Ofrecerme'),
      ('Transporte', 'Pedir cupo'),
    ]) {
      await tapText(tester, section);
      expect(find.textContaining('sin participar.'), findsOneWidget);
      expect(find.text(action), findsNothing);
      expect(find.text('Tus grupos'), findsNothing);
      await tapText(tester, 'Inicio');
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Talentos');
    expect(find.text('Tus talentos'), findsNothing);
    await tapText(tester, 'Inicio');
    expect(find.text('Todo a su tiempo'), findsNothing);
    await tapText(tester, 'Himnario');
    expect(find.byType(HymnalPage), findsOneWidget);
    expect(find.textContaining('cuenta personal'), findsNothing);
    await tapText(tester, 'Inicio');
    await tapText(tester, 'Cerca de Ti');
    expect(find.text('Paola'), findsNothing);
    await tapText(tester, 'Desbloquear');
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('2 personas'),
      200,
      scrollable: page,
    );
    expect(find.textContaining('Tu casa'), findsNothing);
    expect(map!.home, isNull);
    expect(map!.found, hasLength(2));
    expect(nearby.searches, isEmpty);
    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: page,
    );
    await tester.enterText(find.byType(TextField), 'melendez');
    await tester.pumpAndSettle();
    expect(find.text('Paola'), findsOneWidget);
    expect(find.text('Rosa'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.scrollUntilVisible(
      find.text('Alrededor de un punto'),
      -200,
      scrollable: page,
    );
    await tapText(tester, 'Alrededor de un punto');
    expect(find.textContaining('Toca un lugar del mapa'), findsOneWidget);
    expect(find.text('Paola'), findsNothing);
    map!.onPlace!(const Place(3.4, -76.5));
    await tester.pumpAndSettle();
    expect(find.text('1 persona a menos de 500 m'), findsOneWidget);
    expect(map!.area, (center: const Place(3.4, -76.5), meters: 500));
    expect(map!.found, hasLength(2));
    await tapText(tester, '100 m');
    expect(find.text('1 persona a menos de 100 m'), findsOneWidget);
    map!.onPlace!(const Place(3.3, -76.5));
    await tester.pumpAndSettle();
    expect(find.text('0 personas a menos de 100 m'), findsOneWidget);
    await tapText(tester, 'Toda la comunidad');
    expect(map!.area, isNull);
    await tapText(tester, 'Perfil');
    expect(find.text('Tu relación con la iglesia'), findsNothing);
    expect(find.text('Seguridad'), findsOneWidget);
    expect(find.text('Tus datos'), findsNothing);
    expect(find.text('Privacidad'), findsNothing);
  });

  testWidgets('an invitation verifies the account and refreshes the agenda', (
    tester,
  ) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    expect(find.text('Tu relación con la iglesia'), findsOneWidget);
    expect(find.text('Tus roles'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Usar invitación'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final field = find.descendant(
      of: find.byType(InvitationForm),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'nada');
    await tapText(tester, 'Usar invitación');
    expect(find.text('Esta invitación no es válida.'), findsOneWidget);

    final before = events.reads;
    await tester.enterText(field, 'ABCD-1234-EFGH-5678');
    await tapText(tester, 'Usar invitación');
    expect(find.byType(InvitationForm), findsNothing);
    expect(find.text('Ya eres parte de la comunidad'), findsOneWidget);
    // Hidden pages wait: the agenda is read again when someone looks at it.
    await tapText(tester, 'Inicio');
    expect(events.reads, before + 1);
  });

  testWidgets('a privileged role asks for the second factor once', (
    tester,
  ) async {
    auth
      ..session = true
      ..account = _secretary(secondFactorNeeded: true);
    await open(tester);
    await tapText(tester, 'Confirmar con un código');
    expect(find.text('Confirma que eres tú'), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ximena'), findsOneWidget);
  });

  testWidgets('a new password closes everything and signs in again', (
    tester,
  ) async {
    Future<void> change() async {
      await tapText(tester, 'Cambiar contraseña');
      expect(find.textContaining('Se cierran todas'), findsOneWidget);
      await tapText(tester, 'Cerrar todo y continuar');
      expect(find.byType(AlertDialog), findsNothing);
    }

    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await change();
    expect(auth.passwords, 1);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    // Who closes the page of the provider has to sign in.
    auth.passwordChanged = false;
    await change();
    expect(find.text('Cerrar sesión'), findsNothing);
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('a person deletes their account and recovers it', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Borrar mi cuenta');
    final confirm = find.widgetWithText(FilledButton, 'Borrar mi cuenta');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'borrar',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Pediste borrar tu cuenta.'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    await tapText(tester, 'Recuperar mi cuenta');
    expect(find.text('Pediste borrar tu cuenta.'), findsNothing);
    expect(find.text('Borrar mi cuenta'), findsOneWidget);
  });

  testWidgets('a suspended account sees why and can still sign out', (
    tester,
  ) async {
    auth
      ..session = true
      ..failure = const AppFailure(
        status: 403,
        code: 'ACCOUNT_NOT_ACTIVE',
        message: 'Tu cuenta no está activa.',
      );
    await open(tester);
    expect(find.text('Tu cuenta no está activa.'), findsOneWidget);
    await tapText(tester, 'Perfil');
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('the theme follows the device until one is chosen', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await open(tester);
    expect(shown(tester), Brightness.dark);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Claro');
    expect(shown(tester), Brightness.light);
    expect(theme.saved, ThemePreference.light);
    await tapText(tester, 'Usar tema del dispositivo');
    expect(shown(tester), Brightness.dark);
  });

  testWidgets('every text uses the app typeface', (tester) async {
    await open(tester);
    final families = {
      for (final text in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(Scaffold),
          matching: find.byType(RichText),
        ),
      ))
        if (text.text.toPlainText().contains(RegExp('[a-z]')))
          text.text.style?.fontFamily,
    };
    expect(families, {'DM Sans'});
  });

  testWidgets('data is asked only after giving permission', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Tus datos');
    expect(find.text('Teléfono'), findsNothing);
    await tapText(tester, 'Guardar mis datos');
    expect(privacy.versions, [1]);

    await tester.enterText(find.byType(TextField).first, '1');
    await tapText(tester, 'Guardar mis datos');
    expect(find.text('Revisa el teléfono.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '3001234567');
    await tapText(tester, 'Guardar mis datos');
    expect(privacy.saved?.phone, '3001234567');

    // The form closes and what was kept is on the screen.
    expect(find.text('Datos guardados').hitTestable(), findsOneWidget);
    expect(find.text('3001234567').hitTestable(), findsOneWidget);
    expect(find.text('Guardar mis datos'), findsNothing);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);

    await tapText(tester, 'Editar mis datos');
    expect(find.text('Datos guardados'), findsNothing);
    await tapText(tester, 'Volver');
    expect(find.text('Editar mis datos'), findsOneWidget);
  });

  testWidgets('someone the church registered reviews their data once', (
    tester,
  ) async {
    auth.session = true;
    privacy.official = const OfficialRecord(
      legalName: 'Ana Prueba',
      membership: 'Miembro',
      neighborhood: 'Belén',
      age: 36,
      ageGroup: 'adultez',
      yearsAsMember: 0,
      reviewed: false,
      version: 1,
    );
    await open(tester);
    await tapText(tester, 'Revisar mis datos');
    expect(find.text('36 años (adultez)'), findsOneWidget);
    expect(find.text('Menos de un año'), findsOneWidget);

    await tapText(tester, 'Cambiar barrio u ocupación');
    await tester.enterText(find.byType(TextField).at(1), 'x');
    await tapText(tester, 'Guardar');
    expect(find.text('Otra persona cambió estos datos.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'Docente');
    await tapText(tester, 'Guardar');
    expect(find.text('Datos guardados').hitTestable(), findsOneWidget);
    expect(find.text('Docente'), findsOneWidget);
    expect(find.text('Mis datos están bien'), findsNothing);

    await tapText(tester, 'Inicio');
    expect(find.text('Revisa tus datos'), findsNothing);
  });

  testWidgets('a person asks the church to verify the account', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Pedir la verificación');
    expect(find.text('Enviar a la iglesia'), findsNothing);
    await tapText(tester, 'Guardar mis datos');

    await tester.enterText(find.byType(TextField).first, 'Ana Prueba');
    await tapText(tester, 'Soy miembro');
    await tapText(tester, 'Enviar a la iglesia');
    expect(find.text('Escribe tu fecha de nacimiento.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1996'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('ACEPTAR'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Enviar a la iglesia');
    expect(find.text('Recibimos tus datos').hitTestable(), findsOneWidget);
    expect(declarations.sent?.content.legalName, 'Ana Prueba');
    expect(declarations.sent?.content.relation, Relation.member);

    await tapText(tester, 'Corregir mis datos');
    await tapText(tester, 'Volver');
    await tapText(tester, 'Retirar la solicitud');
    await tapText(tester, 'Borrar y retirar');
    expect(declarations.sent, isNull);
    expect(find.text('Enviar a la iglesia'), findsOneWidget);
  });

  testWidgets('a rejected request is answered and fits at double size', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.session = true;
    privacy.given.add(Purpose.personalData);
    declarations.sent = SentDeclaration(
      content: Declaration(
        legalName: 'Ana Prueba',
        birthDate: DateTime(1990, 4, 5),
        attendingSince: DateTime(2020),
      ),
      sentOn: DateTime.utc(2026, 12, 25),
      rejected: true,
      answer: 'Acércate a la oficina con tu documento.',
    );
    await open(tester);
    await tapText(tester, 'Leer la respuesta');
    expect(find.textContaining('Acércate a la oficina'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Borrar la fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Borrar la fecha'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Enviar a la iglesia');
    expect(declarations.sent?.rejected, isFalse);
    expect(declarations.sent?.content.attendingSince, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('everything starts off and deleting asks first', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Privacidad');
    for (final item in tester.widgetList<Switch>(find.byType(Switch))) {
      expect(item.value, isFalse);
    }
    await tapText(tester, 'Mostrar mi perfil');
    expect(privacy.given, isEmpty);
    await tapText(tester, 'Guardar mis datos');
    expect(privacy.given, {Purpose.personalData});
    await tapText(tester, 'Guardar mis datos');
    await tapText(tester, 'Volver');
    expect(privacy.given, isNotEmpty);
    await tapText(tester, 'Guardar mis datos');
    await tapText(tester, 'Borrar y desactivar');
    expect(privacy.given, isEmpty);
    await tapText(tester, 'Leer la política de datos');
    expect(find.text('Tus derechos'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsWidgets);
  });

  testWidgets('the manual opens one chapter at a time, in small text', (
    tester,
  ) async {
    auth.session = true;
    await open(tester);
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tapText(tester, 'Manual de usuario');
    expect(find.text('1. Pulsa «Ingresar».'), findsNothing);
    await tapText(tester, 'Empezar');
    final text = tester.widget<Text>(find.text('1. Pulsa «Ingresar».'));
    expect(text.style?.fontSize, 13);
  });

  testWidgets('the privacy pages fit with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.session = true;
    privacy.given.addAll(Purpose.values);
    await open(tester);
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    for (final page in ['Tus datos', 'Privacidad']) {
      await tapText(tester, page);
      for (var step = 0; step < 16; step++) {
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(
        find.text(
          page == 'Tus datos' ? 'Enviar solicitud' : 'Así te ve la comunidad',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  Future<void> visit(WidgetTester tester, String path) async {
    final context = tester.element(find.text('Perfil').first);
    unawaited(GoRouter.of(context).push(path));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
  }

  testWidgets('a report is sent and its answer is read', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Seguridad');
    await tapText(tester, 'Hacer una denuncia');
    expect(find.textContaining('123'), findsOneWidget);
    await tapText(tester, 'Enviar denuncia');
    expect(find.text('Elige qué pasó.'), findsOneWidget);
    await tapText(tester, 'Pide dinero o parece una estafa');
    await tapText(tester, 'Enviar denuncia');
    expect(find.textContaining('al menos 10'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Me pidió dinero');
    await tapText(tester, 'El equipo, menos los pastores');
    await tapText(tester, 'Enviar denuncia');
    expect(safety.sent.single.category, ReportCategory.fraud);
    expect(safety.sent.single.avoid, Avoid.pastors);
    expect(find.text('Respuesta: Ya hablamos con la persona'), findsOneWidget);
  });

  testWidgets('a person is blocked from their profile and unblocked', (
    tester,
  ) async {
    auth.session = true;
    await open(tester);
    await visit(tester, '/perfil/personas/p-00000005');
    expect(find.textContaining('no garantiza cómo actúa'), findsOneWidget);
    await tapText(tester, 'Bloquear');
    expect(safety.apart, isEmpty);
    await tapText(tester, 'Sí, bloquear');
    expect(safety.apart, {'p-00000005'});
    await tapText(tester, 'Desbloquear');
    expect(safety.apart, isEmpty);
    expect(find.text('No has bloqueado a nadie.'), findsOneWidget);
  });

  testWidgets('nobody reports or blocks themselves', (tester) async {
    auth.session = true;
    await open(tester);
    await visit(tester, '/perfil/personas/p-4ab37c9d');
    expect(find.text('Plomería'), findsOneWidget);
    expect(find.text('Pedir contacto'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.textContaining('Así te ve la comunidad'), findsOneWidget);
    expect(find.text('Denunciar'), findsNothing);
  });

  testWidgets('the safety pages fit with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.session = true;
    safety.apart.add('p-00000005');
    await open(tester);
    for (final path in [
      '/perfil/personas/p-00000005',
      '/perfil/seguridad/denunciar?de=p-00000005',
    ]) {
      await visit(tester, path);
      for (var step = 0; step < 16; step++) {
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  void enterAsMember() => auth
    ..session = true
    ..account = const Account(
      displayName: 'Ana',
      code: '4AB37C9D',
      communityAccess: true,
    );

  testWidgets('a place in an event is taken and given back', (tester) async {
    enterAsMember();
    events
      ..spots = 1
      ..need = SignUpNeed.consent;
    await open(tester);
    await tapText(tester, 'Agenda');
    expect(find.text('Queda 1 cupo.'), findsOneWidget);
    await tapText(tester, 'Inscribirme');
    expect(events.signedUp, isFalse);
    expect(find.text('Ir a Privacidad'), findsOneWidget);
    events.need = null;
    await tapText(tester, 'Inscribirme');
    expect(find.text('Ya te inscribiste'), findsOneWidget);
    expect(find.text('Ir a Privacidad'), findsNothing);
    await tapText(tester, 'Ya no voy');
    expect(events.signedUp, isFalse);
    expect(find.text('Inscribirme'), findsOneWidget);
  });

  testWidgets('a full event offers no place, and a visitor signs in', (
    tester,
  ) async {
    events.spots = 0;
    await open(tester);
    await tapText(tester, 'Agenda');
    expect(find.text('Ya no quedan cupos.'), findsOneWidget);
    expect(find.text('Ingresar para inscribirte'), findsNothing);
    events.spots = 3;
    await tester.fling(find.byType(ListView).first, const Offset(0, 400), 900);
    await tester.pumpAndSettle();
    expect(find.text('Ingresar para inscribirte'), findsOneWidget);
  });

  testWidgets('one talent is reported from the profile', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/talentos/personas/p-00000005');
    await tapText(tester, 'Denunciar este talento');
    expect(find.textContaining('por su talento «'), findsOneWidget);
    await tapText(tester, 'Pide dinero o parece una estafa');
    await tester.enterText(find.byType(TextField).last, 'Me pidió dinero');
    await tapText(tester, 'Enviar denuncia');
    expect(safety.sent.single.accountId, 'p-00000005');
    expect(safety.sent.single.talentId, 't1');
  });

  testWidgets('talents appear once the church verified the account', (
    tester,
  ) async {
    auth.session = true;
    await open(tester);
    expect(find.text('Talentos'), findsNothing);
    await visit(tester, '/talentos/contactos');
    expect(find.textContaining('cuando la iglesia verifica'), findsOneWidget);
    expect(talents.searches, isEmpty);
  });

  testWidgets('a talent is found and its owner is asked for contact', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await tapText(tester, 'Talentos');
    expect(find.textContaining('no lo ha comprobado'), findsOneWidget);
    await tapText(tester, 'Ver más');
    expect(find.text('Documento revisado por la iglesia'), findsOneWidget);
    expect(find.text('Ver más'), findsNothing);

    await tapText(tester, 'Más filtros');
    await tapText(tester, 'Todas');
    await tester.tap(find.text('Música').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Buscar');
    expect(talents.searches.last.$1.category, TalentCategory.music);

    await tapText(tester, 'Paola, barrio Ingenio');
    await tapText(tester, 'Pedir contacto');
    await tapText(tester, 'Enviar solicitud');
    expect(find.textContaining('al menos 10'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Tengo una gotera');
    await tapText(tester, 'Enviar solicitud');
    expect(talents.asked, [('t1', 'Tengo una gotera', false)]);
    expect(find.textContaining('Enviamos tu solicitud'), findsOneWidget);
  });

  testWidgets('a search without results says what to do', (tester) async {
    enterAsMember();
    await open(tester);
    await tapText(tester, 'Talentos');
    await tester.enterText(find.byType(TextField), 'nada');
    await tapText(tester, 'Buscar');
    expect(find.textContaining('con esos filtros'), findsOneWidget);
  });

  testWidgets('someone who waits is answered from home', (tester) async {
    enterAsMember();
    talents.all = [_contact()];
    await open(tester);
    expect(find.text('Una persona quiere hablar contigo'), findsOneWidget);
    await tapText(tester, 'Ver y responder');
    await tapText(tester, 'Aceptar');
    await tapText(tester, 'Compartir mi teléfono');
    await tapText(tester, 'Aceptar contacto');
    expect(talents.answered, [('c1', true, true)]);
    expect(find.text('+573001234567'), findsOneWidget);
    expect(find.textContaining('Paola dice que no se hizo'), findsOneWidget);
    await tapText(tester, 'Sí se hizo');
    expect(talents.all.single.done, isTrue);
    await tapText(tester, 'Sí se hizo');
    expect(talents.all.single.done, isNull);
    await tapText(tester, 'Terminar contacto');
    await tapText(tester, 'Sí, terminar');
    expect(find.text('Contacto terminado'), findsOneWidget);
    expect(find.text('+573001234567'), findsNothing);
    await tapText(tester, 'Inicio');
    expect(find.text('Una persona quiere hablar contigo'), findsNothing);
  });

  testWidgets('a prayer request is kept in a private list', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/oracion');
    expect(find.text('Alguien de la comunidad'), findsOneWidget);
    await tapText(tester, 'Guardar en mi lista');
    expect(prayers.kept, {'p1'});
    await tapText(tester, 'Mi lista');
    expect(find.text('Por mi trabajo'), findsOneWidget);
    await tapText(tester, 'En mi lista');
    expect(find.textContaining('Tu lista está vacía'), findsOneWidget);
    await tapText(tester, 'Todas');
    await tapText(tester, 'Pedir revisión');
    expect(prayers.flagged, isEmpty);
    await tapText(tester, 'Sí, pedir revisión');
    expect(prayers.flagged, ['p1']);
    await tapText(tester, 'Recordarme los lunes');
    expect(prayers.reminded, isTrue);
  });

  testWidgets('a request is written once someone is chosen to read it', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/oracion/mias');
    await tapText(tester, 'Escribir una petición');
    await tester.enterText(find.byType(TextField), 'Por mi salud');
    await tapText(tester, 'Guardar');
    expect(find.text('Elige quién puede leerla.'), findsOneWidget);
    await tapText(tester, 'Elige una opción');
    await tester.tap(find.text('Los pastores').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'No mostrar mi nombre');
    await tapText(tester, 'Guardar');
    expect(prayers.mine.single.about.toJson(), {
      'audience': 'PASTORS',
      'groupId': null,
      'anonymous': true,
      'text': 'Por mi salud',
      'thanks': '',
    });
    expect(find.text('Los pastores aún no la leen'), findsOneWidget);
    await tapText(tester, 'Borrar');
    expect(prayers.mine, hasLength(1));
    await tapText(tester, 'Sí, borrar');
    expect(find.text('Todavía no has escrito ninguna.'), findsOneWidget);
  });

  testWidgets('a member asks to join, and says something to the leader', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos');
    expect(find.textContaining('Centro. Jueves, 7:30'), findsOneWidget);
    await tapText(tester, 'Pedir ingreso');
    await tester.enterText(find.byType(TextField), 'Hola');
    await tapText(tester, 'Enviar solicitud');
    expect(groups.sent, ['Hola']);
    expect(find.textContaining('Ya pediste ingreso'), findsOneWidget);
  });

  testWidgets('groups say what is missing before joining', (tester) async {
    groups.need = GroupNeed.adult;
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos');
    expect(find.text('Pedir ingreso'), findsNothing);
    expect(find.text('Ir a Tus datos'), findsOneWidget);
    await visit(tester, '/inicio/grupos/mios');
    expect(find.text('Proponer un grupo'), findsNothing);
  });

  testWidgets('a group is proposed in the home of someone else', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    await tapText(tester, 'Proponer un grupo');
    Future<void> write(String label, String text) async {
      final field = find.byWidgetPredicate(
        (each) => each is LabeledField && each.label == label,
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
    }

    await write('Nombre del grupo', 'Grupo Sur');
    await write('De qué se trata', 'Oramos');
    await write('Barrio', 'Sur');
    await tapText(tester, 'Enviar propuesta');
    expect(find.textContaining('Elige el día y la hora'), findsOneWidget);
    await tapText(tester, 'Elige un día');
    await tester.tap(find.text('Viernes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.schedule_outlined));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(
        MaterialLocalizations.of(
          tester.element(find.byType(TimePickerDialog)),
        ).okButtonLabel,
      ),
    );
    await tester.pumpAndSettle();
    await write('Tu dirección', 'Calle falsa 123');
    await tapText(tester, 'En casa de otra persona');
    await tapText(tester, 'Enviar propuesta');
    expect(find.text('Escribe el código de esa persona.'), findsOneWidget);
    await write('Código de esa persona', '0000AAAA');
    await tapText(tester, 'Enviar propuesta');
    expect(groups.sent, [
      {
        'name': 'Grupo Sur',
        'about': 'Oramos',
        'zone': 'Sur',
        'day': 'FRIDAY',
        'time': '19:00',
        'rhythm': 'EVERY_WEEK',
        'capacity': 10,
        'hostCode': '0000AAAA',
        'place': '',
      },
    ]);
  });

  testWidgets('only the host says yes, with their own address', (tester) async {
    groups.mine = [
      _Groups.group(
        state: GroupState.proposed,
        hosting: true,
        hostAgreed: false,
      ),
    ];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    await tapText(tester, 'Sí, recibirlo en mi casa');
    expect(groups.sent, isEmpty);
    await tester.enterText(find.byType(TextField), 'Calle 9');
    await tapText(tester, 'Sí, recibirlo en mi casa');
    expect(groups.sent, ['Calle 9']);
    expect(find.text('Dirección: Calle 9'), findsOneWidget);
    await tapText(tester, 'Dejar de recibirlo');
    await tapText(tester, 'Sí, dejar de recibirlo');
    expect(find.text('Dirección: Calle 9'), findsNothing);
  });

  testWidgets('the leader answers, and a member leaves', (tester) async {
    groups.mine = [_Groups.group(leading: true, waiting: 1)];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    expect(find.text('1 persona espera tu respuesta'), findsOneWidget);
    await tapText(tester, 'Personas del grupo');
    expect(find.text('Vivo cerca'), findsOneWidget);
    await tapText(tester, 'Aceptar');
    expect(groups.sent, [('a1', true)]);

    groups.mine = [
      _Groups.group(status: MemberStatus.inside, place: 'Calle 9'),
    ];
    await visit(tester, '/inicio');
    await visit(tester, '/inicio/grupos/mios');
    expect(find.text('Dirección: Calle 9'), findsOneWidget);
    await tapText(tester, 'Salir del grupo');
    await tapText(tester, 'Sí, salir');
    expect(find.text('Todavía no estás en ningún grupo.'), findsOneWidget);
  });

  testWidgets('the WhatsApp group is for who is in, and the leader sets it', (
    tester,
  ) async {
    const link = 'https://chat.whatsapp.com/ABCDEF123456';
    groups.mine = [_Groups.group(status: MemberStatus.inside, chat: link)];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    expect(find.text('Abrir en WhatsApp'), findsOneWidget);
    expect(find.text('Grupo de WhatsApp'), findsNothing);

    groups.mine = [_Groups.group(leading: true)];
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await visit(tester, '/inicio/grupos/mios');
    expect(find.text('Abrir en WhatsApp'), findsNothing);
    await tapText(tester, 'Grupo de WhatsApp');
    await tester.enterText(find.byType(TextField), link);
    await tapText(tester, 'Guardar');
    expect(groups.sent, [link]);
  });

  testWidgets('someone offers themselves, and only who serves sees WhatsApp', (
    tester,
  ) async {
    Service service(
      String id, {
      OfferStatus? status,
      ServiceAbout? about,
      Risk risk = Risk.none,
    }) => Service(
      id: id,
      about: about ?? _Volunteers.about,
      ministry: 'Alabanza',
      leaders: const ['Lucía'],
      risk: risk,
      spots: 2,
      receives: true,
      status: status,
    );
    volunteers.services = [service('s1', risk: Risk.minors)];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/voluntariado');
    expect(find.text('Pedir voluntarios'), findsNothing);
    expect(find.text('Entrevista hecha'), findsOneWidget);
    expect(find.text('Abrir en WhatsApp'), findsNothing);
    await tapText(tester, 'Ofrecerme');
    expect(
      find.textContaining('un pastor hablará primero contigo'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Canto');
    await tapText(tester, 'Enviar');
    expect(volunteers.sent, ['Canto']);

    volunteers
      ..sent.clear()
      ..services = [
        service(
          's2',
          status: OfferStatus.assigned,
          about: ServiceAbout(
            title: 'Café',
            tasks: 'Servir el café',
            schedule: 'Domingos',
            place: 'Sede',
            capacity: 2,
            until: DateTime(2027, 2),
            chat: 'https://chat.whatsapp.com/ABCDEF123456',
          ),
        ),
      ];
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await visit(tester, '/inicio/voluntariado');
    expect(find.text('Estás sirviendo aquí'), findsOneWidget);
    expect(find.text('Abrir en WhatsApp'), findsOneWidget);
    await tapText(tester, 'Dejar de servir aquí');
    await tapText(tester, 'Sí, dejar de servir');
    expect(volunteers.sent, ['leave s2']);
  });

  testWidgets('a ministry leader asks for people and answers them', (
    tester,
  ) async {
    volunteers
      ..organized = [
        OrganizedService(
          id: 's1',
          about: _Volunteers.about,
          ministry: 'Alabanza',
          risk: Risk.minors,
          state: ServiceState.open,
          assigned: 1,
          waiting: 1,
          version: 4,
        ),
      ]
      ..offered = [
        for (final (id, cleared) in [('a1', false), ('a2', true)])
          Volunteer(
            accountId: id,
            name: 'Persona $id',
            code: '0000BETO',
            status: OfferStatus.asked,
            cleared: cleared,
            since: DateTime.utc(2026, 12, 27, 15),
          ),
      ];
    auth
      ..session = true
      ..account = Account.fromJson({
        'displayName': 'Lucía',
        'code': '00000007',
        'communityAccess': true,
        'organizesService': true,
        'roles': ['MINISTRY_LEADER'],
      });
    await open(tester);
    await visit(tester, '/inicio/voluntariado');
    await tapText(tester, 'Pedir voluntarios');
    expect(find.text('1 persona espera tu respuesta'), findsOneWidget);
    await tapText(tester, 'Cancelar el servicio');
    await tester.enterText(find.byType(TextField), 'Se aplazó');
    await tapText(tester, 'Sí, cancelar');
    await tapText(tester, 'Personas');
    // Nobody is accepted for a delicate task without a pastor.
    expect(find.text('Aceptar'), findsOneWidget);
    expect(find.textContaining('Falta que un pastor autorice'), findsOneWidget);
    await tapText(tester, 'Aceptar');
    expect(volunteers.sent, ['cancel Se aplazó', ('a2', true)]);

    await visit(tester, '/inicio/voluntariado/pedir');
    await tester.tap(find.widgetWithText(FilledButton, 'Pedir voluntarios'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Publicar');
    expect(find.text('Elige si es una tarea delicada.'), findsOneWidget);
  });

  testWidgets('someone asks for a place, and once confirmed sees where', (
    tester,
  ) async {
    trips.current = TripBoard(trips: [_Trips.trip()]);
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/transporte');
    expect(find.text('Punto de encuentro'), findsNothing);
    expect(find.textContaining('un pastor debe autorizarte'), findsOneWidget);
    await tapText(tester, 'Pedir cupo');
    await tester.enterText(find.byType(TextField).last, 'Voy con mi hija');
    await tapText(tester, 'Enviar');
    expect(trips.sent, [(1, '', 'Voy con mi hija')]);

    trips
      ..sent.clear()
      ..current = TripBoard(trips: [_Trips.trip(status: SeatStatus.confirmed)]);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await visit(tester, '/inicio/transporte');
    expect(find.text('Portería de Unicentro'), findsOneWidget);
    expect(find.text('Llamar al +573001234567'), findsOneWidget);
    expect(find.text('Cómo llegar'), findsOneWidget);
    await tapText(tester, 'Ya no voy');
    await tapText(tester, 'Sí, ya no voy');
    expect(trips.sent, ['leave']);
  });

  testWidgets('nobody travels without the consent', (tester) async {
    trips.current = TripBoard(
      trips: [_Trips.trip()],
      need: VolunteerNeed.consent,
    );
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/transporte');
    expect(
      find.textContaining('Para viajar con otras personas, primero'),
      findsOneWidget,
    );
    expect(find.text('Pedir cupo'), findsNothing);
  });

  testWidgets('a driver changes the trip, confirms people and ends it', (
    tester,
  ) async {
    trips
      ..current = TripBoard(
        trips: [_Trips.trip(own: true, waiting: 1)],
        driving: true,
        events: [
          Destination(
            id: 'e1',
            title: 'Vigilia',
            startsAt: DateTime.utc(2099, 2, 1, 0, 30),
          ),
        ],
      )
      ..going = const [
        Passenger(
          accountId: 'a1',
          name: 'Camilo',
          code: '0000BETO',
          places: 2,
          status: SeatStatus.asked,
        ),
      ];
    enterAsMember();
    await open(tester);
    tester.view.physicalSize = const Size(1220, 9000);
    await visit(tester, '/inicio/transporte');
    await tapText(tester, 'Cambiar');
    await tapText(tester, 'Guardar cambios');
    expect(trips.sent, [(4, '2099-01-04T09:00', 'Portería de Unicentro')]);
    trips.sent.clear();
    await tapText(tester, 'El viaje terminó');
    await tapText(tester, 'Sí, terminó');
    await tapText(tester, 'Ofrecer mi carro');
    await tapText(tester, 'Publicar');
    expect(find.text('Elige el encuentro.'), findsOneWidget);
    await tapText(tester, 'Personas');
    expect(find.text('Pide 2 cupos'), findsOneWidget);
    await tapText(tester, 'Confirmar');
    expect(trips.sent, ['close', ('a1', true)]);
  });

  testWidgets('each one says whether they go, and may take it back', (
    tester,
  ) async {
    groups
      ..mine = [_Groups.group(status: MemberStatus.inside)]
      ..agenda = MeetingAgenda(
        member: true,
        meetings: [Meeting(day: DateTime(2099), time: '19:30')],
      );
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    await tapText(tester, 'Reuniones');
    expect(find.text('Jueves, 1 de enero'), findsOneWidget);
    expect(find.text('Cambiar'), findsNothing);
    await tapText(tester, 'Voy a ir');
    await tapText(tester, 'Quitar mi respuesta');
    expect(groups.sent, [true, null]);
    expect(find.text('Quitar mi respuesta'), findsNothing);
  });

  testWidgets('the leader cancels a meeting, and reads who goes', (
    tester,
  ) async {
    final day = DateTime(2099);
    groups
      ..mine = [_Groups.group(leading: true)]
      ..agenda = MeetingAgenda(
        leading: true,
        meetings: [
          Meeting(
            day: day,
            time: '19:30',
            topic: 'Salmo 23',
            replies: const MeetingReplies(going: ['Beto', 'Carla']),
          ),
        ],
      );
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios/g1/reuniones');
    expect(find.text('Van 2: Beto, Carla'), findsOneWidget);
    expect(find.text('Voy a ir'), findsNothing);
    await tapText(tester, 'Cancelar reunión');
    expect(groups.sent, isEmpty);
    await tapText(tester, 'Sí, cancelarla');
    expect(groups.sent.single.toString(), contains('cancelled: true'));
    await tapText(tester, 'Agregar una reunión');
    await tapText(tester, 'Guardar');
    expect(find.text('Elige la fecha y la hora.'), findsOneWidget);
    expect(groups.sent, hasLength(1));
  });

  testWidgets('a paused group has no meetings and says why to its leader', (
    tester,
  ) async {
    groups.mine = [_Groups.group(leading: true, pausedWhy: 'Falta alguien')];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/grupos/mios');
    expect(
      find.text('La iglesia lo suspendió por ahora: Falta alguien'),
      findsOneWidget,
    );
    expect(find.text('Reuniones'), findsNothing);
  });

  testWidgets('a request is shared with one group', (tester) async {
    prayers.shareable = const [PrayerGroup(id: 'g1', name: 'Norte')];
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/oracion/mias');
    await tapText(tester, 'Escribir una petición');
    await tapText(tester, 'Elige una opción');
    await tester.tap(find.text('Mi grupo: Norte').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Nadie la revisa antes'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Por mi mamá');
    await tapText(tester, 'Guardar');
    expect(prayers.mine.single.about.toJson(), {
      'audience': 'GROUP',
      'groupId': 'g1',
      'anonymous': false,
      'text': 'Por mi mamá',
      'thanks': '',
    });
  });

  testWidgets('an area is explored from its card', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/talentos');
    await tapText(tester, 'Música');
    expect(talents.searches.last.$1.category, TalentCategory.music);
    await tapText(tester, 'Ver todo');
    expect(talents.searches.last.$1, noFilters);
  });

  testWidgets('the name of the profile is changed when asked to', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/perfil');
    expect(find.text('Guardar nombre'), findsNothing);
    await tester.tap(find.byTooltip('Cambiar tu nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Olga');
    await tapText(tester, 'Guardar nombre');
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Guardar nombre'), findsNothing);
    expect(find.text('Olga'), findsOneWidget);
  });

  testWidgets('changing the name can be left without saving', (tester) async {
    enterAsMember();
    await open(tester);
    await tapText(tester, 'Perfil');
    Future<void> edit() async {
      await tester.tap(find.byTooltip('Cambiar tu nombre'));
      await tester.pumpAndSettle();
      expect(find.text('Guardar nombre'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Olga');
    }

    Future<void> expectClosed() async {
      await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Guardar nombre'), findsNothing);
      expect(find.text('Olga'), findsNothing);
      expect(find.byTooltip('Cambiar tu nombre'), findsOneWidget);
    }

    await edit();
    await tapText(tester, 'Volver');
    await expectClosed();

    await edit();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await expectClosed();

    await edit();
    await tapText(tester, 'Agenda');
    await tapText(tester, 'Perfil');
    await expectClosed();

    await edit();
    await tapText(tester, 'Seguridad');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await expectClosed();
  });

  testWidgets('a person writes, proves and deletes a talent', (tester) async {
    auth.session = true;
    await open(tester);
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Tus talentos');
    expect(find.textContaining('Ahora nadie'), findsOneWidget);
    await tapText(tester, 'Agregar');
    await tapText(tester, 'Guardar');
    expect(find.text('Elige qué es y de qué área.'), findsOneWidget);
    // The hint lets the touch reach the field.
    await tester.tap(find.text('Elige una opción').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oficio').last);
    await tester.pumpAndSettle();
    // The hint lets the touch reach the field.
    await tester.tap(find.text('Elige una opción').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cocina').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Panadería');
    await tapText(tester, 'Guardar');
    expect(find.text('Panadería'), findsOneWidget);
    await tapText(tester, 'Pedir comprobación');
    await tapText(tester, 'Pedirla');
    expect(find.textContaining('Llévalo a la secretaría'), findsOneWidget);
    await tapText(tester, 'Borrar');
    await tapText(tester, 'Sí, borrar');
    expect(find.textContaining('Todavía no has agregado'), findsOneWidget);
  });

  testWidgets('the talents pages fit with text at double size', (tester) async {
    family.mine = _Family.full;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    enterAsMember();
    talents
      ..all = [_contact(status: ContactStatus.accepted, phone: '+573001234567')]
      ..mine = const OwnTalents(
        shown: true,
        talents: [OwnTalent(id: 't1', about: _Talents.plumber, version: 1)],
      );
    await open(tester);
    Future<void> scroll() async {
      for (var step = 0; step < 10; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }

    await tester.tap(find.byIcon(Icons.handshake_outlined));
    await tester.pumpAndSettle();
    await tapText(tester, 'Más filtros');
    await scroll();
    for (final (path, action) in [
      ('/talentos/contactos', 'Terminar contacto'),
      ('/talentos/tuyos', 'Agregar'),
      ('/talentos/personas/p-00000005', 'Pedir contacto'),
      ('/perfil/familia', 'Agregar menor'),
    ]) {
      GoRouter.of(tester.element(find.byType(NavigationBar))).go(path);
      await tester.pumpAndSettle();
      await tapText(tester, action);
      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Volver');
      }
      await scroll();
    }
  });

  testWidgets('someone confirms who is family from the notice at home', (
    tester,
  ) async {
    enterAsMember();
    family.mine = Family(relatives: [_Family.full.relatives.first]);
    await open(tester);
    expect(
      find.text('Tienes una solicitud de familia u hogar'),
      findsOneWidget,
    );
    await tapText(tester, 'Ver y responder');
    expect(
      find.text('Dice que para ti es: Padrastro o madrastra'),
      findsOneWidget,
    );
    await tapText(tester, 'Confirmar');
    expect(family.sent, [('r1', true)]);
    expect(find.text('Paola'), findsNothing);
  });

  testWidgets('a tie is corrected and what ended is deleted', (tester) async {
    tester.view.physicalSize = const Size(1220, 9000);
    addTearDown(tester.view.resetPhysicalSize);
    enterAsMember();
    family.mine = Family(
      relatives: [_Family.confirmed],
      home: _Family.full.home,
      past: [_Family.past],
    );
    await open(tester);
    await visit(tester, '/perfil/familia');
    expect(find.text('Desde el 1 de octubre de 2026'), findsOneWidget);
    await tapText(tester, 'Corregir');
    await tapText(tester, 'Pedir que confirme');
    expect(find.text('Elige el parentesco correcto.'), findsOneWidget);
    final chosen = find.text('Padrastro o madrastra').last;
    await tester.ensureVisible(chosen);
    await tester.pumpAndSettle();
    await tester.tap(chosen);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hijastro o hijastra').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Pedir que confirme');
    expect(family.sent, [('r3', TieKind.stepChild)]);
    await tapText(tester, 'Cambiar el nombre');
    await tapText(tester, 'Guardar');
    expect(family.sent.last, 'nombre Casa de los Pérez');
    expect(
      find.text('Del 5 de enero de 2026 al 1 de octubre de 2026'),
      findsOneWidget,
    );
    await tapText(tester, 'Borrar');
    await tapText(tester, 'Sí, borrar');
    expect(family.sent.last, 'borrar p1');
    expect(find.text('Lo que terminó'), findsNothing);
  });

  testWidgets('a correction from the other person is answered', (tester) async {
    enterAsMember();
    family.mine = Family(relatives: [_Family.full.relatives.last]);
    await open(tester);
    expect(
      find.text('Tienes una solicitud de familia u hogar'),
      findsOneWidget,
    );
    await tapText(tester, 'Ver y responder');
    await tapText(tester, 'Confirmar cambio');
    expect(family.sent, [('cambio r2', true)]);
  });

  testWidgets('a relative is asked for by code', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/perfil/familia');
    await tapText(tester, 'Agregar familiar');
    await tapText(tester, 'Pedir que confirme');
    expect(find.textContaining('Escribe el código'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nadie');
    await tapText(tester, 'Elige una opción');
    await tester.tap(find.text('Cónyuge').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Pedir que confirme');
    expect(find.textContaining('No encontramos a nadie'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '00000005');
    await tapText(tester, 'Pedir que confirme');
    expect(family.sent, [('00000005', TieKind.spouse)]);
    expect(find.text('Agregar familiar'), findsOneWidget);
  });

  testWidgets('a home is opened and closed', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/perfil/familia');
    await tapText(tester, 'Crear un hogar');
    await tester.enterText(find.byType(TextField), 'Casa Ejemplo');
    await tapText(tester, 'Crear');
    expect(find.text('Casa Ejemplo'), findsOneWidget);
    await tapText(tester, 'Salir del hogar');
    expect(find.textContaining('El hogar se borrará'), findsOneWidget);
    await tapText(tester, 'Sí, salir');
    expect(find.text('Tu hogar'), findsOneWidget);
  });

  testWidgets('a minor needs the authorization and the policy', (tester) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/perfil/familia');
    await tapText(tester, 'Agregar menor');
    await tester.enterText(find.byType(TextField).first, 'Sofía Prueba');
    await tapText(tester, 'Elige una opción');
    await tester.tap(find.text('Padre o madre').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Enviar a la iglesia');
    expect(find.text('Falta tu autorización.'), findsOneWidget);
    expect(family.sent, isEmpty);
    await tapText(
      tester,
      'Lo represento legalmente y autorizo que la iglesia use sus datos',
    );
    await tapText(tester, 'Enviar a la iglesia');
    expect(family.sent.single, containsPair('kind', 'PARENT'));
    expect(family.sent.single, containsPair('authorized', true));
  });

  testWidgets('a confirmed minor can live in the home', (tester) async {
    enterAsMember();
    family.mine = _Family.full;
    await open(tester);
    await visit(tester, '/perfil/familia');
    await tapText(tester, 'Agregar a Sofía Fernanda Prueba Ejemplo');
    expect(family.sent, ['m1']);
  });

  testWidgets('whoever cannot take part reads what is missing', (tester) async {
    enterAsMember();
    family.mine = const Family(needs: FamilyNeed.adult);
    await open(tester);
    await visit(tester, '/perfil/familia');
    expect(find.textContaining('mayores de 18 años'), findsOneWidget);
    expect(find.text('Agregar familiar'), findsNothing);
  });

  testWidgets('the home is marked near and people appear by distance', (
    tester,
  ) async {
    enterAsMember();
    await open(tester);
    await visit(tester, '/inicio/cerca');
    // From far away nobody can tell their street.
    await tapText(tester, 'Vivo aquí');
    expect(nearby.marked, isEmpty);
    map!.onMove!(const Place(3.4, -76.5), 17);
    await tester.pumpAndSettle();
    await tapText(tester, 'Vivo aquí');
    expect(nearby.marked, [const Place(3.4, -76.5)]);

    expect(nearby.searches, [Closeness.oneKm]);
    expect(map!.home, const Place(3.4, -76.5));
    expect(map!.found, hasLength(3));
    expect(
      find.text('A unos pasos: tu cuadra, edificio o unidad'),
      findsOneWidget,
    );
    expect(find.textContaining('Hay más personas'), findsOneWidget);
    expect(find.textContaining('no en ese punto exacto'), findsOneWidget);

    map!.onSelect!(_Nearby.shared);
    await tester.pumpAndSettle();
    expect(find.text('Paola'), findsOneWidget);
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('Rosa'), findsNothing);
    await tapText(tester, 'Ver a todos');
    expect(find.text('Rosa'), findsOneWidget);

    await tapText(tester, 'Mi cuadra');
    expect(find.textContaining('Nadie aparece'), findsOneWidget);
    await tapText(tester, 'Quitar mi casa');
    await tapText(tester, 'Sí, quitar');
    expect(find.text('Vivo aquí'), findsOneWidget);
  });

  testWidgets('whoever does not appear does not see others', (tester) async {
    enterAsMember();
    nearby.mine = const OwnNearby(
      need: NearbyNeed.appear,
      home: Place(3.4, -76.5),
    );
    await open(tester);
    await visit(tester, '/inicio/cerca');
    expect(find.textContaining('nadie la ve'), findsOneWidget);
    expect(nearby.searches, isEmpty);
    expect(map, isNull);
  });

  testWidgets('a visit is asked for with the address in the same place', (
    tester,
  ) async {
    enterAsMember();
    privacy.saved = const PersonalData(phone: '3001234567', about: 'Hola');
    await open(tester);
    await visit(tester, '/perfil/visitas');
    // First the permission, then the address.
    expect(find.text('Quiero que me visiten'), findsNothing);
    await tapText(tester, 'Guardar mis datos');
    await tapText(tester, 'Quiero que me visiten');
    expect(visits.mine, isNull);
    await tester.enterText(find.byType(TextField), 'Calle 1 # 2-3');
    await tester.pumpAndSettle();
    await tapText(tester, 'Quiero que me visiten');
    expect(find.textContaining('Recibimos tu solicitud'), findsOneWidget);
    expect(privacy.saved?.address, 'Calle 1 # 2-3');
    expect(privacy.saved?.phone, '3001234567');
    expect(privacy.saved?.about, 'Hola');

    await tapText(tester, 'Ya no la necesito');
    await tapText(tester, 'Sí, cancelar');
    expect(find.text('Calle 1 # 2-3'), findsOneWidget);
    await tapText(tester, 'Cambiar dirección');
    await tapText(tester, 'Volver');
    expect(find.text('Calle 1 # 2-3'), findsOneWidget);
    await tapText(tester, 'Cambiar dirección');
    await tester.enterText(find.byType(TextField), 'Calle 4 # 5-6');
    await tester.pumpAndSettle();
    await tapText(tester, 'Quiero que me visiten');
    expect(privacy.saved?.address, 'Calle 4 # 5-6');
  });

  testWidgets('an address is read only when asked for', (tester) async {
    auth
      ..session = true
      ..account = _secretary(secondFactorNeeded: false);
    visits.waiting = [
      AssignedVisit(
        id: 'v1',
        name: 'Olga',
        askedAt: DateTime.utc(2026, 12, 24, 15),
      ),
    ];
    await open(tester);
    await tapText(tester, 'Ver las visitas');
    expect(visits.readings, isEmpty);
    expect(find.text('Calle 1 # 2-3'), findsNothing);
    await tapText(tester, 'Ver la dirección');
    expect(visits.readings, ['v1']);
    expect(find.text('Calle 1 # 2-3'), findsOneWidget);
    expect(find.textContaining('No ha autorizado'), findsOneWidget);
    await tapText(tester, 'Ya la visité');
    await tapText(tester, 'Sí, ya la visité');
    expect(find.text('Calle 1 # 2-3'), findsNothing);
    expect(find.text('Personas que vas a visitar'), findsNothing);
  });

  testWidgets('the map and the visits fit with text at double size', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    enterAsMember();
    nearby.mine = const OwnNearby(home: Place(3.4, -76.5));
    await open(tester);
    for (final path in ['/inicio/cerca', '/perfil/visitas']) {
      await visit(tester, path);
      for (var step = 0; step < 8; step++) {
        await tester.drag(
          find.byType(ListView).last,
          const Offset(0, -400),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('a cancelled event is announced as such', (tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Vigilia'), findsOneWidget);
    expect(find.text('Cancelado'), findsOneWidget);
  });

  testWidgets('a failed agenda can be tried again', (tester) async {
    events.failure = const AppFailure.offline();
    await open(tester);
    await tester.scrollUntilVisible(
      find.textContaining('No pudimos conectarnos'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    events.failure = null;
    await tapText(tester, 'Intentar de nuevo');
    expect(find.text('Culto de celebración'), findsOneWidget);
  });

  testWidgets('every page fits with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.session = true;
    await open(tester);
    for (final icon in [Icons.calendar_month_outlined, Icons.person_outline]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('someone new asks for company without a verified account', (
    tester,
  ) async {
    auth.session = true;
    await open(tester);
    await visit(tester, '/inicio/acompanamiento');
    expect(find.text('Pedir que me acompañen'), findsNothing);
    expect(
      find.text('Para contactarte, primero danos permiso.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    privacy.given.add(Purpose.personalData);
    await visit(tester, '/inicio/acompanamiento');
    await tapText(tester, 'Pedir que me acompañen');
    expect(find.textContaining('Elige cómo prefieres'), findsOneWidget);
    expect(find.text('Teléfono'), findsNothing);
    await tapText(tester, 'Elige una opción');
    await tester.tap(find.text('WhatsApp').last);
    await tester.pumpAndSettle();
    expect(find.text('Teléfono'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '3001234567');
    await tapText(tester, 'Conocer la iglesia');
    await tapText(tester, 'Soy mayor de edad');
    await tapText(tester, 'Pedir que me acompañen');
    expect(newcomers.sent, [
      (Channel.whatsApp, '3001234567', 'Conocer la iglesia', '', true),
    ]);
  });

  testWidgets('who asked reads the next step, corrects it and leaves', (
    tester,
  ) async {
    newcomers.company = const Company(
      reach: Reach(channel: Channel.inPerson, interests: {Interest.learn}),
      waiting: false,
      companion: 'Luz',
      nextStep: 'El domingo a las 9:45',
    );
    auth.session = true;
    await open(tester);
    await visit(tester, '/inicio/acompanamiento');
    expect(find.text('Te acompaña Luz'), findsOneWidget);
    expect(find.text('Próximo paso: El domingo a las 9:45'), findsOneWidget);
    await tapText(tester, 'Cambiar lo que pedí');
    expect(find.text('Soy mayor de edad'), findsNothing);
    await tapText(tester, 'Guardar');
    await tapText(tester, 'Ya no lo necesito');
    await tapText(tester, 'Sí, borrarla');
    expect(newcomers.sent, [
      (Channel.inPerson, '', 'Aprender más de la fe', '', true),
      'leave',
    ]);
  });

  testWidgets('asking for company fits with text at double size', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    privacy.given.add(Purpose.personalData);
    auth.session = true;
    await open(tester);
    await visit(tester, '/inicio/acompanamiento');
    for (var step = 0; step < 8; step++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('volunteering fits with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    volunteers
      ..need = VolunteerNeed.adult
      ..services = [
        Service(
          id: 's1',
          about: _Volunteers.about,
          ministry: 'Alabanza',
          leaders: const ['Lucía'],
          risk: Risk.minors,
          spots: 2,
          receives: true,
        ),
      ]
      ..organized = [
        OrganizedService(
          id: 's1',
          about: _Volunteers.about,
          ministry: 'Alabanza',
          risk: Risk.minors,
          state: ServiceState.open,
          assigned: 1,
          waiting: 0,
          version: 4,
        ),
      ];
    enterAsMember();
    await open(tester);
    for (final path in ['', '/pedir', '/pedir/s1']) {
      await visit(tester, '/inicio/voluntariado$path');
      if (path == '/pedir') await tapText(tester, 'Cambiar');
      for (var step = 0; step < 8; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
      }
    }
  });

  test('days and hours use the church time', () {
    final lateNight = DateTime.utc(2026, 12, 28, 3); // 27th, 10 p. m.
    expect(formatDay(lateNight, now: DateTime.utc(2026, 12, 27, 15)), 'Hoy');
    expect(formatDay(lateNight, now: DateTime.utc(2026, 12, 26, 15)), 'Mañana');
    expect(
      formatDay(lateNight, now: DateTime.utc(2026, 12, 1)),
      'Domingo, 27 de diciembre',
    );
    expect(formatTime(lateNight), startsWith('10:00 p'));
  });
}
