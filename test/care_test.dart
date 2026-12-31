import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/care/domain/entities/care.dart';
import 'package:koinonia_mobile/features/care/domain/repositories/care_repository.dart';
import 'package:koinonia_mobile/features/care/presentation/pages/care_desk_page.dart';
import 'package:koinonia_mobile/features/care/presentation/pages/care_page.dart';
import 'package:koinonia_mobile/features/care/presentation/providers/care_providers.dart';
import 'package:koinonia_mobile/features/care/presentation/widgets/case_tile.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/own_data.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/privacy.dart';
import 'package:koinonia_mobile/features/privacy/presentation/providers/privacy_providers.dart';
import 'package:koinonia_mobile/features/visits/domain/entities/visit.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  bool caresAtHome = true;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => 'gloria@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Gloria',
    'code': '00000009',
    'communityAccess': true,
    'roles': ['CARE_TEAM'],
    'caresAtHome': caresAtHome,
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Care implements CareRepository {
  final sent = <Object?>[];
  OwnCare? mine;
  List<AssignedCare> going = [];
  List<CareCase> cases = [];
  List<CareIncident> wrong = [];

  @override
  Future<OwnCare?> own() async => mine;
  @override
  Future<void> ask(Set<Help> help) async => sent.add(Help.describe(help));
  @override
  Future<void> withdraw() async {
    sent.add('withdraw');
    mine = null;
  }

  @override
  Future<void> answer(String visitId, {required bool accepted}) async =>
      sent.add((visitId, accepted));
  @override
  Future<void> report(String caseId, String text, {String? aboutId}) async =>
      sent.add((caseId, aboutId, text));
  @override
  Future<List<AssignedCare>> assigned() async => going;
  @override
  Future<HomeAddress> address(String visitId) async {
    sent.add('address $visitId');
    return const HomeAddress(address: 'Calle inventada 1');
  }

  @override
  Future<void> finish(String visitId) async => sent.add('finish $visitId');
  @override
  Future<void> cannotGo(String visitId) async => sent.add('leave $visitId');
  @override
  Future<CareDesk> desk() async => CareDesk(
    cases: cases,
    team: const [(id: 'a9', name: 'Gloria')],
    companions: const [(id: 'a4', name: 'Leo'), (id: 'a5', name: 'Luz')],
  );
  @override
  Future<void> give(CareCase care, {String? accountId}) async =>
      sent.add(('give', care.id, accountId));
  @override
  Future<String?> phone(CareCase care) async {
    sent.add('phone');
    return null;
  }

  @override
  Future<void> propose(
    CareCase care,
    DateTime day,
    String at,
    Set<String> companions,
  ) async => sent.add((care.id, at, companions.join(',')));
  @override
  Future<void> acceptFor(CareCase care, CareVisit visit) async =>
      sent.add('accepted ${visit.id}');
  @override
  Future<void> cancel(CareCase care, CareVisit visit) async =>
      sent.add('cancelled ${visit.id}');
  @override
  Future<void> talked(CareCase care) async => sent.add('talked');
  @override
  Future<void> close(CareCase care) async => sent.add('closed');
  @override
  Future<List<CareIncident>> incidents() async => wrong;
  @override
  Future<void> review(CareIncident incident, String outcome) async =>
      sent.add((incident.id, outcome));
}

CareVisit _visit(CareVisitState state, {DateTime? day}) => CareVisit(
  id: 'v1',
  day: day ?? DateTime(2099, 1, 4),
  at: '15:00:00',
  state: state,
  companions: const ['Leo', 'Luz'],
);

