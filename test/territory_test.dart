import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/features/territory/domain/entities/territory.dart';
import 'package:koinonia_mobile/features/territory/domain/repositories/territory_repository.dart';
import 'package:koinonia_mobile/features/territory/presentation/providers/territory_providers.dart';
import 'package:koinonia_mobile/features/territory/presentation/widgets/area_field.dart';
import 'package:koinonia_mobile/features/territory/presentation/widgets/group_interest_card.dart';

class _Territory implements TerritoryRepository {
  bool waits = false;
  bool near = false;
  bool stepFree = false;
  OwnArea area = const OwnArea(KnownArea.no, null);

  @override
  Future<List<String>> areas() async => [
    'Los Andes (comuna 5)',
    'San Antonio',
    'Urbanización Ciudad Jardín',
  ];

  @override
  Future<GroupInterest> interest() async => waits
      ? GroupInterest(
          since: DateTime.utc(2026, 12, 29, 15),
          area: area,
          near: near,
          stepFree: stepFree,
        )
      : const GroupInterest();

  @override
  Future<void> want({required bool near, required bool stepFree}) async {
    waits = true;
    this.near = near;
    this.stepFree = stepFree;
  }

  @override
  Future<void> stopWanting() async => waits = false;

  @override
  Future<TerritorialSummary> summary() => throw UnimplementedError();

  @override
  Future<Distribution> distribution() => throw UnimplementedError();
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  late _Territory territory;

  setUp(() => territory = _Territory());

  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [territoryRepositoryProvider.overrideWithValue(territory)],
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('someone asks for a group near home and takes it back', (
    tester,
  ) async {
    await show(tester, const GroupInterestCard());
    await tester.tap(find.text('Quiero un grupo cerca de mi casa'));
    await tester.pumpAndSettle();
    expect(territory.waits, isTrue);
    expect(find.textContaining('29 de diciembre'), findsOneWidget);
    expect(find.textContaining('No sabemos en qué barrio'), findsOneWidget);
    await tester.tap(find.text('Necesito un lugar sin escaleras'));
    await tester.pumpAndSettle();
    expect((territory.near, territory.stepFree), (false, true));
    await tester.tap(find.text('Ya no lo necesito'));
    await tester.pumpAndSettle();
    expect(territory.waits, isFalse);
    expect(find.text('¿No hay uno cerca?'), findsOneWidget);
  });

  testWidgets('it says where the person is counted', (tester) async {
    territory
      ..waits = true
      ..area = const OwnArea(KnownArea.area, 'San Antonio');
    await show(tester, const GroupInterestCard());
    expect(find.text('Te contamos en San Antonio.'), findsOneWidget);
  });

  testWidgets('the official name is suggested without accents', (tester) async {
    final place = TextEditingController();
    addTearDown(place.dispose);
    await show(tester, AreaField(controller: place, help: 'Ayuda'));
    await tester.enterText(find.byType(TextField), 'jardin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Urbanización Ciudad Jardín'));
    await tester.pumpAndSettle();
    expect(place.text, 'Urbanización Ciudad Jardín');
    expect(find.byType(ActionChip), findsNothing);
    // What is not in the list stays as it was written.
    await tester.enterText(find.byType(TextField), 'Jamundí');
    await tester.pumpAndSettle();
    expect(place.text, 'Jamundí');
  });
}
