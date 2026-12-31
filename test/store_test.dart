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
import 'package:koinonia_mobile/features/sharing/domain/entities/store.dart';
import 'package:koinonia_mobile/features/sharing/domain/repositories/store_repository.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/sharing_desk_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/sharing_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/store_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/pages/wanted_page.dart';
import 'package:koinonia_mobile/features/sharing/presentation/providers/sharing_providers.dart';
import 'package:koinonia_mobile/features/sharing/presentation/providers/store_providers.dart';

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
  Future<String?> email() async => 'ximena@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Ximena',
    'code': '00000011',
    'communityAccess': true,
    'roles': ['SECRETARY'],
    'attendsNeeds': true,
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

/// The server: what it answers and what it was asked to change.
class _Api implements ApiClient {
  final answers = <String, Object?>{};
  final read = <String>[];
  final sent = <(String, Object?)>[];

  @override
  Future<T> get<T>(String path) async {
    read.add(path);
    return answers[path.replaceFirst('/api/v1/', '')] as T;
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

const _moment = '2026-12-29T15:00:00Z';

Map<String, dynamic> _access({
  bool works = true,
  bool officer = false,
  bool keeper = false,
  bool health = false,
}) => {
  'works': works,
  'officer': officer,
  'keeper': keeper,
  'health': health,
  'waiting': 2,
};

Map<String, dynamic> _supply({
  String id = 'l1',
  String category = 'FOOD',
  String name = 'Atún',
  String measure = 'CAN',
  int quantity = 12,
  Map<String, dynamic> more = const {},
}) => {
  'id': id,
  'category': category,
  'name': name,
  'size': null,
  'measure': measure,
  'quantity': quantity,
  'expiresOn': '2099-01-04',
  'expired': false,
  'soon': false,
  'prescription': false,
  'needsCheck': false,
  'version': 3,
  ...more,
};

final _syrup = _supply(
  id: 'l2',
  category: 'MEDICINES',
  name: 'Jarabe',
  measure: 'BOTTLE',
  quantity: 1,
  more: {'needsCheck': true},
);

void main() {
  setUpAll(() => initializeDateFormatting('es_CO'));

  late _Api api;

  setUp(() {
    api = _Api()
      ..answers['community/sharing'] = {
        'gifts': <Object?>[],
        'things': <Object?>[],
      }
      ..answers['me/sharing'] = {
        'requirement': null,
        'gifts': <Object?>[],
        'needs': <Object?>[],
        'things': <Object?>[],
        'lent': <Object?>[],
        'borrowed': <Object?>[],
      }
      ..answers['me/medicines'] = {'cleared': false, 'waiting': <Object?>[]}
      ..answers['me/supplies'] = <Object?>[]
      ..answers['me/store'] = _access(works: false)
      ..answers['supplies/wanted'] = <Object?>[
        {
          'category': 'CLOTHES',
          'level': 'ENOUGH',
          'note': 'Ya hay mucha ropa',
          'changedAt': _moment,
        },
        {
          'category': 'FOOD',
          'level': 'URGENT',
          'note': 'Enlatados',
          'changedAt': _moment,
        },
      ]
      ..answers['store'] = {
        'offers': <Object?>[],
        'lots': <Object?>[_supply()],
      }
      ..answers['store/handovers'] = <Object?>[]
      ..answers['store/kits'] = <Object?>[]
      ..answers['store/deliveries'] = <Object?>[];
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1220, 2712);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth()),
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
      // It may be above.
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

  testWidgets('anyone reads what is needed, the most urgent first', (
    tester,
  ) async {
    await open(tester, const WantedPage());
    expect(find.text('Enlatados'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Urgente')).dy,
      lessThan(tester.getTopLeft(find.text('Por ahora no, gracias')).dy),
    );
    expect(api.read, ['/api/v1/supplies/wanted']);
  });

  testWidgets('something better is suggested when there is plenty', (
    tester,
  ) async {
    api.answers['me/supplies'] = [
      _supply(id: 'o1', more: {'status': 'EXPECTED', 'reason': null}),
    ];
    await open(tester, const SharingPage());
    expect(find.text('Abrir el inventario'), findsNothing);
    await tap(tester, 'Ya no lo traigo');
    await tap(tester, 'Sí, quitarlo');
    await tap(tester, 'Traer insumos');
    await tap(tester, 'Voy a traerlo');
    expect(api.sent, hasLength(1));
    await tap(tester, 'Elige una');
    await tap(tester, 'Ropa y calzado');
    expect(find.text('Por ahora hay suficiente de esto.'), findsOneWidget);
    expect(
      find.text('Alimentos no perecederos y enlatados (urgente)'),
      findsOneWidget,
    );
    await write(tester, 'Qué es', 'Camisetas');
    await write(tester, 'Talla (opcional)', 'M');
    await write(tester, 'Cantidad', '4');
    await tap(tester, 'Voy a traerlo');
    expect(api.sent.first.$1, 'DELETE me/supplies/o1');
    expect(api.sent.last.$2, {
      'category': 'CLOTHES',
      'name': 'Camisetas',
      'size': 'M',
      'measure': 'UNIT',
      'quantity': 4,
      'fit': false,
    });
  });

  testWidgets('who keeps the inventory counts, corrects and says why', (
    tester,
  ) async {
    api
      ..answers['me/store'] = _access(keeper: true)
      ..answers['store'] = {
        'offers': [
          _supply(
            id: 'o1',
            category: 'HYGIENE',
            name: 'Jabón',
            measure: 'UNIT',
            more: {'giver': 'Beto', 'mine': false, 'createdAt': _moment},
          ),
        ],
        'lots': [_supply()],
      }
      ..answers['store/lots/l1/movements'] = [
        {
          'kind': 'DISCARDED',
          'change': -2,
          'reason': 'Golpeadas',
          'who': 'Paola',
          'when': _moment,
        },
      ];
    await open(tester, const StorePage());
    expect(api.read, isNot(contains('/api/v1/store/handovers')));
    await tap(tester, 'Desbloquear');
    expect(find.text('Qué se necesita hoy'), findsNothing);
    await tap(tester, 'Ya llegó');
    await write(tester, 'Cantidad', '10');
    await tap(tester, 'Sumar al inventario');
    expect(api.sent.single.$1, 'POST store/offers/o1/arrival');
    expect(api.sent.single.$2, containsPair('quantity', 10));
    await tap(tester, 'Ver movimientos');
    expect(
      find.textContaining('-2 Se descartó: Golpeadas', findRichText: true),
      findsOneWidget,
    );
    await tap(tester, 'Descartar');
    await write(tester, 'Cuánto se descarta', '2');
    await write(tester, 'Motivo', 'Latas golpeadas');
    await tap(tester, 'Sí, descartar');
    expect(api.sent.last.$1, 'POST store/lots/l1/discard');
    expect(api.sent.last.$2, {
      'quantity': 2,
      'reason': 'Latas golpeadas',
      'version': 3,
    });
  });

  testWidgets('food is not counted without its expiry date', (tester) async {
    api.answers['me/store'] = _access(keeper: true);
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Anotar lo que llegó');
    await tap(tester, 'Elige una');
    expect(find.text('Medicinas'), findsNothing);
    await tap(tester, 'Agua y otras bebidas');
    await write(tester, 'Qué es', 'Agua');
    await write(tester, 'Cantidad', '6');
    await tap(tester, 'Sumar al inventario');
    expect(find.text('Escribe la fecha de vencimiento.'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('the office says what is needed and gives to an institution', (
    tester,
  ) async {
    api
      ..answers['me/store'] = _access(officer: true)
      ..answers['store'] = {
        'offers': <Object?>[],
        'lots': [_supply(), _syrup],
      }
      ..answers['store/deliveries'] = [
        {
          'id': 'd1',
          'number': 7,
          'kind': 'INSTITUTION',
          'destination': 'Alcaldía de Cali',
          'recipient': 'Rosa Mena',
          'role': 'Gestora',
          'who': 'Ximena',
          'createdAt': _moment,
          'lines': [_supply(quantity: 5)],
        },
      ];
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Ver acta');
    expect(find.text('Recibió Rosa Mena, Gestora'), findsOneWidget);
    expect(find.text('Atún: 5 latas'), findsOneWidget);
    await tap(tester, 'Nueva entrega');
    await write(tester, 'Institución', 'Alcaldía de Cali');
    await write(tester, 'Nombre de quien recibe', 'Rosa Mena');
    await write(tester, 'Cargo de quien recibe', 'Gestora');
    await tap(tester, 'Registrar la entrega');
    expect(api.sent, isEmpty);
    // It has not been checked, so it cannot leave.
    expect(find.bySemanticsLabel('Jarabe'), findsNothing);
    await write(tester, 'Atún', '5');
    await tap(tester, 'Registrar la entrega');
    expect(api.sent.single.$1, 'POST store/deliveries/institution');
    expect(api.sent.single.$2, {
      'institution': 'Alcaldía de Cali',
      'recipient': 'Rosa Mena',
      'role': 'Gestora',
      'lines': [
        {'lotId': 'l1', 'quantity': 5},
      ],
    });
    await tap(tester, 'Cambiar');
    await tap(tester, 'Guardar');
    expect(api.sent, hasLength(1));
    await tap(tester, 'Elige una');
    await tap(tester, 'Se necesita');
    await tap(tester, 'Guardar');
    expect(api.sent.last.$2, {
      'category': 'OTHER',
      'level': 'NEEDED',
      'note': '',
    });
  });

  testWidgets('the health team checks a medicine and hands it over', (
    tester,
  ) async {
    api
      ..answers['me/store'] = _access(health: true)
      ..answers['store'] = {
        'offers': <Object?>[],
        'lots': [_syrup],
      }
      ..answers['store/handovers'] = [
        {
          'needId': 'n1',
          'person': 'Beto',
          'mine': false,
          'able': true,
          'prescription': true,
          'lines': [_syrup],
          'version': 2,
        },
      ];
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    expect(find.text('Por llegar'), findsNothing);
    await tap(tester, 'Ya se entregó');
    await tap(tester, 'Sí, ya se entregó');
    expect(api.sent, isEmpty);
    await tap(tester, 'Vi la fórmula médica vigente');
    await tap(tester, 'Sí, ya se entregó');
    await tap(tester, 'Exige fórmula médica');
    await tap(tester, 'Está bien');
    expect(
      [for (final (path, body) in api.sent) '$path $body'],
      [
        'POST store/handovers/n1 {prescriptionSeen: true, version: 2}',
        'POST store/lots/l2/check {good: true, prescription: true}',
      ],
    );
  });

  testWidgets('the office sets something apart for a person', (tester) async {
    api
      ..answers['me/store'] = _access(officer: true)
      ..answers['admin/sharing'] = {
        'gifts': <Object?>[],
        'things': <Object?>[],
        'problems': <Object?>[],
        'medicinesChecked': true,
        'needs': [
          {
            'id': 'n1',
            'person': 'Beto',
            'mine': false,
            'what': 'Un mercado',
            'medicine': false,
            'status': 'WAITING',
            'giftId': null,
            'gift': null,
            'ready': false,
            'prepared': false,
            'prescription': false,
            'createdAt': _moment,
            'version': 1,
          },
        ],
      };
    await open(tester, const SharingDeskPage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Elegir del inventario');
    await write(tester, 'Atún', '2');
    await tap(tester, 'Separar para entregar');
    expect(api.sent.single.$1, 'POST admin/needs/n1/supplies');
    expect(api.sent.single.$2, {
      'version': 1,
      'lines': [
        {'lotId': 'l1', 'quantity': 2},
      ],
    });
  });

  final kit = {
    'id': 'k1',
    'name': 'Mercado básico',
    'families': 10,
    'complete': 4,
    'version': 2,
    'lines': [
      {..._supply(quantity: 3), 'have': 12, 'missing': 18},
    ],
  };

  testWidgets('the office sees for how many families there is enough', (
    tester,
  ) async {
    api
      ..answers['me/store'] = _access(officer: true)
      ..answers['store/kits'] = [kit];
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    await show(tester, find.text('Alcanza para 4 de 10 familias'));
    expect(
      find.text('Atún: 3 latas por familia. Hay 12. Falta: 18 latas'),
      findsOneWidget,
    );
    await tap(tester, 'Pedir lo que falta');
    expect(find.textContaining('hace falta: Atún.'), findsOneWidget);
    await tap(tester, 'Pedirlo');
    expect(api.sent.single.$1, 'POST admin/kits/k1/request');

    await tap(tester, 'Nuevo mercado');
    await tap(tester, 'Guardar mercado');
    expect(api.sent, hasLength(1));
    await write(tester, 'Nombre', 'Mercado grande');
    await write(tester, 'Para cuántas familias lo quieres', '5');
    await tap(tester, 'Elige una cosa');
    await tap(tester, 'Atún, por latas');
    await write(tester, 'Cantidad por familia', '6');
    await tap(tester, 'Agregar');
    expect(find.text('Atún: 6 latas'), findsOneWidget);
    await tap(tester, 'Elige una');
    await tap(tester, 'Aseo');
    await write(tester, 'Qué es', 'Jabón');
    // It is saved even without pressing the button to add it.
    await write(tester, 'Cantidad por familia', '1');
    await tap(tester, 'Guardar mercado');
    expect(api.sent.last.$1, 'POST admin/kits');
    expect(api.sent.last.$2, {
      'name': 'Mercado grande',
      'families': 5,
      'version': 0,
      'lines': [
        {
          'category': 'FOOD',
          'name': 'Atún',
          'size': '',
          'measure': 'CAN',
          'quantity': 6,
        },
        {
          'category': 'HYGIENE',
          'name': 'Jabón',
          'size': '',
          'measure': 'UNIT',
          'quantity': 1,
        },
      ],
    });
    await tap(tester, 'Quitar');
    await tap(tester, 'Quitar mercado');
    expect(api.sent.last.$1, 'DELETE admin/kits/k1');
  });

  testWidgets('a delivery is filled with what some families receive', (
    tester,
  ) async {
    api
      ..answers['me/store'] = _access(keeper: true)
      ..answers['store/kits'] = [kit]
      ..answers['store/kits/k1/pick?families=2'] = [
        {'lotId': 'l1', 'quantity': 6},
      ];
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    await tap(tester, 'Nueva entrega');
    expect(find.text('Nuevo mercado'), findsNothing);
    await tap(tester, 'Ninguno');
    await tap(tester, 'Mercado básico: alcanza para 4');
    await write(tester, 'Para cuántas familias', '2');
    await tap(tester, 'Llenar cantidades');
    expect(find.text('6'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('it is closed for who has nothing to do in it', (tester) async {
    await open(tester, const StorePage());
    await tap(tester, 'Desbloquear');
    expect(find.textContaining('El inventario es para'), findsOneWidget);
    expect(api.read, isNot(contains('/api/v1/store')));
  });

  test('the office counts what waits without opening the names', () async {
    expect(await OfficeRepositoryImpl(api).waiting(OfficeWork.store), 2);
    expect(api.read, ['/api/v1/me/store']);
  });

  test('a day is sent without its hour, and totals are not mixed', () async {
    final Arrival arrival = (
      supply: const Supply(
        category: Category.food,
        name: 'Arroz',
        size: null,
        measure: Measure.kilo,
        quantity: 3,
      ),
      expiresOn: DateTime(2099, 1, 4),
      prescription: false,
      fit: false,
    );
    await StoreRepositoryImpl(api).receive(arrival);
    expect(api.sent.single.$1, 'POST store/lots');
    expect(api.sent.single.$2, containsPair('expiresOn', '2099-01-04'));
    final store = Store.fromJson({
      'offers': <Object?>[],
      'lots': [
        _supply(),
        _supply(quantity: 1),
        _supply(measure: 'KILO', quantity: 1),
      ],
    });
    expect(store.totalOf(Category.food), '13 latas, 1 kilo');
  });
}
