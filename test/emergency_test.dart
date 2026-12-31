import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/emergency/domain/entities/emergency.dart';
import 'package:koinonia_mobile/features/emergency/domain/repositories/emergency_repository.dart';
import 'package:koinonia_mobile/features/emergency/presentation/pages/emergencies_page.dart';
import 'package:koinonia_mobile/features/emergency/presentation/pages/emergency_board_page.dart';
import 'package:koinonia_mobile/features/emergency/presentation/providers/emergency_providers.dart';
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
  Future<String?> email() async => 'esteban@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Esteban',
    'code': '00000010',
    'communityAccess': true,
    'roles': ['PASTOR'],
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Emergencies implements EmergencyRepository {
  final sent = <Object?>[];
  bool mayOpen = false;
  List<OpenEmergency> now = [];
  List<EmergencyTask> mine = [];
  EmergencyBoard? desk;

  @override
  Future<CurrentEmergencies> current() async =>
      CurrentEmergencies(open: now, mayOpen: mayOpen);
  @override
  Future<void> answer(String id, OwnAnswer answer) async =>
      sent.add((id, Need.describe(answer.needs), answer.people, answer.place));
  @override
  Future<void> forget(String id) async => sent.add('forget');
  @override
  Future<void> offer(String id, Set<Aid> aids, String details) async =>
      sent.add((Aid.describe(aids), details));
  @override
  Future<void> withdrawOffer(String id) async => sent.add('withdraw');
  @override
  Future<List<EmergencyTask>> tasks() async => mine;
  @override
  Future<void> answerTask(String taskId, {required bool going}) async =>
      sent.add((taskId, going));
  @override
  Future<HelpPlace> place(String taskId) async {
    sent.add('place');
    return (place: 'Calle inventada 7', note: null);
  }

  @override
  Future<void> finish(String taskId) async => sent.add('finish');
  @override
  Future<List<LedEmergency>> led() async => [];
  @override
  Future<void> open(EmergencyDraft draft) async => sent.add(draft.title);
  @override
  Future<EmergencyBoard> board(String id) async => desk!;
  @override
  Future<void> publish(String id, BulletinDraft draft) async =>
      sent.add((draft.text, draft.official, draft.source, draft.tellAll));
  @override
  Future<void> avoid(LedEmergency emergency, String closedZones) async =>
      sent.add(closedZones);
  @override
  Future<void> close(LedEmergency emergency) async => sent.add('close');
  @override
  Future<void> letIn(String id, String accountId) async =>
      sent.add('in $accountId');
  @override
  Future<void> takeOut(String id, String accountId) async =>
      sent.add('out $accountId');
  @override
  Future<void> send(String id, String accountId, Set<String> helpers) async =>
      sent.add((accountId, helpers.join(',')));
  @override
  Future<void> callOff(String id, String taskId) async =>
      sent.add('off $taskId');
}

final _at = DateTime.utc(2026, 12, 29, 15);

