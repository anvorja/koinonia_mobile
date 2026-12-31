import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/agenda/domain/entities/church_event.dart';
import 'package:koinonia_mobile/features/agenda/presentation/widgets/directions.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/market/domain/entities/market.dart';
import 'package:koinonia_mobile/features/market/domain/repositories/market_repository.dart';
import 'package:koinonia_mobile/features/market/presentation/pages/market_desk_page.dart';
import 'package:koinonia_mobile/features/market/presentation/pages/market_page.dart';
import 'package:koinonia_mobile/features/market/presentation/providers/market_providers.dart';
import 'package:koinonia_mobile/features/nearby/domain/entities/nearby.dart';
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

/// Who runs the platform: looks, and takes down what should not be there.
class _Boss extends _Auth {
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Kandres',
    'code': '00000013',
    'communityAccess': false,
    'roles': ['SUPER_ADMIN'],
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Market implements MarketRepository {
  final sent = <Object?>[];
  Market now = const Market();
  List<ReviewedAd> desk = const [];
  List<ReceivedApplication> people = const [];

  @override
  Future<Market> all() async => now;
  @override
  Future<void> save(AdDetails details, {OwnAd? known}) async =>
      sent.add((details.toJson(), known?.id));
  @override
  Future<void> confirm(OwnAd ad) async => sent.add('confirm ${ad.id}');
  @override
  Future<void> close(OwnAd ad) async => sent.add('close ${ad.id}');
  @override
  Future<List<ReceivedApplication>> received(String adId) async => people;
  @override
  Future<void> answer(
    String applicationId,
    String? reply, {
    required bool chosen,
  }) async => sent.add((applicationId, chosen, reply));
  @override
  Future<void> apply(
    String jobId,
    String message, {
    required bool sharesPhone,
  }) async => sent.add((jobId, message, sharesPhone));
  @override
  Future<void> withdraw(String applicationId) async =>
      sent.add('withdraw $applicationId');
  @override
  Future<List<ReviewedAd>> board() async => desk;
  @override
  Future<void> publish(ReviewedAd reviewed) async =>
      sent.add('publish ${reviewed.ad.id}');
  @override
  Future<void> takeDown(String adId, String reason) async =>
      sent.add((adId, reason));
  @override
  Future<void> refuse(ReviewedAd reviewed, String reason) async =>
      sent.add((reviewed.ad.id, reason));
}

const _job = {
  'id': 'j1',
  'kind': 'JOB',
  'title': 'Auxiliar de bodega',
  'about': 'Recibir mercancía',
  'neighborhood': 'Centro',
  'paid': null,
  'contact': null,
  'employer': 'Ferretería La Luz',
  'schedule': 'Lunes a viernes',
  'contract': 'FIXED_TERM',
  'pay': 'Salario mínimo',
  'owner': 'Leo',
  'ownerId': 'h1',
  'lastDay': '2099-01-28',
};
const _own = {
  ..._job,
  'status': 'PUBLISHED',
  'version': 3,
  'answer': null,
  'lapsed': false,
  'mayConfirm': false,
  'applications': 1,
};

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<_Market> show(
    WidgetTester tester,
    Widget page,
    void Function(_Market market) prepare, {
    AuthRepository? auth,
  }) async {
    tester.view.physicalSize = const Size(1200, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final market = _Market();
    prepare(market);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(auth ?? _Auth()),
          phoneLockProvider.overrideWithValue(_Lock()),
          marketRepositoryProvider.overrideWithValue(market),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
    return market;
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('se postula sin compartir el teléfono si no lo elige', (
    tester,
  ) async {
    final market = await show(
      tester,
      const MarketPage(),
      (each) => each.now = Market(ads: [Ad.fromJson(_job)]),
    );
    expect(find.text('Contrato: Término fijo'), findsOneWidget);
    expect(find.textContaining('28 de enero de 2099'), findsOneWidget);
    await press(tester, 'Postularme');
    expect(find.textContaining('Nunca pagues'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Dos años en bodega');
    await press(tester, 'Enviar');
    expect(market.sent, [('j1', 'Dos años en bodega', false)]);
  });

  testWidgets('el superadministrador quita un anuncio con motivo', (
    tester,
  ) async {
    final market = await show(
      tester,
      const MarketPage(),
      (each) => each.now = Market(ads: [Ad.fromJson(_job)]),
      auth: _Boss(),
    );
    expect(find.text('Postularme'), findsNothing);
    expect(find.text('Publicar un anuncio'), findsNothing);
    await press(tester, 'Quitar');
    await tester.enterText(find.byType(TextField), 'Pide dinero');
    await press(tester, 'Quitar');
    expect(market.sent, [('j1', 'Pide dinero')]);
  });

  testWidgets('publica un emprendimiento sin mandar datos de empleo', (
    tester,
  ) async {
    final market = await show(tester, const MarketPage(), (_) {});
    await press(tester, 'Publicar un anuncio');
    await tester.enterText(find.byType(TextField).at(0), 'Tortas de Ana');
    await tester.enterText(find.byType(TextField).at(1), 'Tortas por encargo');
    await tester.enterText(find.byType(TextField).at(2), 'San Fernando');
    await press(tester, 'Enviar a la oficina');
    expect(market.sent.single, isA<(Map<String, Object?>, String?)>());
    final (body, known) =
        market.sent.single! as (Map<String, Object?>, String?);
    expect(known, isNull);
    expect(body['kind'], 'BUSINESS');
    expect(body['paid'], isTrue);
    expect(body['contact'], isNull);
    expect(body['employer'], isNull);
    expect(find.text('Publicar un anuncio'), findsOneWidget);
  });

  testWidgets('responde a quien se postuló y no edita un empleo publicado', (
    tester,
  ) async {
    final market = await show(tester, const MarketPage(), (each) {
      each
        ..now = Market(own: [OwnAd.fromJson(_own)])
        ..people = const [
          ReceivedApplication(
            id: 'p1',
            name: 'Beto',
            accountId: 'b1',
            message: 'Tengo experiencia',
            status: ApplicationState.sent,
            phone: '+573000000001',
          ),
        ];
    });
    expect(find.text('Corregir'), findsNothing);
    await press(tester, 'Ver postulaciones');
    expect(find.text('Teléfono: +573000000001'), findsOneWidget);
    await press(tester, 'Me interesa');
    await press(tester, 'Enviar respuesta');
    expect(market.sent, [('p1', true, null)]);
  });

  testWidgets('pregunta antes de retirar la postulación', (tester) async {
    final market = await show(
      tester,
      const MarketPage(),
      (each) => each.now = Market(
        ads: [Ad.fromJson(_job)],
        applications: const [
          SentApplication(
            id: 'p1',
            jobId: 'j1',
            title: 'Auxiliar de bodega',
            employer: 'Ferretería La Luz',
            message: 'Dos años',
            status: ApplicationState.chosen,
            reply: 'Te llamo',
          ),
        ],
      ),
    );
    expect(find.text('Te escribió: Te llamo'), findsOneWidget);
    expect(find.text('Ya te postulaste.'), findsOneWidget);
    expect(find.text('Postularme'), findsNothing);
    await press(tester, 'Retirar');
    expect(market.sent, isEmpty);
    await press(tester, 'Sí, retirarla');
    expect(market.sent, ['withdraw p1']);
  });

  testWidgets('un menor de edad no publica ni se postula', (tester) async {
    await show(
      tester,
      const MarketPage(),
      (each) => each.now = Market(needsAdult: true, ads: [Ad.fromJson(_job)]),
    );
    expect(find.textContaining('es para mayores de edad'), findsOneWidget);
    expect(find.text('Publicar un anuncio'), findsNothing);
    expect(find.text('Postularme'), findsNothing);
  });

  testWidgets('la oficina publica y retira, pero no lo suyo', (tester) async {
    Map<String, Object?> row(String id, String status, {bool own = false}) => {
      'ad': {..._job, 'id': id},
      'status': status,
      'version': 1,
      'applications': own ? 2 : 0,
      'own': own,
    };
    final market = await show(
      tester,
      const MarketDeskPage(),
      (each) => each.desk = [
        ReviewedAd.fromJson(row('j1', 'WAITING')),
        ReviewedAd.fromJson(row('j2', 'PUBLISHED', own: true)),
      ],
    );
    expect(find.textContaining('Auxiliar'), findsNothing);
    await press(tester, 'Desbloquear');
    expect(find.text('2 personas se postularon.'), findsOneWidget);
    expect(find.text('Retirar'), findsNothing);
    await press(tester, 'Publicar');
    await press(tester, 'No publicar');
    await tester.enterText(find.byType(TextField), 'Pide dinero');
    await press(tester, 'Enviar');
    expect(market.sent, ['publish j1', ('j1', 'Pide dinero')]);
  });

  test('guía solo a una dirección de la calle', () {
    ChurchEvent at(String? place, {bool cancelled = false}) => ChurchEvent(
      id: 'e1',
      title: 'Culto',
      startsAt: DateTime.utc(2099),
      place: place,
      cancelled: cancelled,
    );
    final link = Uri.parse(
      directionsTo(at('Carrera 4 # 16-71, templo principal'))!,
    );
    expect(link.host, 'www.google.com');
    expect(link.queryParameters, {
      'api': '1',
      'destination':
          'Primera Iglesia Bautista de Cali, Carrera 4 # 16-71, Cali, Colombia',
    });
    expect(directionsTo(at('Cancha por confirmar')), isNull);
    expect(directionsTo(at(null)), isNull);
    expect(directionsTo(at('Carrera 4 # 16-71', cancelled: true)), isNull);
  });

  test('encuentra por nombre o barrio, con o sin tildes', () {
    const leo = Neighbour(
      accountId: 'h1',
      name: 'León Caicedo',
      neighborhood: 'San Fernando',
      point: Place(3.4, -76.5),
      closeness: Closeness.oneKm,
    );
    expect(leo.answersTo('leon'), isTrue);
    expect(leo.answersTo(' FERNANDO '), isTrue);
    expect(leo.answersTo(''), isTrue);
    expect(leo.answersTo('Granada'), isFalse);
  });
}
