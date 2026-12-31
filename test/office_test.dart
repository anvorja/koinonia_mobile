import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/dates/church_dates.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/groups/domain/entities/home_offer.dart';
import 'package:koinonia_mobile/features/groups/domain/repositories/homes_repository.dart';
import 'package:koinonia_mobile/features/groups/presentation/pages/home_desk_page.dart';
import 'package:koinonia_mobile/features/groups/presentation/providers/homes_providers.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/church_role.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:koinonia_mobile/features/newcomers/domain/entities/newcomer.dart';
import 'package:koinonia_mobile/features/newcomers/domain/repositories/newcomers_repository.dart';
import 'package:koinonia_mobile/features/newcomers/presentation/pages/newcomers_page.dart';
import 'package:koinonia_mobile/features/newcomers/presentation/providers/newcomers_providers.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_clearance.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_declaration.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_event.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_group.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_record.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_person.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_prayer.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_report.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_visit.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/office_repository.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_clearances_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_declaration_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_declarations_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_event_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_events_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_groups_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_record_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_records_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_people_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_prayers_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/published_prayers_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_report_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_reports_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_visits_page.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/territory/domain/entities/territory.dart';
import 'package:koinonia_mobile/features/territory/presentation/pages/coverage_page.dart';
import 'package:koinonia_mobile/features/territory/presentation/pages/distribution_page.dart';
import 'package:koinonia_mobile/features/territory/presentation/providers/territory_providers.dart';
import 'package:koinonia_mobile/features/visits/domain/entities/visit.dart';
import 'package:koinonia_mobile/features/volunteers/domain/entities/volunteering.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  Map<String, Object?> flags = {
    'verifiesPeople': true,
    'suspendsPeople': true,
    'closesAccounts': true,
    'attendsReports': true,
    'reviewsPrayers': true,
    'approvesGroups': true,
    'clearsVolunteers': true,
    'welcomesPeople': true,
    'editsAgenda': true,
    'grantableRoles': ['SECRETARY', 'GROUP_LEADER', 'TECHNICAL_ADMIN'],
  };
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => 'pastor@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Esteban',
    'code': '00000010',
    'communityAccess': true,
    'roles': ['PASTOR'],
    ...flags,
  });
}

final distribution = Distribution.fromJson({
  'at': '2026-12-30T15:00:00Z',
  'source': 'Alcaldía de Cali.',
  'minimum': 5,
  'total': null,
  'comunas': [
    {'code': '17', 'people': 12, 'groups': 2, 'free': 1},
    {'code': '03', 'people': null, 'groups': 0, 'free': 0},
    {'code': null, 'people': 0, 'groups': 1, 'free': 0},
  ],
  'outside': null,
});

final summary = TerritorialSummary.fromJson({
  'at': '2026-12-29T15:00:00Z',
  'source': 'Alcaldía',
  'needed': 15,
  'wholeCity': false,
  'sectors': ['Sur'],
  'ownAreas': 2,
  'interested': null,
  'areas': [
    {
      'code': '1',
      'name': 'San Antonio',
      'comuna': '03',
      'interested': 16,
      'groups': 1,
      'free': 2,
      'near': 0,
      'state': 'NEEDS_GROUP',
    },
    {
      'code': '2',
      'name': 'Meléndez',
      'comuna': '19',
      'interested': null,
      'groups': 0,
      'free': 0,
      'near': 0,
      'state': 'FEW',
    },
  ],
  'unknown': null,
  'outside': null,
  'unplaced': null,
});

class _Lock implements PhoneLock {
  Unlock answer = Unlock.done;
  int asked = 0;
  @override
  Future<Unlock> ask() async {
    asked++;
    return answer;
  }
}

class _Office implements OfficeRepository {
  final done = <String>[];
  int reads = 0;
  Map<String, dynamic> stored = {
    'id': 'r1',
    'category': 'VIOLENCE',
    'urgent': true,
    'status': 'RECEIVED',
    'createdAt': '2026-12-28T15:00:00Z',
    'description': 'Recibí amenazas por mensajes.',
    'avoid': 'NOBODY',
    'version': 3,
    'mine': false,
    'suspended': false,
    'profileHidden': false,
    'steps': <Object?>[],
    'account': {'id': 'p1', 'displayName': 'Luis', 'code': '0000AAAA'},
    'reporter': {'id': 'p2', 'displayName': 'Ana', 'code': '0000BBBB'},
  };

  @override
  Future<int> waiting(OfficeWork work) async {
    if (work == OfficeWork.minors) throw const AppFailure.offline();
    return work.index;
  }

  @override
  Future<List<ListedReport>> reports({required bool closed}) async =>
      closed ? [] : [ListedReport.fromJson(stored)];
  @override
  Future<OfficeReport> report(String id) async {
    reads++;
    return OfficeReport.fromJson(stored);
  }

  @override
  Future<void> take(OfficeReport report) async => stored = {
    ...stored,
    'mine': true,
    'status': 'IN_REVIEW',
    'responsible': 'Esteban',
    'steps': [
      {'kind': 'TAKEN', 'at': '2026-12-28T16:00:00Z', 'by': 'Esteban'},
    ],
  };
  @override
  Future<void> linkAccount(OfficeReport report, String code) async =>
      done.add('link $code');
  @override
  Future<void> addNote(String reportId, String text) async =>
      done.add('note $text');
  @override
  Future<void> hideProfile(String reportId, String reason) async =>
      done.add('hide $reason');
  @override
  Future<void> showProfile(String reportId) async => done.add('show');
  @override
  Future<void> close(
    OfficeReport report,
    ReportOutcome outcome,
    String answer,
  ) async {
    done.add('close ${outcome.code} $answer ${report.version}');
    stored = {
      ...stored,
      'status': 'CLOSED',
      'outcome': outcome.code,
      'answer': answer,
    };
  }

