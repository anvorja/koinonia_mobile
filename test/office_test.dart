import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_person.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_report.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/office_repository.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_people_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_report_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_reports_page.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';

class _Auth implements AuthRepository {
  Map<String, Object?> flags = {
    'verifiesPeople': true,
    'suspendsPeople': true,
    'attendsReports': true,
    'reviewsPrayers': true,
    'approvesGroups': true,
  };
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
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
        {'role': 'PASTOR'},
      ],
    }),
    if (text == 'luis')
      OfficePerson.fromJson({
        'id': 'p1',
        'displayName': 'Luis',
        'code': '0000AAAA',
        'suspended': done.contains('suspend Amenazas'),
        'self': false,
        'superAdmin': false,
        'suspension': done.contains('suspend Amenazas')
            ? {'reason': 'Amenazas'}
            : null,
        'roles': <Object?>[],
      }),
  ];
  @override
  Future<void> suspend(String personId, String reason) async {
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
  Future<void> reactivate(String personId) async => done.add('reactivate');
}

void main() {
  late _Auth auth;
  late _Lock lock;
  late _Office office;

  setUpAll(() => initializeDateFormatting('es_CO'));
  setUp(() {
    auth = _Auth();
    lock = _Lock();
    office = _Office();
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
          authRepositoryProvider.overrideWithValue(auth),
          officeRepositoryProvider.overrideWithValue(office),
          phoneLockProvider.overrideWithValue(lock),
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
    expect(find.text('Desbloquear'), findsNothing);
  });

  testWidgets('a secretary has no reports nor suspensions', (tester) async {
    auth.flags = {'verifiesPeople': true};
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Verificaciones'), findsOneWidget);
    expect(find.text('Denuncias'), findsNothing);
    expect(find.text('Suspender o reactivar'), findsNothing);
    expect(find.text('Peticiones de oración'), findsNothing);
  });

  testWidgets('the panel says how much waits', (tester) async {
    await open(tester);
    await tap(tester, 'Desbloquear');
    expect(find.text('Todo está al día'), findsOneWidget);
    expect(find.text('1 por atender'), findsOneWidget);
    expect(find.text('No pudimos contar'), findsOneWidget);
  });

  testWidgets('a report is taken, attended and closed', (tester) async {
    await open(tester, '/denuncias');
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('Nadie se ha hecho cargo'), findsOneWidget);
    await tester.tap(find.textContaining('Violencia', findRichText: true));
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
    await tester.enterText(find.byType(TextField).last, 'Amenazas');
    await tap(tester, 'Suspender');
    expect(find.text('Cuenta suspendida. Motivo: Amenazas'), findsOneWidget);
    await tap(tester, 'Reactivar cuenta');
    await tap(tester, 'Sí, reactivar');
    expect(office.done.last, 'reactivate');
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
    for (final path in ['', '/denuncias', '/denuncias/r1', '/personas']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, path);
      await tap(tester, 'Desbloquear');
      for (var step = 0; step < 10; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
      }
    }
  });
}
