import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/learning/domain/entities/learning.dart';
import 'package:koinonia_mobile/features/learning/domain/repositories/learning_repository.dart';
import 'package:koinonia_mobile/features/learning/presentation/pages/learning_desk_page.dart';
import 'package:koinonia_mobile/features/learning/presentation/pages/learning_page.dart';
import 'package:koinonia_mobile/features/learning/presentation/providers/learning_providers.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => 'rosa@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Rosa',
    'code': '00000011',
    'communityAccess': true,
    'attendsNeeds': true,
    'roles': ['SECRETARY'],
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Learning implements LearningRepository {
  final sent = <Object?>[];
  Learning now = const Learning();
  LearningBoard desk = const LearningBoard();

  @override
  Future<Learning> all() async => now;
  @override
  Future<void> saveWorkshop(WorkshopDetails details, {Workshop? known}) async =>
      sent.add((details.title, details.startsAt, details.endsAt, known?.id));
  @override
  Future<void> cancelWorkshop(Workshop workshop, String reason) async =>
      sent.add((workshop.id, reason));
  @override
  Future<void> signUp(String workshopId, {String? minorId}) async =>
      sent.add((workshopId, minorId));
  @override
  Future<void> leave(String workshopId, String seatId) async =>
      sent.add('leave $seatId');
  @override
  Future<List<Guest>> guests(
    String workshopId, {
    required bool byOffice,
  }) async {
    sent.add('guests $byOffice');
    return const [Guest(adult: 'Ana', minor: true, minorName: 'Sofía')];
  }

  @override
  Future<void> offerMentor(MentorDraft draft) async =>
      sent.add((Area.describe(draft.areas), draft.about, draft.places));
  @override
  Future<void> withdrawMentor() async => sent.add('withdraw');
  @override
  Future<void> ask(String mentorId, Terms terms, {String? minorId}) async =>
      sent.add((mentorId, terms, minorId));
  @override
  Future<void> answer(Mentoring mentoring, Terms terms) async =>
      sent.add((mentoring.id, terms));
  @override
  Future<void> close(Mentoring mentoring) async => sent.add('close');
  @override
  Future<LearningBoard> board() async => desk;
  @override
  Future<void> publish(Proposal proposal) async =>
      sent.add('publish ${proposal.name}');
  @override
  Future<void> takeDownWorkshop(String id, String reason) async =>
      sent.add((id, reason));
  @override
  Future<void> takeDownMentor(String accountId, String reason) async =>
      sent.add((accountId, reason));
  @override
  Future<void> refuse(Proposal proposal, String reason) async =>
      sent.add((proposal.name, reason));
  @override
  Future<void> stop(String mentoringId) async => sent.add('stop $mentoringId');
}