  @override
  Future<void> reopen(OfficeReport report, String reason) async =>
      done.add('reopen $reason');
  @override
  Future<List<OfficePerson>> people(String text) async => [
    OfficePerson.fromJson({
      'id': 'me',
      'displayName': 'Esteban',
      'code': '00000010',
      'suspended': false,
      'self': true,
      'superAdmin': false,
      'suspension': null,
      'roles': [
        {'id': 'h1', 'role': 'PASTOR'},
      ],
    }),
    if (text == 'luis')
      OfficePerson.fromJson({
        'id': 'p1',
        'displayName': 'Luis',
        'code': '0000AAAA',
        'suspended': done.contains('suspend Amenazas'),
        'closed': done.lastOrNull == 'close Lo pidió 0000AAAA',
        'closure': done.lastOrNull == 'close Lo pidió 0000AAAA'
            ? {'reason': 'Lo pidió', 'lastDay': '2027-01-28'}
            : null,
        'self': false,
        'superAdmin': false,
        'suspension': done.contains('suspend Amenazas')
            ? {
                'reason': 'Amenazas',
                'lastDay': suspendedUntil?.toIso8601String().substring(0, 10),
              }
            : null,
        'verification': verified ? 'VERIFIED' : 'NOT_STARTED',
        'roles': [
          if (done.any((each) => each.startsWith('give GROUP_LEADER')))
            {
              'id': 'h2',
              'role': 'GROUP_LEADER',
              'scopeId': 'g1',
              'scopeName': 'Grupo Norte',
              'lastDay': null,
            },
          if (outOfReach) {'id': 'h3', 'role': 'PASTOR'},
        ],
      }),
  ];
  @override
  Future<void> suspend(
    String personId,
    String reason, {
    DateTime? lastDay,
  }) async {
    suspendedUntil = lastDay;
    if (reason.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID',
        message: 'Revisa los datos.',
        details: {'reason': 'Escribe el motivo.'},
      );
    }
    done.add('suspend $reason');
  }

  @override
  Future<void> closeAccount(
    String personId,
    String reason,
    String code,
  ) async => done.add('close $reason $code');

  @override
  Future<void> reopenAccount(String personId) async => done.add('reopen');

  @override
  Future<void> reactivate(String personId) async => done.add('reactivate');

  DateTime? suspendedUntil;
  bool answered = false;
  bool repeated = false;
  bool assigned = false;
  Map<String, Object?> declared = {
    'legalName': 'Sofía Inventada Prueba',
    'birthDate': '1990-05-04',
    'membership': 'MEMBER',
    'attendingSince': null,
    'baptism': 'CONFIRMED',
    'phone': null,
    'reference': 'Paola',
    'sentAt': '2026-12-27T15:00:00Z',
    'version': 2,
  };

  @override
  Future<List<WaitingDeclaration>> declarations() async => [
    if (!answered)
      WaitingDeclaration.fromJson({
        'accountId': 'a1',
        'legalName': 'Sofía Inventada Prueba',
        'code': '0000CCCC',
        'sentAt': '2026-12-27T15:00:00Z',
      }),
  ];
  @override
  Future<DeclarationReview> declaration(String accountId) async {
    reads++;
    return DeclarationReview.fromJson(accountId, {
      'declaration': declared,
      'code': '0000CCCC',
      'withdrawn': true,
      'self': false,
      'similar': [
        for (final taken in [false, true])
          {
            'id': 'f-$taken',
            'taken': taken,
            'record': {
              'legalName': taken ? 'Sofía Prueba' : 'Sofía Inventada',
              'membership': 'MEMBER',
              'baptism': 'UNVERIFIED',
            },
          },
      ],
    });
  }

  @override
  Future<List<FoundRecord>> freeRecords(String name) async => [
    FoundRecord(id: 'f9', legalName: '$name Otra'),
  ];
  @override
  Future<void> joinRecord(
    DeclarationReview review,
    String recordId,
    String note,
  ) async {
    done.add('join $recordId $note ${review.version}');
    answered = true;
  }

  @override
  Future<void> registerPerson(
    DeclarationReview review,
    NewRecord record, {
    required bool anyway,
  }) async {
    if (repeated && !anyway) {
      throw const AppFailure(
        status: 409,
        code: 'POSSIBLE_DUPLICATE',
        message: 'Puede que ya tenga una ficha.',
      );
    }
    done.add(
      'record ${record.legalName} ${record.baptism.code} '
      '${[for (final fact in record.checked) fact.code].join(',')}',
    );
    answered = true;
  }

  @override
  Future<void> rejectDeclaration(
    DeclarationReview review,
    String reason,
  ) async {
    done.add('reject $reason');
    answered = true;
  }

  @override
  Future<List<OfficePrayer>> prayers() async => [
    for (final (id, audience, own, flagged) in [
      ('o1', 'COMMUNITY', false, false),
      ('o2', 'PASTORS', false, false),
      ('o3', 'GROUP', false, true),
      ('o4', 'COMMUNITY', true, false),
    ])
      if (!done.any((each) => each.endsWith(' $id')))
        OfficePrayer.fromJson({
          'id': id,
          'audience': audience,
          'text': 'Petición $id',
          'thanks': null,
          'author': 'Ana',
          'anonymous': id == 'o2',
          'own': own,
          'flagged': flagged,
          'createdAt': '2026-12-27T15:00:00Z',
          'version': 1,
        }),
  ];
  @override
  Future<List<OfficePrayer>> publishedPrayers() async => [
    for (final each in await prayers())
      if (each.id == 'o1') each,
  ];
  @override
  Future<void> publishPrayer(OfficePrayer prayer) async =>
      done.add('publish ${prayer.id}');
  @override
  Future<void> returnPrayer(OfficePrayer prayer, String reason) async =>
      done.add('return $reason ${prayer.id}');
  @override
  Future<void> receivePrayer(OfficePrayer prayer) async =>
      done.add('receive ${prayer.id}');
  @override
  Future<List<OfficeVisit>> visits() async => [
    if (!done.contains('end false'))
      OfficeVisit.fromJson({
        'id': 'v1',
        'name': 'Ana',
        'status': assigned ? 'ASSIGNED' : 'REQUESTED',
        'visitor': assigned ? 'Paola' : null,
        'createdAt': '2026-12-27T15:00:00Z',
        'version': assigned ? 2 : 1,
      }),
  ];
  @override
  Future<HomeAddress> visitAddress(String visitId) async {
    done.add('address');
    return const HomeAddress(address: 'Calle inventada 1');
  }

  @override
  Future<void> chooseVisitor(OfficeVisit visit, String code) async {
    done.add('visitor $code');
    assigned = true;
  }

  @override
  Future<void> closeVisit(OfficeVisit visit, {required bool done}) async =>
      this.done.add('end $done');

  bool verified = true;
  bool outOfReach = false;

  static const _group = {
    'name': 'Grupo Norte',
    'about': 'Lectura y oración.',
    'zone': 'Barrio Inventado',
    'day': 'THURSDAY',
    'time': '19:00',
    'capacity': 12,
    'version': 4,
  };

  @override
  Future<List<WaitingGroup>> waitingGroups() async => [
    for (final (id, own, agreed) in [
      ('w1', false, true),
      ('w2', false, false),
      ('w3', true, true),
    ])
      WaitingGroup.fromJson({
        ..._group,
        'id': id,
        'name': 'Propuesta $id',
        'proposer': 'Ana',
        'host': 'Paola',
        'hostAgreed': agreed,
        'place': agreed ? 'Calle inventada 1' : null,
        'own': own,
        'neighbors': [
          {'name': 'Grupo Sur', 'spots': 0},
        ],
        'createdAt': '2026-12-27T15:00:00Z',
      }),
  ];
  @override
  Future<void> approveGroup(WaitingGroup group) async =>
      done.add('approve ${group.id} ${group.version}');
  @override
  Future<void> refuseGroup(
    WaitingGroup group,
    GroupRefusal refusal,
    String reason,
  ) async => done.add('${refusal.path} ${group.id} $reason');
  @override
  Future<List<OfficialGroup>> officialGroups() async => [
    OfficialGroup.fromJson({
      ..._group,
      'id': 'g1',
      'people': 5,
      'leaders': ['Paola', null],
      'paused': done.contains('pause Mudanza'),
      'pausedWhy': done.contains('pause Mudanza') ? 'Mudanza' : null,
      'own': false,
      'version': done.length,
    }),
  ];
  @override
  Future<void> changeLeader(OfficialGroup group, String code) async =>
      done.add('leader $code');
  @override
  Future<void> pauseGroup(OfficialGroup group, String reason) async =>
      done.add('pause $reason');
  @override
  Future<void> resumeGroup(OfficialGroup group) async => done.add('resume');

  @override
  Future<ClearanceDesk> clearances() async => ClearanceDesk.fromJson({
    'waiting': [
      for (final own in [false, true])
        {
          'name': own ? 'Esteban' : 'Beto',
          'code': own ? '00000010' : '0000BETO',
          'risk': 'MINORS',
          'service': 'Niños',
          'ministry': 'Enseñanza',
          'own': own,
        },
    ],
    'cleared': [
      if (!done.any((each) => each.startsWith('revoke')))
        {
          'accountId': 'a3',
          'name': 'Gloria',
          'code': '0000GLOR',
          'risk': 'MONEY',
          'basis': 'Entrevista hecha',
          'until': '2026-01-01',
          'by': 'Esteban',
          'current': false,
        },
    ],
  });
  @override
  Future<void> clearVolunteer(
    String code,
    Risk risk,
    String basis,
    DateTime until,
  ) async => done.add('clear $code ${risk.code} $basis');
  @override
  Future<void> revokeClearance(Clearance clearance) async =>
      done.add('revoke ${clearance.accountId} ${clearance.risk.code}');

  EventDetails? saved;
  String status = 'PUBLISHED';
  static final _tomorrow = toIsoDay(
    DateTime.now().add(const Duration(days: 1)),
  );

  @override
  Future<List<OfficeEvent>> events() async => [
    for (final (id, day) in [('e1', _tomorrow), ('e0', '2020-01-05')])
      OfficeEvent.fromJson({
        'id': id,
        'title': id == 'e1' ? 'Culto' : 'Ya pasó',
        'description': 'Trae tu Biblia.',
        'place': 'Sede',
        'startsAt': '${day}T10:00:00',
        'endsAt': '${day}T12:00:00',
        'audience': 'COMMUNITY',
        'signUp': true,
        'capacity': 80,
        'status': status,
        'signedUp': 3,
        'version': 2 + done.length,
      }),
  ];
  @override
  Future<void> saveEvent(OfficeEvent event, EventDetails details) async {
    if (details.title.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID',
        message: 'Revisa los datos.',
        details: {'title': 'Escribe el título.'},
      );
    }
    saved = details;
    done.add('save ${event.id}');
  }

  @override
  Future<void> publishEvent(OfficeEvent event) async {
    done.add('publish ${event.id}');
    status = 'PUBLISHED';
  }

  @override
  Future<void> cancelEvent(OfficeEvent event) async {
    done.add('cancel ${event.id}');
    status = 'CANCELLED';
  }

  @override
  Future<void> giveRole(
    OfficePerson person,
    ChurchRole role, {
    ChurchScope? scope,
    DateTime? lastDay,
  }) async => done.add('give ${role.code} ${person.id} ${scope?.id} $lastDay');
  @override
  Future<void> takeRole(OfficePerson person, HeldRole held) async =>
      done.add('take ${held.id}');
  @override
  Future<List<ChurchScope>> scopes() async => [
    for (final (id, kind) in [
      ('g1', 'GROUP'),
      ('g2', 'GROUP'),
      ('m1', 'MINISTRY'),
    ])
      ChurchScope.fromJson({'id': id, 'name': 'Parte $id', 'kind': kind}),
  ];

  @override
  Future<FoundRecords> records(String name) async {
    done.add('records $name');
    return FoundRecords(
      total: 40,
      items: [
        ListedRecord.fromJson({
          'id': 'f1',
          'legalName': 'Sofía Inventada',
          'hasAccount': true,
          'campus': 'Centro',
          'roles': ['SECRETARY'],
        }),
      ],
    );
  }

  @override
  Future<PersonFile> personFile(String recordId) async {
    reads++;
    return PersonFile.fromJson({
      'displayName': 'Sofi',
      'code': '0000CCCC',
      'official': {'legalName': 'Sofía Inventada', 'membership': 'MEMBER'},
      'contact': {'phone': '3000000000', 'mayContact': false},
    });
  }
}

