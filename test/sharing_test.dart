import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/network/api_client.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/office/data/repositories/office_repository_impl.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/sharing/data/repositories/sharing_repository_impl.dart';
import 'package:koinonia_mobile/features/sharing/data/repositories/store_repository_impl.dart';
import 'package:koinonia_mobile/features/sharing/domain/entities/sharing.dart';
import 'package:koinonia_mobile/features/sharing/domain/repositories/sharing_repository.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/sharing_desk_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/sharing_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/providers/sharing_providers.dart';
import 'package:koinonia_mobile/features/sharing/presentation/providers/store_providers.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  bool attendsNeeds = true;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => 'ximena@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Ximena',
    'code': '00000011',
    'communityAccess': true,
    'roles': ['SECRETARY'],
    'attendsNeeds': attendsNeeds,
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

/// The server: what it answers and what it was asked to change.
class _Api implements ApiClient {
  final answers = <String, Map<String, dynamic>>{};
  final read = <String>[];
  final sent = <(String, Object?)>[];

  @override
  Future<T> get<T>(String path) async {
    read.add(path);
    return answers[path] as T;
  }

  Future<T> _save<T>(String path, Object? body) async {
    sent.add((path.replaceFirst('/api/v1/', ''), body));
    return null as T;
  }

  @override
  Future<T> post<T>(String path, Object body, {Duration? wait}) =>
      _save('POST $path', body);
  @override
  Future<T> put<T>(String path, Object body) => _save('PUT $path', body);
  @override
  Future<T> patch<T>(String path, Object body) => _save('PATCH $path', body);
  @override
  Future<void> delete(String path) => _save<Object?>('DELETE $path', null);
}

const _catalogue = '/api/v1/community/sharing';
const _own = '/api/v1/me/sharing';
const _medicines = '/api/v1/me/medicines';
const _desk = '/api/v1/admin/sharing';
const _created = '2026-12-29T15:00:00Z';

Map<String, dynamic> _nothing() => {
  'requirement': null,
  'gifts': <Object?>[],
  'needs': <Object?>[],
  'things': <Object?>[],
  'lent': <Object?>[],
  'borrowed': <Object?>[],
};

Map<String, dynamic> _loan({
  String status = 'ASKED',
  bool out = false,
  String? phone,
  String firstDay = '2020-01-04',
}) => {
  'id': 'l1',
  'thingId': 't1',
  'title': 'Taladro',
  'conditions': 'Devolverlo limpio',
  'other': 'Beto',
  'firstDay': firstDay,
  'lastDay': '2099-01-05',
  'message': null,
  'status': status,
  'iSaid': false,
  'otherSaid': false,
  'out': out,
  'phone': phone,
  'problems': <Object?>[],
};

Map<String, dynamic> _gift({
  String id = 'g1',
  String title = 'Cuna',
  String status = 'WAITING',
  String? expiresOn,
  bool atChurch = false,
  bool mine = false,
}) => {
  'id': id,
  'title': title,
  'details': null,
  'giver': 'Ana',
  'mine': mine,
  'status': status,
  'atChurch': atChurch,
  'expiresOn': expiresOn,
  'prescription': expiresOn != null,
  'checked': false,
  'createdAt': _created,
  'version': 2,
};