const _bread = {
  'id': 'w1',
  'title': 'Pan casero',
  'about': 'Una mañana para aprender',
  'place': 'Salón 2',
  'startsAt': '2099-01-10T09:00:00',
  'endsAt': '2099-01-10T12:00:00',
  'capacity': 10,
  'host': 'Leo',
  'hostId': 'h1',
  'mine': false,
  'open': true,
  'free': 2,
  'waiting': 0,
  'minors': true,
  'minorsNow': true,
  'status': 'PUBLISHED',
  'answer': null,
  'version': 2,
  'seats': <dynamic>[],
};

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<_Learning> show(
    WidgetTester tester,
    Widget page,
    void Function(_Learning learning) prepare,
  ) async {
    tester.view.physicalSize = const Size(1200, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final learning = _Learning();
    prepare(learning);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth()),
          phoneLockProvider.overrideWithValue(_Lock()),
          learningRepositoryProvider.overrideWithValue(learning),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
    return learning;
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('se inscribe e inscribe al menor que representa', (tester) async {
    final learning = await show(
      tester,
      const LearningPage(),
      (each) => each.now = Learning(
        minors: const [(id: 's1', name: 'Sofía')],
        workshops: [Workshop.fromJson(_bread)],
      ),
    );
    expect(find.text('Quedan 2 cupos'), findsOneWidget);
    expect(find.textContaining('de 9:00'), findsOneWidget);
    await press(tester, 'Inscribirme');
    await press(tester, 'Inscribir a Sofía');
    expect(learning.sent, [('w1', null), ('w1', 's1')]);
  });

  testWidgets('dice el puesto en la espera y pregunta antes de salir', (
    tester,
  ) async {
    final learning = await show(
      tester,
      const LearningPage(),
      (each) => each.now = Learning(
        workshops: [
          Workshop.fromJson({
            ..._bread,
            'free': 0,
            'waiting': 2,
            'seats': [
              {'id': 'p1', 'minorId': null, 'minorName': null, 'waiting': 2},
            ],
          }),
        ],
      ),
    );
    expect(
      find.text('Estás en la lista de espera, en el puesto 2.'),
      findsOneWidget,
    );
    expect(find.text('Inscribirme'), findsNothing);
    await press(tester, 'Ya no voy');
    expect(learning.sent, isEmpty);
    await press(tester, 'Sí, dejar el cupo');
    expect(learning.sent, ['leave p1']);
  });

  testWidgets('corrige su taller sin perder las horas', (tester) async {
    final learning = await show(
      tester,
      const LearningPage(),
      (each) => each.now = Learning(
        workshops: [
          Workshop.fromJson({
            ..._bread,
            'mine': true,
            'open': false,
            'status': 'REJECTED',
            'answer': 'Falta el lugar',
          }),
        ],
      ),
    );
    expect(find.text('No se publicó. Motivo: Falta el lugar'), findsOneWidget);
    await press(tester, 'Corregir');
    await tester.enterText(find.byType(TextField).first, 'Pan de yuca');
    await press(tester, 'Enviar a la oficina');
    expect(learning.sent, [
      ('Pan de yuca', '2099-01-10T09:00', '2099-01-10T12:00', 'w1'),
    ]);
  });

  testWidgets('acepta lo que pidió el adulto y puede compartir el teléfono', (
    tester,
  ) async {
    final learning = await show(
      tester,
      const LearningPage(),
      (each) => each.now = const Learning(
        mentorings: [
          Mentoring(
            id: 'm1',
            guiding: true,
            other: 'Ana',
            otherId: 'a1',
            topic: 'Aprender Excel',
            weeks: 4,
            status: MentoringState.asked,
            minor: true,
            minorName: 'Sofía',
          ),
        ],
      ),
    );
    expect(
      find.text('Es para Sofía. Habla solo con Ana, nunca con el menor.'),
      findsOneWidget,
    );
    await press(tester, 'Compartir mi teléfono');
    await press(tester, 'Aceptar');
    expect(learning.sent, [
      ('m1', (topic: 'Aprender Excel', weeks: 4, sharesPhone: true)),
    ]);
  });

  testWidgets('pide una mentoría sin compartir el teléfono', (tester) async {
    final learning = await show(
      tester,
      const LearningPage(),
      (each) => each.now = const Learning(
        mentors: [
          Mentor(
            id: 'h1',
            name: 'Leo',
            areas: {Area.study, Area.work},
            about: 'Ayudo con Excel',
            free: 1,
          ),
        ],
      ),
    );
    expect(find.text('Estudio, Trabajo'), findsOneWidget);
    await press(tester, 'Pedir mentoría');
    await tester.enterText(find.byType(TextField).first, 'Aprender Excel');
    await press(tester, 'Enviar');
    expect(learning.sent, [
      ('h1', (topic: 'Aprender Excel', weeks: 4, sharesPhone: false), null),
    ]);
  });

  testWidgets('un menor de edad no ve talleres ni formularios', (tester) async {
    await show(
      tester,
      const LearningPage(),
      (each) => each.now = const Learning(needsAdult: true),
    );
    expect(find.textContaining('son para mayores de edad'), findsOneWidget);
    expect(find.text('Proponer un taller'), findsNothing);
  });

  testWidgets('la oficina publica, retira con motivo y detiene', (
    tester,
  ) async {
    final row = {..._bread, 'signedUp': 0, 'own': false};
    final learning = await show(
      tester,
      const LearningDeskPage(),
      (each) => each.desk = LearningBoard.fromJson({
        'workshops': [
          {...row, 'status': 'WAITING'},
          {...row, 'id': 'w2', 'title': 'Costura', 'signedUp': 1},
        ],
        'mentors': [
          {
            'id': 'h1',
            'name': 'Leo',
            'areas': ['TRADE'],
            'about': 'Carpintería',
            'places': 1,
            'minors': false,
            'status': 'WAITING',
            'own': true,
            'version': 1,
          },
        ],
        'mentorings': [
          {
            'id': 'm1',
            'mentor': 'Leo',
            'person': 'Ana',
            'minor': true,
            'topic': 'Aprender Excel',
            'status': 'ACTIVE',
            'endsOn': '2099-02-01',
            'paused': true,
            'own': false,
          },
        ],
      }),
    );
    expect(find.textContaining('Pan casero'), findsNothing);
    await press(tester, 'Desbloquear');
    // The mentor is of who reads it.
    expect(find.text('Publicar'), findsOneWidget);
    await press(tester, 'Publicar');
    await press(tester, 'Ver inscritos');
    expect(find.text('Sofía, con Ana'), findsOneWidget);
    await press(tester, 'Retirar');
    await tester.enterText(find.byType(TextField).first, 'Hay una denuncia');
    await press(tester, 'Enviar');
    await press(tester, 'Detener');
    await press(tester, 'Sí, detenerla');
    expect(learning.sent.first, 'publish Pan casero');
    expect(learning.sent, contains(('Costura', 'Hay una denuncia')));
    expect(learning.sent, contains('guests true'));
    expect(learning.sent, contains('stop m1'));
  });
}