class _Newcomers implements NewcomersRepository {
  Company? company;
  List<Companion> team = [];
  List<Newcomer> people = [
    for (final (id, name, mine) in [('n1', 'Beto', false), ('n2', 'Eva', true)])
      Newcomer(
        id: id,
        name: name,
        reach: Reach(
          channel: Channel.whatsApp,
          phone: mine ? '+573007654321' : null,
          interests: const {Interest.know},
        ),
        guest: mine,
        mine: mine,
        waiting: !mine,
        createdAt: DateTime.utc(2026, 12, 27, 15),
        version: 1,
      ),
  ];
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

class _Homes implements HomesRepository {
  final done = <String>[];

  @override
  Future<HomeDesk> desk() async => HomeDesk.fromJson({
    'decides': true,
    'offers': [
      for (final (id, host, own) in [
        ('h1', 'Marcela', false),
        ('h2', 'Esteban', true),
      ])
        {
          'id': id,
          'host': host,
          'area': 'San Antonio',
          'own': own,
          'offer': {
            'availability': 'ALWAYS',
            'capacity': 12,
            'days': ['FRIDAY'],
            'from': '18:00',
            'until': '21:00',
            'frequency': 'ONCE_A_MONTH',
            'restWeek': false,
            'children': true,
            'parking': false,
            'access': 'STAIRS',
            'firstDay': null,
            'lastDay': null,
            'status': 'WAITING',
            'paused': false,
            'note': null,
            'createdAt': '2026-12-30T15:00:00Z',
            'version': 1,
          },
        },
    ],
  });