Map<String, dynamic> _need({
  String status = 'WAITING',
  bool medicine = false,
  bool ready = false,
  String? gift,
}) => {
  'id': 'n1',
  'person': 'Beto',
  'mine': false,
  'what': 'Un antibiótico',
  'medicine': medicine,
  'status': status,
  'giftId': gift == null ? null : 'g1',
  'gift': gift,
  'ready': ready,
  'prescription': gift != null,
  'createdAt': _created,
  'version': 1,
};

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  late _Api api;
  late _Auth auth;

  setUp(() {
    auth = _Auth();
    api = _Api()
      ..answers[_catalogue] = {'gifts': <Object?>[], 'things': <Object?>[]}
      ..answers[_own] = _nothing()
      ..answers[_medicines] = {'cleared': false, 'waiting': <Object?>[]}
      ..answers[_desk] = {
        'gifts': <Object?>[],
        'needs': <Object?>[],
        'things': <Object?>[],
        'problems': <Object?>[],
        'medicinesChecked': true,
      };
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
          sharingRepositoryProvider.overrideWithValue(
            SharingRepositoryImpl(api),
          ),
          storeRepositoryProvider.overrideWithValue(StoreRepositoryImpl(api)),
          phoneLockProvider.overrideWithValue(_Lock()),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      // It may be above: a form that closes leaves the page further down.
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
    }
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await show(tester, find.text(text));
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String label, String text) async {
    final field = find.descendant(
      of: find.byWidgetPredicate(
        (each) => each is Semantics && each.properties.label == label,
      ),
      matching: find.byType(TextField),
    );
    await show(tester, field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  testWidgets('a medicine is given with what the office must know', (
    tester,
  ) async {
    await open(tester, const SharingPage());
    await tap(tester, 'Donar algo');
    await write(tester, 'Qué donas', 'Amoxicilina');
    expect(find.text('Fecha de vencimiento'), findsNothing);
    await tap(tester, 'Es una medicina');
    expect(find.text('Fecha de vencimiento'), findsOneWidget);
    await tap(tester, 'Exige fórmula médica');
    await tap(
      tester,
      'Está cerrada y en su empaque, no es de control especial y no necesita '
      'nevera',
    );
    await tap(tester, 'Donar');
    expect(api.sent.single.$1, 'POST me/gifts');
    expect(api.sent.single.$2, {
      'title': 'Amoxicilina',
      'details': '',
      'medicine': {'expiresOn': null, 'prescription': true, 'fit': true},
    });
  });

  testWidgets('someone asks for what is there and for what is not', (
    tester,
  ) async {
    api.answers[_catalogue]!['gifts'] = [
      {'id': 'g1', 'title': 'Cuna', 'details': null},
    ];
    await open(tester, const SharingPage());
    await tap(tester, 'Lo necesito');
    expect(find.textContaining('solo ellos lo ven'), findsOneWidget);
    await tap(tester, 'Pedir algo que necesito');
    await write(tester, 'Qué necesitas', 'Pañales etapa 3');
    await tap(tester, 'Pedir');
    expect(
      [for (final (_, body) in api.sent) body],
      [
        {'giftId': 'g1', 'what': null, 'medicine': false},
        {'giftId': null, 'what': 'Pañales etapa 3', 'medicine': false},
      ],
    );
  });

  testWidgets('nobody takes part without what is missing', (tester) async {
    api.answers[_own]!['requirement'] = 'ADULT';
    await open(tester, const SharingPage());
    expect(find.text('Ir a Tus datos'), findsOneWidget);
    expect(find.text('Donar algo'), findsNothing);
    expect(find.text('Prestar algo'), findsNothing);
  });

  testWidgets('the owner offers, accepts and tells what went wrong', (
    tester,
  ) async {
    api.answers[_own]!['lent'] = [_loan()];
    await open(tester, const SharingPage());
    expect(find.text('Espera tu respuesta'), findsOneWidget);
    await tap(tester, 'Aceptar');
    await write(tester, 'Tu teléfono (opcional)', '3001234567');
    api.answers[_own]!['lent'] = [
      _loan(status: 'LENT', out: true, phone: '+573001112233'),
    ];
    await tap(tester, 'Aceptar el préstamo');
    await show(tester, find.text('Lo tiene Beto'));
    expect(find.text('Lo tiene Beto'), findsOneWidget);
    expect(find.text('Llamar al +573001112233'), findsOneWidget);
    expect(find.text('Cancelar el préstamo'), findsNothing);
    await tap(tester, 'Contar que algo salió mal');
    await write(tester, '¿Qué pasó?', 'No lo devuelve');
    await tap(tester, 'Enviar');
    await tap(tester, 'Ya se devolvió');
    await tap(tester, 'Sí, se devolvió');
    await tap(tester, 'Prestar algo');
    await write(tester, 'Qué prestas', 'Carpa');
    await write(tester, 'Tus condiciones', 'Guardarla seca');
    await tap(tester, 'Prestar');
    expect(api.sent.map((each) => each.$2), [
      {'accepted': true, 'phone': '3001234567'},
      {'text': 'No lo devuelve'},
      {'back': true},
      {'title': 'Carpa', 'details': '', 'conditions': 'Guardarla seca'},
    ]);
  });

  testWidgets('a loan is not handed over before its first day', (tester) async {
    api.answers[_own]!['borrowed'] = [
      _loan(status: 'ACCEPTED', firstDay: '2099-01-04'),
    ];
    await open(tester, const SharingPage());
    expect(find.text('Ya se entregó'), findsNothing);
    await tap(tester, 'Cancelar el préstamo');
    await tap(tester, 'Sí, cancelar');
    expect(api.sent.single.$1, contains('DELETE'));
  });

  testWidgets('what is lent shows when it is taken and never to its owner', (
    tester,
  ) async {
    Map<String, dynamic> thing(String id, {required bool mine}) => {
      'id': id,
      'title': 'Carpa $id',
      'details': null,
      'conditions': 'Guardarla seca',
      'owner': 'Beto',
      'mine': mine,
      'taken': [
        {'firstDay': '2099-01-04', 'lastDay': '2099-01-04'},
      ],
    };
    api.answers[_catalogue]!['things'] = [
      thing('t1', mine: false),
      thing('t2', mine: true),
    ];
    await open(tester, const SharingPage());
    await show(tester, find.text('Es tuyo'));
    expect(find.text('Ocupado: 4 de enero de 2099'), findsNWidgets(2));
    await tap(tester, 'Pedir prestado');
    expect(find.text('Desde'), findsOneWidget);
    // Without the days there is nothing to send.
    await tap(tester, 'Pedir');
    expect(api.sent, isEmpty);
  });

  testWidgets('who receives confirms it, and who gave reads why not', (
    tester,
  ) async {
    api.answers[_own]!
      ..['needs'] = [
        {
          'id': 'n1',
          'what': 'Pañales',
          'medicine': false,
          'status': 'HANDED',
          'gift': 'Pañales etapa 3',
          'ready': false,
          'prescription': false,
          'reason': null,
        },
      ]
      ..['gifts'] = [
        {
          'id': 'g1',
          'title': 'Cuna',
          'details': null,
          'status': 'RETURNED',
          'atChurch': false,
          'expiresOn': null,
          'reason': 'Está rota',
        },
      ];
    await open(tester, const SharingPage());
    await tap(tester, 'Ya lo recibí');
    expect(find.text('No se pudo recibir: Está rota'), findsOneWidget);
    await tap(tester, 'Retirar');
    await tap(tester, 'Sí, retirarlo');
    expect(api.sent.map((each) => each.$1), [
      contains('needs/n1/confirmation'),
      contains('gifts/g1'),
    ]);
  });

  testWidgets('nobody makes a medicine easier to get', (tester) async {
    api.answers[_medicines] = {
      'cleared': true,
      'waiting': [
        {
          'id': 'g1',
          'title': 'Amoxicilina',
          'details': null,
          'expiresOn': '2099-01-04',
          'prescription': true,
        },
      ],
    };
    await open(tester, const SharingPage());
    await tap(tester, 'Exige fórmula médica');
    await tap(tester, 'Está bien');
    await tap(tester, 'No se puede entregar');
    await write(tester, 'Por qué no se puede entregar', 'El empaque está roto');
    await tap(tester, 'Enviar');
    expect(api.sent.map((each) => each.$2), [
      {'good': true, 'prescription': true},
      {'good': false, 'reason': 'El empaque está roto'},
    ]);
  });

  testWidgets('the office publishes, receives and chooses for whom', (
    tester,
  ) async {
    api.answers[_desk]!
      ..['medicinesChecked'] = false
      ..['gifts'] = [
        _gift(id: 'g2'),
        _gift(
          title: 'Amoxicilina',
          status: 'AVAILABLE',
          expiresOn: '2099-01-04',
        ),
      ]
      ..['needs'] = [_need(medicine: true)];
    await open(tester, const SharingDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Publicar');
    await tap(tester, 'Elegir qué se le entrega');
    await tap(tester, 'Elige una');
    await tester.tap(find.text('Amoxicilina (todavía no llega)').last);
    await tester.pumpAndSettle();
    await tap(tester, 'Entregarle esto');
    expect(find.textContaining('Nadie puede revisar'), findsOneWidget);
    await tap(tester, 'Ya llegó a la iglesia');
    await tap(tester, 'Sí, ya llegó');
    expect(
      api.sent,
      [
        (contains('gifts/g2/publication'), {'version': 2}),
        (contains('needs/n1/gift'), {'giftId': 'g1', 'version': 1}),
        (contains('gifts/g1/arrival'), {'version': 2}),
      ].map(
        (each) => isA<(String, Object?)>()
            .having((sent) => sent.$1, 'path', each.$1)
            .having((sent) => sent.$2, 'body', each.$2),
      ),
    );
  });

  testWidgets('a medicine is not for who asked for something else', (
    tester,
  ) async {
    api.answers[_desk]!
      ..['gifts'] = [_gift(status: 'AVAILABLE', expiresOn: '2099-01-04')]
      ..['needs'] = [_need()];
    await open(tester, const SharingDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Elegir qué se le entrega');
    expect(
      find.textContaining('no hay donaciones disponibles'),
      findsOneWidget,
    );
  });

  testWidgets('nothing with a prescription is handed over without it', (
    tester,
  ) async {
    api.answers[_desk]!['needs'] = [
      _need(status: 'ASSIGNED', medicine: true, ready: true, gift: 'Jarabe'),
    ];
    await open(tester, const SharingDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Ya se entregó');
    await tap(tester, 'Sí, ya se entregó');
    expect(api.sent, isEmpty);
    await tap(tester, 'Vi la fórmula médica vigente');
    await tap(tester, 'Sí, ya se entregó');
    expect(api.sent.single.$2, {'prescriptionSeen': true, 'version': 1});
  });

  testWidgets('a pastor closes a problem, and nobody attends their own', (
    tester,
  ) async {
    api.answers[_desk]!
      ..['gifts'] = [_gift(mine: true)]
      ..['problems'] = [
        {
          'id': 'p1',
          'title': 'Taladro',
          'owner': 'Ana',
          'borrower': 'Beto',
          'fromOwner': true,
          'text': 'No lo devuelve',
          'out': true,
          'createdAt': _created,
        },
      ];
    await open(tester, const SharingDeskPage());
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('Lo atiende otra persona'), findsOneWidget);
    expect(find.text('Publicar'), findsNothing);
    await tap(tester, 'Escribir qué acordaron');
    await tap(tester, 'El préstamo termina aquí');
    await write(tester, 'Qué acordaron', 'Lo paga en dos partes');
    await tap(tester, 'Guardar y cerrar');
    expect(api.sent.single.$2, {
      'outcome': 'Lo paga en dos partes',
      'ended': true,
    });
  });

  testWidgets('the needs are only for the office', (tester) async {
    auth.attendsNeeds = false;
    await open(tester, const SharingDeskPage());
    expect(find.textContaining('no tiene permiso'), findsOneWidget);
    expect(api.read, isNot(contains(_desk)));
  });

  testWidgets('both pages fit with text at double size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    api.answers[_own]!
      ..['lent'] = [_loan()]
      ..['borrowed'] = [
        _loan(status: 'LENT', out: true, phone: '+573001112233'),
      ];
    api.answers[_desk]!
      ..['gifts'] = [
        _gift(),
        _gift(id: 'g2', status: 'ASSIGNED', expiresOn: '2099-01-04'),
      ]
      ..['needs'] = [_need(medicine: true)];
    for (final page in [const SharingPage(), const SharingDeskPage()]) {
      await open(tester, page);
      if (page is SharingDeskPage) await tap(tester, 'Desbloquear');
      for (var step = 0; step < 8; step++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    }
  });

  test('counting what waits does not open what each person needs', () async {
    api.answers['$_desk/waiting'] = {'count': 3};
    expect(await OfficeRepositoryImpl(api).waiting(OfficeWork.sharing), 3);
    expect(api.read, ['$_desk/waiting']);
  });

  test('the days of a loan go as the server reads them', () async {
    final SharingRepository sharing = SharingRepositoryImpl(api);
    await sharing.borrow('t1', DateTime(2027, 2), DateTime(2027, 2, 3), '', '');
    await sharing.lend(
      'Carpa',
      '',
      'Seca',
      thing: OwnThing.fromJson(const {
        'id': 't1',
        'title': 'Carpa',
        'conditions': 'Seca',
        'status': 'AVAILABLE',
        'version': 4,
      }),
    );
    expect(api.sent.first.$2, {
      'firstDay': '2027-02-01',
      'lastDay': '2027-02-03',
      'message': '',
      'phone': '',
    });
    expect(api.sent.last.$2, containsPair('version', 4));
  });
}
