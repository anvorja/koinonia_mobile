import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/features/groups/domain/entities/home_offer.dart';
import 'package:koinonia_mobile/features/groups/domain/repositories/homes_repository.dart';
import 'package:koinonia_mobile/features/groups/presentation/home_labels.dart';
import 'package:koinonia_mobile/features/groups/presentation/pages/own_home_page.dart';
import 'package:koinonia_mobile/features/groups/presentation/providers/homes_providers.dart';
import 'package:koinonia_mobile/features/office/domain/entities/office_work.dart';

const Map<String, dynamic> _json = {
  'availability': 'DATES',
  'capacity': 12,
  'days': ['FRIDAY', 'TUESDAY'],
  'from': '18:00',
  'until': '21:00',
  'frequency': 'TWICE_A_MONTH',
  'restWeek': true,
  'children': true,
  'parking': false,
  'access': 'NO_STAIRS',
  'firstDay': '2027-01-10',
  'lastDay': '2027-03-10',
  'status': 'APPROVED',
  'paused': false,
  'note': null,
  'createdAt': '2026-12-30T15:00:00Z',
  'version': 2,
};

class _Homes implements HomesRepository {
  OwnHome home = const OwnHome(area: 'San Antonio');
  final done = <String>[];

  @override
  Future<OwnHome> own() async => home;

  @override
  Future<void> offer(HomeTerms terms, HomeOffer? before) async =>
      done.add('offer ${terms.toJson()['days']} ${before?.version}');

  @override
  Future<void> pause(HomeOffer offer, {required bool stop}) async {
    done.add('pause $stop ${offer.version}');
    home = OwnHome(
      offer: HomeOffer.fromJson({..._json, 'paused': stop, 'version': 3}),
    );
  }

  @override
  Future<void> withdraw() async {
    done.add('withdraw');
    home = const OwnHome();
  }

  @override
  Future<HomeDesk> desk() => throw UnimplementedError();

  @override
  Future<void> approve(OfferedHome home) => throw UnimplementedError();

  @override
  Future<void> giveBack(OfferedHome home, String reason) =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  late _Homes homes;
  setUp(() => homes = _Homes());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [homesRepositoryProvider.overrideWithValue(homes)],
        child: const MaterialApp(home: OwnHomePage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('what is offered is said in plain words', () {
    final terms = HomeOffer.fromJson(_json).terms;
    expect(describeHome(terms), [
      'Solo en ciertas fechas: del 10 de enero de 2027 al 10 de marzo de 2027',
      'Caben 12 personas',
      startsWith('Martes y viernes, de 6:00'),
      'Hasta dos veces al mes, nunca dos semanas seguidas',
      'Recibe niños',
      'Sin escaleras. Sin parqueadero',
    ]);
    expect(terms.toJson()['firstDay'], '2027-01-10');
  });

  test('the desk puts first what waits, and one never answers their own', () {
    Map<String, dynamic> item(String id, String status, {bool own = false}) => {
      'id': id,
      'host': 'Marcela',
      'area': null,
      'own': own,
      'offer': {..._json, 'status': status},
    };
    final desk = HomeDesk.fromJson({
      'decides': true,
      'offers': [item('h1', 'RETURNED'), item('h2', 'WAITING')],
    });
    expect([for (final home in desk.homes) home.id], ['h2', 'h1']);
    expect(OfficeWork.homes.waits(item('h', 'WAITING')), isTrue);
    expect(OfficeWork.homes.waits(item('h', 'WAITING', own: true)), isFalse);
    expect(OfficeWork.homes.waits(item('h', 'APPROVED')), isFalse);
  });

  testWidgets('no is an answer, and nothing is kept', (tester) async {
    await open(tester);
    await tester.tap(find.text('Elige una opción').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Por ahora no').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('No guardamos nada'), findsOneWidget);
    expect(find.text('¿Cuántas personas caben?'), findsNothing);
    expect(homes.done, isEmpty);
  });

  testWidgets('nothing is sent until everything is said', (tester) async {
    await open(tester);
    Future<void> send(String problem) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Ofrecer mi casa'));
      await tester.pumpAndSettle();
      expect(find.text(problem), findsOneWidget);
    }

    await send('Elige cuándo puedes.');
    await tester.tap(find.text('Elige una opción').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('De vez en cuando').last);
    await tester.pumpAndSettle();
    await send('Elige al menos un día.');
    await tester.tap(find.text('Viernes'));
    await send('Elige desde qué hora y hasta qué hora.');
    expect(homes.done, isEmpty);
  });

  testWidgets('it is changed, paused and taken back', (tester) async {
    homes.home = OwnHome(offer: HomeOffer.fromJson(_json));
    await open(tester);
    expect(find.text('Tu casa está aprobada'), findsOneWidget);
    await tester.tap(find.text('Cambiar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lunes'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(homes.done.last, 'offer [MONDAY, TUESDAY, FRIDAY] 2');
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();
    expect(find.text('Tu casa está en pausa'), findsOneWidget);
    await tester.tap(find.text('Retirar mi casa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, retirarla'));
    await tester.pumpAndSettle();
    expect(homes.done, contains('withdraw'));
    expect(find.text('¿Quieres ofrecer tu casa?'), findsOneWidget);
  });
}