  @override
  Future<void> approve(OfferedHome home) async =>
      done.add('approve ${home.id}');

  @override
  Future<void> giveBack(OfferedHome home, String reason) async =>
      done.add('return ${home.id} $reason');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Auth auth;
  late _Lock lock;
  late _Office office;
  late _Newcomers newcomers;

  setUpAll(() => initializeDateFormatting('es_CO'));
  late _Homes homes;
  setUp(() => homes = _Homes());
  setUp(() {
    auth = _Auth();
    lock = _Lock();
    office = _Office();
    newcomers = _Newcomers();
  });

  Future<void> open(WidgetTester tester, [String path = '']) async {
    tester.view.physicalSize = const Size(1220, 2712);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    const base = '/perfil/administracion';
    final router = GoRouter(
      initialLocation: '$base$path',
      routes: [
        GoRoute(
          path: base,
          builder: (_, _) => const OfficePage(),
          routes: [
            GoRoute(
              path: 'denuncias',
              builder: (_, _) => const OfficeReportsPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) =>
                      OfficeReportPage(id: state.pathParameters['id']!),
                ),
              ],
            ),
            GoRoute(
              path: 'verificaciones',
              builder: (_, _) => const OfficeDeclarationsPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => OfficeDeclarationPage(
                    accountId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'oracion',
              builder: (_, _) => const OfficePrayersPage(),
            ),
            GoRoute(
              path: 'visitas',
              builder: (_, _) => const OfficeVisitsPage(),
            ),
            GoRoute(
              path: 'propuestas',
              builder: (_, _) => const OfficeGroupsPage(),
            ),
            GoRoute(
              path: 'autorizaciones',
              builder: (_, _) => const OfficeClearancesPage(),
            ),
            GoRoute(path: 'casas', builder: (_, _) => const HomeDeskPage()),
            GoRoute(path: 'nuevos', builder: (_, _) => const NewcomersPage()),
            GoRoute(path: 'cobertura', builder: (_, _) => const CoveragePage()),
            GoRoute(
              path: 'comunas',
              builder: (_, _) => const DistributionPage(),
            ),
            GoRoute(
              path: 'agenda',
              builder: (_, _) => const OfficeEventsPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) =>
                      OfficeEventPage(id: state.pathParameters['id']!),
                ),
              ],
            ),
            GoRoute(
              path: 'fichas',
              builder: (_, _) => const OfficeRecordsPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) =>
                      OfficeRecordPage(id: state.pathParameters['id']!),
                ),
              ],
            ),
            GoRoute(
              path: 'publicadas',
              builder: (_, _) => const PublishedPrayersPage(),
            ),
            GoRoute(
              path: 'personas',
              builder: (_, _) => const OfficePeoplePage(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          homesRepositoryProvider.overrideWithValue(homes),
          authRepositoryProvider.overrideWithValue(auth),
          officeRepositoryProvider.overrideWithValue(office),
          newcomersRepositoryProvider.overrideWithValue(newcomers),
          phoneLockProvider.overrideWithValue(lock),
          territorialSummaryProvider.overrideWith((_) async => summary),
          distributionProvider.overrideWith((_) async => distribution),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('a coordinator only sees numbers, and never a small one', (
    tester,
  ) async {
    auth.flags = {'seesCoverage': true};
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Fichas'), findsNothing);
    await tap(tester, 'Dónde faltan grupos');
    expect(find.text('Falta un grupo'), findsOneWidget);
    expect(
      find.text('16 esperan. 1 grupo con 2 cupos. 0 cupos en barrios vecinos.'),
      findsOneWidget,
    );
    expect(find.textContaining('Menos de 5 esperan'), findsOneWidget);
    expect(find.textContaining('ni el total'), findsOneWidget);
    expect(find.text('Sin contar en ningún barrio'), findsNothing);
  });

  testWidgets('who runs the church sees how many live in each comuna', (
    tester,
  ) async {
    auth.flags = {'seesDistribution': true};
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Dónde faltan grupos'), findsNothing);
    await tap(tester, 'Comunidad por comunas');
    expect(find.text('Comuna 17'), findsOneWidget);
    expect(find.text('12 personas'), findsOneWidget);
    expect(find.text('2 grupos con 1 cupo.'), findsOneWidget);
    expect(find.text('Comuna 3'), findsOneWidget);
    expect(find.text('Menos de 5 personas'), findsOneWidget);
    expect(find.text('Zona rural'), findsOneWidget);
    expect(find.textContaining('ni el total'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Fuera de Cali: menos de 5 personas.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  });

  testWidgets('nothing is read until the phone is unlocked', (tester) async {
    lock.answer = Unlock.missing;
    await open(tester, '/denuncias/r1');
    expect(office.reads, 0);
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('no tiene bloqueo'), findsOneWidget);
    lock.answer = Unlock.refused;
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('No pudimos confirmar'), findsOneWidget);
    expect(office.reads, 0);
    lock.answer = Unlock.done;
    await tap(tester, 'Desbloquear');
    expect(find.text('Recibí amenazas por mensajes.'), findsOneWidget);
    expect(office.reads, 1);
  });

  testWidgets('without the second factor or the role it stays closed', (
    tester,
  ) async {
    auth.flags = {'secondFactorNeeded': true};
    await open(tester);
    expect(find.text('Confirma que eres tú'), findsOneWidget);
    expect(find.textContaining('en cada dispositivo'), findsOneWidget);
    expect(find.text('Desbloquear'), findsNothing);
  });

  testWidgets('a secretary has no reports nor suspensions', (tester) async {
    auth.flags = {'verifiesPeople': true};
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Verificaciones'), findsOneWidget);
    expect(find.text('Denuncias'), findsNothing);
    expect(find.text('Personas y roles'), findsNothing);
    expect(find.text('Editar la agenda'), findsNothing);
    expect(find.text('Fichas'), findsOneWidget);
    expect(find.text('Peticiones de oración'), findsNothing);
  });

  testWidgets('the panel says how much waits', (tester) async {
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Todo está al día'), findsOneWidget);
    expect(find.text('1 por atender'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No pudimos contar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No pudimos contar'), findsOneWidget);
  });

  testWidgets('a report is taken, attended and closed', (tester) async {
    await open(tester, '/denuncias');
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('Nadie se ha hecho cargo'), findsOneWidget);
    await tester.tap(find.textContaining('Violencia'));
    await tester.pumpAndSettle();
    await tap(tester, 'Hacerme cargo');
    expect(find.text('Luis, código 0000AAAA'), findsOneWidget);

    await tap(tester, 'Suspender cuenta');
    await tap(tester, 'Suspender');
    expect(find.text('Escribe el motivo.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Amenazas');
    await tap(tester, 'Suspender');
    expect(office.done, ['suspend Amenazas']);

    await tap(tester, 'Responder y terminar');
    await tester.enterText(find.byType(TextField), 'Gracias por avisar.');
    await tap(tester, 'Terminar');
    expect(find.text('Elige cómo termina.'), findsOneWidget);
    await tap(tester, 'Elige una opción');
    await tap(tester, 'Se tomaron medidas');
    await tap(tester, 'Terminar');
    expect(office.done.last, 'close MEASURES Gracias por avisar. 3');
    expect(find.text('Abrirla de nuevo'), findsOneWidget);
  });

  testWidgets('an account is deleted with its code, and that is undone', (
    tester,
  ) async {
    await open(tester, '/personas');
    await tap(tester, 'Desbloquear');
    expect(find.text('Borrar cuenta'), findsNothing);
    await tester.enterText(find.byType(TextField), 'luis');
    await tap(tester, 'Buscar');
    await tap(tester, 'Borrar cuenta');
    // The search field above may be out of the screen.
    Finder code() {
      final fields = find.byType(TextField);
      return fields.at(fields.evaluate().length - 2);
    }

    await tester.enterText(code(), '0000bbbb');
    await tester.enterText(find.byType(TextField).last, 'Lo pidió');
    await tap(tester, 'Borrar para siempre');
    expect(find.text('Ese no es el código de esta persona.'), findsOneWidget);
    await tester.enterText(code(), '0000aaaa');
    await tap(tester, 'Borrar para siempre');
    expect(office.done.last, 'close Lo pidió 0000AAAA');
    expect(find.textContaining('28 de enero de 2027'), findsOneWidget);
    expect(find.text('Suspender cuenta'), findsNothing);
    await tap(tester, 'Deshacer el borrado');
    await tap(tester, 'Sí, deshacer');
    expect(office.done.last, 'reopen');
  });

  testWidgets('a person is found, suspended and given back the access', (
    tester,
  ) async {
    await open(tester, '/personas');
    await tap(tester, 'Desbloquear');
    expect(find.text('Esteban (tú)'), findsOneWidget);
    expect(find.text('Suspender cuenta'), findsNothing);
    await tester.enterText(find.byType(TextField), 'luis');
    await tap(tester, 'Buscar');
    await tap(tester, 'Suspender cuenta');
    expect(
      find.textContaining('hasta que alguien la reactive'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).last, 'Amenazas');
    await tap(tester, 'Hasta que la reactiven');
    await tap(tester, 'Hasta una fecha');
    await tap(tester, 'Suspender');
    expect(find.text('Elige el último día de la suspensión.'), findsOneWidget);
    await tap(tester, 'Hasta una fecha');
    await tap(tester, 'Una semana');
    await tap(tester, 'Suspender');
    expect(office.suspendedUntil, isNotNull);
    expect(find.textContaining('Hasta el '), findsOneWidget);
    expect(find.text('Motivo: Amenazas'), findsOneWidget);
    await tap(tester, 'Reactivar cuenta');
    await tap(tester, 'Sí, reactivar');
    expect(office.done.last, 'reactivate');
  });

  testWidgets('an account joins the record it already had', (tester) async {
    await open(tester, '/verificaciones');
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Sofía Inventada Prueba');
    expect(find.textContaining('ya le retiró'), findsOneWidget);
    expect(find.text('Dice que sí'), findsOneWidget);
    // The other one belongs to someone else.
    expect(find.text('Es esta persona'), findsOneWidget);
    await tap(tester, 'Es esta persona');
    await tester.enterText(find.byType(TextField), 'Cédula');
    await tap(tester, 'Unir y verificar');
    expect(office.done, ['join f-false Cédula 2']);
    expect(find.text('Nadie espera una verificación.'), findsOneWidget);
    expect(office.reads, 1);
  });

  testWidgets('another record is found by its name', (tester) async {
    await open(tester, '/verificaciones/a1');
    await tap(tester, 'Desbloquear');
    await tester.enterText(find.byType(TextField), 'Sofi');
    await tap(tester, 'Buscar');
    expect(find.text('Sofi Otra'), findsOneWidget);
    await tap(tester, 'Es esta persona');
    expect(find.text('Unir la cuenta a la ficha de Sofi Otra'), findsOneWidget);
  });

  testWidgets('a new record needs each declared fact checked', (tester) async {
    office.repeated = true;
    await open(tester, '/verificaciones/a1');
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Crear una ficha nueva');
    await tap(tester, 'Guardar');
    expect(find.textContaining('Marca «Lo comprobé»'), findsOneWidget);
    // It did not say since when, so there is nothing to check in that.
    expect(find.byType(CheckboxListTile), findsNWidgets(4));

    // Without verifying, the baptism needs no mark.
    await tap(tester, 'Confirmado');
    await tap(tester, 'Sin verificar');
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    Future<void> mark(int index) async {
      final box = find.byType(CheckboxListTile).at(index);
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await tester.tap(box);
      await tester.pumpAndSettle();
    }

    for (var index = 0; index < 3; index++) {
      await mark(index);
    }
    // A mark is for the value that was compared.
    await tester.enterText(find.byType(TextField).first, 'Sofía Corregida');
    await tester.pumpAndSettle();
    await tap(tester, 'Guardar');
    expect(find.textContaining('Marca «Lo comprobé»'), findsOneWidget);
    await mark(0);
    await tap(tester, 'Guardar');
    expect(find.text('Puede que ya tenga una ficha.'), findsOneWidget);
    expect(office.done, isEmpty);
    await tap(tester, 'Es otra persona, guardar');
    expect(office.done, [
      'record Sofía Corregida UNVERIFIED LEGAL_NAME,BIRTH_DATE,MEMBERSHIP',
    ]);
    expect(find.text('Nadie espera una verificación.'), findsOneWidget);
  });

  testWidgets('a declaration is not accepted, with a reason', (tester) async {
    await open(tester, '/verificaciones/a1');
    await tap(tester, 'Desbloquear');
    await tap(tester, 'No aceptar');
    await tester.enterText(find.byType(TextField).last, 'No te conocemos');
    await tap(tester, 'Responder');
    expect(office.done, ['reject No te conocemos']);
  });

  testWidgets('a published prayer is taken away with a reason', (tester) async {
    await open(tester, '/publicadas');
    expect(find.text('Petición o1'), findsNothing);
    await tap(tester, 'Desbloquear');
    expect(find.text('Petición o1'), findsOneWidget);
    expect(find.text('Publicar'), findsNothing);
    await tap(tester, 'Quitar de la comunidad');
    await tester.enterText(find.byType(TextField), 'Nombra a otra persona');
    await tap(tester, 'Quitar de la comunidad');
    expect(office.done, ['return Nombra a otra persona o1']);
    expect(find.text('Ahora no hay peticiones publicadas.'), findsOneWidget);
  });

  testWidgets('a pastor reads, publishes and returns prayers', (tester) async {
    await open(tester, '/oracion');
    await tap(tester, 'Desbloquear');
    expect(find.text('No quiso mostrar su nombre'), findsOneWidget);
    expect(find.textContaining('Su grupo la ve ahora'), findsOneWidget);
    expect(find.text('La tuya la debe revisar otra persona.'), findsOneWidget);
    await tap(tester, 'Ya la leí');
    await tap(tester, 'Publicar');
    await tap(tester, 'Devolver');
    await tester.enterText(find.byType(TextField), 'Quita el nombre');
    await tap(tester, 'Devolver');
    expect(office.done, [
      'receive o2',
      'publish o1',
      'return Quita el nombre o3',
    ]);
  });

  testWidgets('a visit gets who goes, and is cancelled', (tester) async {
    await open(tester, '/visitas');
    await tap(tester, 'Desbloquear');
    expect(find.text('Ya se hizo'), findsNothing);
    await tap(tester, 'Ver la dirección');
    expect(find.text('Calle inventada 1'), findsOneWidget);
    await tap(tester, 'Elegir quién va');
    await tester.enterText(find.byType(TextField), '0000DDDD');
    await tap(tester, 'Asignar la visita');
    expect(find.text('Va Paola'), findsOneWidget);
    // The address is not kept.
    expect(find.text('Calle inventada 1'), findsNothing);
    expect(find.text('Ya se hizo'), findsOneWidget);
    await tap(tester, 'Cancelar visita');
    await tap(tester, 'Sí, cancelar');
    expect(office.done, ['address', 'visitor 0000DDDD', 'end false']);
    expect(find.textContaining('Nadie espera una visita'), findsOneWidget);
  });

  testWidgets('roles are given with what they lead, and taken away', (
    tester,
  ) async {
    await open(tester, '/personas');
    await tap(tester, 'Desbloquear');
    expect(find.text('Dar un rol'), findsNothing);
    expect(find.textContaining('Quitar'), findsNothing);
    await tester.enterText(find.byType(TextField), 'luis');
    await tap(tester, 'Buscar');
    await tap(tester, 'Dar un rol');
    await tap(tester, 'Dar este rol');
    expect(find.text('Elige un rol.'), findsOneWidget);
    await tap(tester, 'Elige una opción');
    expect(find.text('Superadministrador'), findsNothing);
    await tap(tester, 'Líder de grupo');
    await tap(tester, 'Dar este rol');
    expect(find.text('Elige qué va a liderar.'), findsOneWidget);
    expect(office.done, isEmpty);
    await tap(tester, 'Elige una opción');
    expect(find.text('Parte m1'), findsNothing);
    await tap(tester, 'Parte g1');
    await tap(tester, 'Dar este rol');
    expect(office.done.last, 'give GROUP_LEADER p1 g1 null');
    await tap(tester, 'Quitar Líder de grupo: Grupo Norte');
    expect(office.done, hasLength(1));
    await tap(tester, 'Quitar rol');
    expect(office.done.last, 'take h2');
  });

  testWidgets('without verification only the technical role is offered', (
    tester,
  ) async {
    office.verified = false;
    await open(tester, '/personas');
    await tap(tester, 'Desbloquear');
    await tester.enterText(find.byType(TextField), 'luis');
    await tap(tester, 'Buscar');
    await tap(tester, 'Dar un rol');
    await tap(tester, 'Elige una opción');
    expect(find.text('Administrador técnico'), findsWidgets);
    expect(find.text('Secretaría'), findsNothing);
  });

  testWidgets('who has a higher role is not changed', (tester) async {
    office.outOfReach = true;
    await open(tester, '/personas');
    await tap(tester, 'Desbloquear');
    await tester.enterText(find.byType(TextField), 'luis');
    await tap(tester, 'Buscar');
    expect(find.text('Quitar Pastor'), findsNothing);
    expect(find.text('Suspender cuenta'), findsNothing);
  });

  testWidgets('a pastor approves a home, and never their own', (tester) async {
    await open(tester, '/casas');
    await tap(tester, 'Desbloquear');
    expect(find.text('Marcela'), findsOneWidget);
    expect(find.text('La tuya la debe revisar otro pastor.'), findsOneWidget);
    await tap(tester, 'Aprobar');
    await tap(tester, 'No aprobar');
    await tester.enterText(find.byType(TextField).first, 'Hablemos antes');
    await tap(tester, 'Confirmar');
    expect(homes.done, ['approve h1', 'return h1 Hablemos antes']);
  });

  testWidgets('a pastor decides about groups', (tester) async {
    await open(tester, '/propuestas');
    await tap(tester, 'Desbloquear');
    // Only the one with a home, and never one's own.
    expect(find.text('Aprobar'), findsOneWidget);
    expect(find.text('No aprobar'), findsNWidgets(2));
    await tap(tester, 'Aprobar');
    expect(office.done.last, 'approve w1 4');
    await tester.scrollUntilVisible(
      find.text('Cambiar líder'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, 'Suspender grupo');
    await tester.enterText(find.byType(TextField).last, 'Mudanza');
    await tap(tester, 'Sí, suspender');
    expect(find.text('Motivo: Mudanza'), findsOneWidget);
    await tap(tester, 'Reactivar grupo');
    expect(office.done.last, 'resume');
    await tap(tester, 'Cambiar líder');
    await tester.enterText(find.byType(TextField).last, '0000AAAA');
    await tap(tester, 'Sí, cambiar líder');
    expect(office.done.last, 'leader 0000AAAA');
  });

  testWidgets('a pastor clears someone, never themselves', (tester) async {
    await open(tester, '/autorizaciones');
    tester.view.physicalSize = const Size(1220, 9000);
    await tester.pumpAndSettle();
    await tap(tester, 'Desbloquear');
    expect(find.text('A ti te debe autorizar otro pastor.'), findsOneWidget);
    expect(find.text('Autorizar'), findsOneWidget);
    expect(find.textContaining('Venció el'), findsOneWidget);
    await tap(tester, 'Autorizar');
    await tester.enterText(find.byType(TextField).first, 'Entrevista hecha');
    await tester.pumpAndSettle();
    await tap(tester, 'Autorizar');
    expect(find.textContaining('Elige el último día'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(
        MaterialLocalizations.of(
          tester.element(find.byType(DatePickerDialog)),
        ).okButtonLabel,
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Autorizar');
    expect(office.done, ['clear 0000BETO MINORS Entrevista hecha']);
    await tap(tester, 'Quitar la autorización');
    await tap(tester, 'Sí, quitarla');
    expect(office.done.last, 'revoke a3 MONEY');
    expect(find.text('Todavía no hay personas autorizadas.'), findsOneWidget);
  });

  testWidgets('the welcome team takes, contacts and registers people', (
    tester,
  ) async {
    await open(tester, '/nuevos');
    // So tall that the list builds everything.
    tester.view.physicalSize = const Size(1220, 9000);
    await tap(tester, 'Desbloquear');
    // Only who accompanies has the phone.
    expect(find.text('Abrir WhatsApp'), findsOneWidget);
    expect(find.text('Elegir quién acompaña'), findsNothing);
    expect(find.text('Las acompaña alguien más'), findsNothing);
    await tap(tester, 'Yo le acompaño');
    await tap(tester, 'Ya hablamos');
    await tester.enterText(find.byType(TextField), 'Llamarle');
    await tap(tester, 'Guardar');
    await tap(tester, 'Que siga otra persona');
    await tap(tester, 'Sí, que siga otra persona');
    await tap(tester, 'Terminar');
    await tap(tester, 'Sí, terminar');
    await tap(tester, 'Registrar a un visitante');
    await tester.enterText(find.byType(TextField).first, 'Iván');
    await tap(tester, 'Registrar');
    expect(find.textContaining('Elige cómo prefiere'), findsOneWidget);
    await tap(tester, 'Elige una opción');
    await tap(tester, 'En persona, en la iglesia');
    await tap(tester, 'Es mayor de edad y me dio permiso');
    await tap(tester, 'Registrar');
    expect(newcomers.sent, [
      ('give', 'n1', null),
      ('n2', 'Llamarle'),
      ('release', 'n2'),
      ('end', 'n2'),
      ('Iván', Channel.inPerson, true),
    ]);
  });

  testWidgets('a pastor chooses who accompanies', (tester) async {
    newcomers
      ..team = [(id: 'a7', name: 'Luz')]
      ..people = [newcomers.people.first];
    await open(tester, '/nuevos');
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Elegir quién acompaña');
    await tap(tester, 'Elige a una persona');
    await tap(tester, 'Luz');
    await tap(tester, 'Guardar');
    expect(newcomers.sent, [('give', 'n1', 'a7')]);
  });

  testWidgets('a proposal is sent back with a reason', (tester) async {
    await open(tester, '/propuestas');
    await tap(tester, 'Desbloquear');
    await tester.ensureVisible(find.text('Pedir un cambio').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pedir un cambio').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Otro día');
    await tap(tester, 'Pedir el cambio');
    expect(office.done.last, 'return w1 Otro día');
  });

  testWidgets('an event is corrected without losing the rest', (tester) async {
    await open(tester, '/agenda');
    await tap(tester, 'Desbloquear');
    expect(find.text('Ya pasó'), findsNothing);
    await tap(tester, 'Culto');
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Sede'), 'Parque');
    await tester.pumpAndSettle();
    await tap(tester, 'Guardar cambios');
    expect(find.text('Escribe el título.'), findsOneWidget);
    // What was typed is still there.
    expect(find.text('Parque'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Culto especial');
    await tester.pumpAndSettle();
    await tap(tester, 'Guardar cambios');
    expect(office.done, ['save e1']);
    final saved = office.saved!;
    expect(saved.title, 'Culto especial');
    expect(saved.startsAt, endsWith('T10:00'));
    expect(saved.endsAt, endsWith('T12:00'));
    expect(saved.description, 'Trae tu Biblia.');
    expect(saved.place, 'Parque');
    expect(
      (saved.forCommunity, saved.signUp, saved.capacity),
      (true, true, 80),
    );
    expect(find.text('Editar la agenda'), findsOneWidget);
  });

  testWidgets('an event is cancelled and published again', (tester) async {
    await open(tester, '/agenda/e1');
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Cancelar el encuentro');
    expect(office.done, isEmpty);
    await tap(tester, 'Sí, cancelarlo');
    expect(office.done.last, 'cancel e1');
    expect(find.textContaining('Cancelado'), findsOneWidget);
    await tap(tester, 'Culto');
    await tap(tester, 'Publicar de nuevo');
    expect(office.done.last, 'publish e1');
  });

  testWidgets('a record is looked for by name and only read', (tester) async {
    await open(tester, '/fichas');
    await tap(tester, 'Desbloquear');
    expect(office.done, isEmpty);
    await tester.enterText(find.byType(TextField), 'sofía');
    await tap(tester, 'Buscar');
    expect(find.textContaining('Hay 40 personas'), findsOneWidget);
    expect(office.reads, 0);
    await tap(tester, 'Sofía Inventada');
    expect(office.reads, 1);
    expect(find.text('Código 0000CCCC'), findsOneWidget);
    expect(find.text('3000000000'), findsOneWidget);
    expect(find.textContaining('No ha autorizado'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('it locks again after a while away', (tester) async {
    await open(tester);
    await tap(tester, 'Desbloquear');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(OfficePage)),
    );
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(container.read(officeOpenProvider), isTrue);
    container.read(sessionChangesProvider.notifier).notify();
    await tester.pumpAndSettle();
    expect(find.text('Desbloquear'), findsOneWidget);
  });

  testWidgets('every page fits with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    office.stored = {...office.stored, 'mine': true};
    for (final path in [
      '',
      '/denuncias',
      '/denuncias/r1',
      '/verificaciones',
      '/verificaciones/a1',
      '/oracion',
      '/visitas',
      '/personas',
      '/propuestas',
      '/casas',
      '/autorizaciones',
      '/nuevos',
      '/agenda',
      '/agenda/e1',
      '/fichas',
      '/fichas/f1',
    ]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, path);
      await tap(tester, 'Desbloquear');
      if (path.endsWith('a1')) {
        await tester.scrollUntilVisible(
          find.text('Crear una ficha nueva'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tap(tester, 'Crear una ficha nueva');
      }
      for (var step = 0; step < 10; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
      }
    }
  });
}