CareCase _case({
  String id = 'c1',
  String name = 'Rosa',
  bool waiting = false,
  bool talkPending = false,
  int visitsDone = 0,
  CareVisit? visit,
}) => CareCase(
  id: id,
  name: name,
  help: const {Help.company},
  waiting: waiting,
  mine: !waiting,
  usesApp: false,
  talkPending: talkPending,
  visitsDone: visitsDone,
  createdAt: DateTime.utc(2026, 12, 29, 15),
  version: 1,
  visit: visit,
);

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  late _Care care;
  late _Auth auth;
  String? address = 'Calle inventada 1';

  setUp(() {
    care = _Care();
    auth = _Auth();
    address = 'Calle inventada 1';
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1220, 2712);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          careRepositoryProvider.overrideWithValue(care),
          phoneLockProvider.overrideWithValue(_Lock()),
          privacyProvider.overrideWith(
            (_) async => const Privacy(
              policyVersion: 15,
              choices: [
                Choice(
                  purpose: Purpose.personalData,
                  forCommunity: false,
                  given: true,
                ),
              ],
            ),
          ),
          ownDataProvider.overrideWith(
            (_) async => OwnData(personal: PersonalData(address: address)),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('someone asks for help after writing their address', (
    tester,
  ) async {
    address = null;
    await open(tester, const CarePage());
    expect(find.text('Escribir mi dirección'), findsOneWidget);
    expect(find.text('Pedir acompañamiento'), findsNothing);
  });

  testWidgets('someone chooses what help they need', (tester) async {
    await open(tester, const CarePage());
    await tap(tester, 'Pedir acompañamiento');
    expect(care.sent, isEmpty);
    await tap(tester, 'Ayuda en la casa');
    await tap(tester, 'Pedir acompañamiento');
    expect(care.sent, ['Ayuda en la casa']);
  });

  testWidgets('the person sees who comes, accepts and tells what went wrong', (
    tester,
  ) async {
    care.mine = OwnCare(
      id: 'c1',
      help: const {Help.company},
      waiting: false,
      responsible: 'Gloria',
      visit: _visit(CareVisitState.proposed),
      people: const [(id: 'a4', name: 'Leo')],
    );
    await open(tester, const CarePage());
    expect(find.text('Tu caso lo lleva Gloria'), findsOneWidget);
    expect(find.text('Van: Leo, Luz'), findsOneWidget);
    expect(find.textContaining('4 de enero de 2099, 3:00'), findsOneWidget);
    await tap(tester, 'Aceptar la visita');
    await tap(tester, 'Contar que algo salió mal');
    expect(find.textContaining('123'), findsOneWidget);
    await tap(tester, 'Nadie en particular');
    await tester.tap(find.text('Leo').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Pidió dinero');
    await tap(tester, 'Enviar');
    await tap(tester, 'Ya no lo necesito');
    await tap(tester, 'Sí, cerrarlo');
    expect(care.sent, [('v1', true), ('c1', 'a4', 'Pidió dinero'), 'withdraw']);
    expect(find.text('Pedir que te acompañen'), findsOneWidget);
  });

  testWidgets('who goes opens the address only when asked for', (tester) async {
    care.going = [
      AssignedCare(
        caseId: 'c1',
        name: 'Rosa',
        help: const {Help.errands},
        visit: _visit(CareVisitState.accepted, day: DateTime(2020)),
        showsAddress: true,
      ),
    ];
    await open(tester, const CarePage());
    expect(find.text('Calle inventada 1'), findsNothing);
    await tap(tester, 'Ver la dirección');
    expect(find.text('Calle inventada 1'), findsOneWidget);
    await tap(tester, 'Ya fuimos');
    await tap(tester, 'Sí, ya fuimos');
    await tap(tester, 'No puedo ir');
    await tap(tester, 'Sí, cancelar la visita');
    expect(care.sent, ['address v1', 'finish v1', 'leave v1']);
  });

  testWidgets('the team takes cases, listens and closes what went wrong', (
    tester,
  ) async {
    care
      ..cases = [
        _case(id: 'c2', name: 'Julio', waiting: true),
        _case(
          talkPending: true,
          visitsDone: 1,
          visit: _visit(CareVisitState.done),
        ),
        _case(id: 'c3', name: 'Ana', visit: _visit(CareVisitState.proposed)),
      ]
      ..wrong = [
        CareIncident(
          id: 'i1',
          person: 'Rosa',
          reporter: 'Luz',
          about: 'Leo',
          text: 'Pidió dinero',
          createdAt: DateTime.utc(2026, 12, 29, 15),
        ),
      ];
    await open(tester, const CareDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Escribir qué se hizo');
    expect(find.textContaining('Leo no puede ir'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Hablamos');
    await tap(tester, 'Guardar y cerrar');
    await tap(tester, 'Yo me encargo');
    await tap(tester, 'Ya hablé con la persona');
    await tap(tester, 'La persona aceptó');
    await tap(tester, 'Sí, aceptó');
    await tap(tester, 'Ver el teléfono');
    expect(find.textContaining('No tenemos un teléfono'), findsOneWidget);
    expect(care.sent, [
      ('i1', 'Hablamos'),
      ('give', 'c2', null),
      'talked',
      'accepted v1',
      'phone',
    ]);
    // Until they talk with the person there is no other visit.
    expect(find.text('Proponer una visita'), findsNothing);
  });

  testWidgets('the first visit needs two people', (tester) async {
    care.cases = [_case()];
    await open(tester, const CareDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Proponer una visita');
    await tester.ensureVisible(find.byType(TextField).first);
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tap(tester, 'Leo');
    await tap(tester, 'Proponer la visita');
    expect(care.sent, isEmpty);
    await tap(tester, 'Luz');
    await tap(tester, 'Proponer la visita');
    expect(care.sent, [('c1', '19:00', 'a4,a5')]);
  });

  testWidgets('it is closed for who does not care for people', (tester) async {
    auth.caresAtHome = false;
    await open(tester, const CareDeskPage());
    expect(find.byType(CaseTile), findsNothing);
    expect(find.text('Esperan a alguien'), findsNothing);
  });

  testWidgets('both pages fit with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    care
      ..going = [
        AssignedCare(
          caseId: 'c1',
          name: 'Rosa',
          help: Help.values.toSet(),
          visit: _visit(CareVisitState.accepted, day: DateTime(2020)),
          showsAddress: true,
        ),
      ]
      ..cases = [_case(visit: _visit(CareVisitState.proposed))];
    for (final page in [const CarePage(), const CareDeskPage()]) {
      await open(tester, page);
      if (page is CareDeskPage) await tap(tester, 'Desbloquear');
      for (var step = 0; step < 6; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  test('what waits for the team is counted', () {
    bool waits(Map<String, dynamic> item) => OfficeWork.care.waits(item);
    expect(waits({'status': 'WAITING'}), isTrue);
    expect(waits({'status': 'ACTIVE', 'mine': true}), isFalse);
    expect(
      waits({'status': 'ACTIVE', 'mine': true, 'talkPending': true}),
      isTrue,
    );
  });

  test('reads what the server sends', () {
    final desk = CareDesk.fromJson({
      'cases': [
        {
          'id': 'c1',
          'name': null,
          'help': ['PRAYER', 'NEW'],
          'status': 'ACTIVE',
          'mine': true,
          'usesApp': true,
          'talkPending': false,
          'visitsDone': 1,
          'createdAt': '2026-12-29T15:00:00Z',
          'version': 2,
          'visit': {
            'id': 'v1',
            'day': '2027-01-04',
            'at': '15:00:00',
            'status': 'ACCEPTED',
            'companions': ['Leo', ''],
          },
        },
      ],
      'team': <dynamic>[],
      'companions': [
        {'id': 'a4', 'name': null},
      ],
    });
    final only = desk.cases.single;
    expect(only.name, 'Sin nombre');
    expect(only.help, {Help.prayer});
    expect(only.needed, 1);
    expect(only.visit?.companions, ['Leo', 'Sin nombre']);
    expect(desk.companions.single.name, 'Sin nombre');
  });
}