final _open = OpenEmergency(
  id: 'e1',
  title: 'Creciente del río',
  zone: 'Alfonso López',
  closedZones: 'El jarillón',
  bulletins: [
    Bulletin(id: 'b1', text: 'Suban al segundo piso', at: _at),
    Bulletin(id: 'b2', text: 'Eviten el puente', at: _at, source: 'Bomberos'),
  ],
);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<_Emergencies> show(
    WidgetTester tester,
    Widget page,
    void Function(_Emergencies emergencies) prepare,
  ) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final emergencies = _Emergencies();
    prepare(emergencies);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth()),
          phoneLockProvider.overrideWithValue(_Lock()),
          emergencyRepositoryProvider.overrideWithValue(emergencies),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
    return emergencies;
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('pide ayuda y ve aparte lo que dicen las autoridades', (
    tester,
  ) async {
    final emergencies = await show(
      tester,
      const EmergenciesPage(),
      (each) => each.now = [_open],
    );
    expect(find.text('Llamar al 123'), findsOneWidget);
    expect(find.text('Lo que dicen las autoridades'), findsOneWidget);
    expect(find.text('Bomberos'), findsOneWidget);
    expect(find.text('Activar una emergencia'), findsNothing);
    await press(tester, 'Necesito ayuda');
    await press(tester, 'Enviar');
    expect(emergencies.sent, isEmpty);
    await press(tester, 'Comida o agua');
    await tester.enterText(find.byType(TextField).at(1), 'Calle 7');
    await press(tester, 'Enviar');
    expect(emergencies.sent, [('e1', 'Comida o agua', 1, 'Calle 7')]);
  });

  testWidgets('el lugar se ve solo cuando todos aceptaron y al pedirlo', (
    tester,
  ) async {
    const waiting = EmergencyTask(
      id: 't1',
      emergency: 'Creciente del río',
      zone: 'Alfonso López',
      helpers: ['Leo', 'Luz'],
    );
    final emergencies = await show(
      tester,
      const EmergenciesPage(),
      (each) => each.mine = [waiting],
    );
    expect(find.text('Alguien necesita ayuda'), findsOneWidget);
    expect(find.text('Ver el lugar'), findsNothing);
    emergencies.mine = const [
      EmergencyTask(
        id: 't1',
        emergency: 'Creciente del río',
        zone: 'Alfonso López',
        helpers: ['Leo', 'Luz'],
        accepted: true,
        going: true,
        name: 'Rosa',
        needs: {Need.food},
        people: 3,
      ),
    ];
    await press(tester, 'Puedo ir');
    expect(emergencies.sent, [('t1', true)]);
    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('Calle inventada 7'), findsNothing);
    await press(tester, 'Ver el lugar');
    expect(find.text('Calle inventada 7'), findsOneWidget);
  });

  testWidgets('activar pregunta antes de avisar a todos', (tester) async {
    final emergencies = await show(
      tester,
      const EmergenciesPage(),
      (each) => each.mayOpen = true,
    );
    await press(tester, 'Activar una emergencia');
    await tester.enterText(find.byType(TextField).first, 'Creciente');
    await press(tester, 'Activar y avisar a todos');
    expect(emergencies.sent, isEmpty);
    await press(tester, 'Sí, activar');
    expect(emergencies.sent, ['Creciente']);
  });

  testWidgets('quien dirige desbloquea y nunca envía a una sola persona', (
    tester,
  ) async {
    final emergencies = await show(
      tester,
      const EmergencyBoardPage(id: 'e1'),
      (each) => each.desk = EmergencyBoard(
        emergency: LedEmergency(
          id: 'e1',
          title: 'Creciente del río',
          openedAt: _at,
          version: 1,
        ),
        well: 2,
        people: 7,
        requests: [
          HelpRequest(
            accountId: 'a1',
            name: 'Rosa',
            needs: const {Need.food},
            people: 3,
            at: _at,
            place: 'Calle inventada 7',
          ),
        ],
        helpers: const [(id: 'h1', name: 'Leo'), (id: 'h2', name: 'Luz')],
        trusted: const [(id: 'h3', name: 'Tere')],
        pastor: true,
      ),
    );
    expect(find.text('Rosa'), findsNothing);
    await press(tester, 'Desbloquear');
    expect(find.text('Rosa'), findsOneWidget);
    await press(tester, 'Enviar personas');
    await press(tester, 'Leo');
    await press(tester, 'El lugar no está en una zona cerrada');
    await press(tester, 'Pedirles que vayan');
    expect(emergencies.sent, isEmpty);
    await press(tester, 'Luz');
    await press(tester, 'Pedirles que vayan');
    expect(emergencies.sent, [('a1', 'h1,h2')]);
    await press(tester, 'Publicar un mensaje');
    await tester.enterText(find.byType(TextField).first, 'Eviten el puente');
    await press(tester, 'Es de una entidad oficial');
    await tester.enterText(find.byType(TextField).at(1), 'Bomberos');
    await press(tester, 'Publicar');
    expect(emergencies.sent.last, (
      'Eviten el puente',
      true,
      'Bomberos',
      false,
    ));
    await press(tester, 'Elige a una persona');
    await press(tester, 'Tere');
    await press(tester, 'Agregar');
    expect(emergencies.sent.last, 'in h3');
    await press(tester, 'Cerrar la emergencia');
    await press(tester, 'Sí, cerrarla');
    expect(emergencies.sent.last, 'close');
  });
}
