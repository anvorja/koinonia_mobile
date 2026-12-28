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
import 'package:koinonia_mobile/features/office/domain/entities/office_declaration.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_person.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_prayer.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_report.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_visit.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/office_repository.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_declaration_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_declarations_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_people_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_prayers_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_report_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_reports_page.dart';
import 'package:koinonia_mobile/features/office/presentation/pages/office_visits_page.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/visits/domain/entities/visit.dart';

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
