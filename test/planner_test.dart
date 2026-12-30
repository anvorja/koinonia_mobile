import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/features/groups/domain/entities/group.dart';
import 'package:koinonia_mobile/features/planner/domain/entities/group_plan.dart';
import 'package:koinonia_mobile/features/planner/domain/repositories/planner_repository.dart';
import 'package:koinonia_mobile/features/planner/presentation/providers/planner_providers.dart';
import 'package:koinonia_mobile/features/planner/presentation/widgets/open_call_card.dart';
import 'package:koinonia_mobile/features/planner/presentation/widgets/plan_result.dart';

class _Planner implements PlannerRepository {
  final done = <String>[];
  List<String> calls = const [];

  @override
  Future<GroupPlan> plan(PlanSearch search) => throw UnimplementedError();

  @override
  Future<void> prepare(
    ChosenHome home,
    PlanSearch search, {
    required String name,
    required String leaderCode,
  }) async => done.add('${home.offerId} $name $leaderCode ${search.slot}');

  @override
  Future<int?> tell(String groupId) async {
    done.add('tell $groupId');
    return null;
  }

  @override
  Future<void> callForHomes(String area) async => done.add('call $area');

  @override
  Future<List<String>> openCalls() async => calls;
}

const _search = PlanSearch(
  goal: PlanGoal.spread,
  day: GroupDay.friday,
  time: '19:00',
  rhythm: GroupRhythm.onceAMonth,
);

GroupPlan _plan({required bool decides}) => GroupPlan.fromJson({
  'decides': decides,
  'minimum': 5,
  'waiting': 42,
  'unplaced': null,
  'offered': 14,
  'fit': 6,
  'others': [
    {'day': 'TUESDAY', 'rhythm': 'ONCE_A_MONTH', 'homes': 3},
  ],
  'options': [
    for (final (title, id) in [
      ('Menos camino para la gente', 'o1'),
      ('Con menos casas', 'o2'),
    ])
      {
        'title': title,
        'seated': 27,
        'pending': null,
        'homes': [
          {
            'offerId': id,
            'host': 'Marcela $id',
            'area': 'San Antonio',
            'why': ['No recibe otro grupo.'],
          },
        ],
        'groups': [
          {'id': 'g1', 'name': 'Grupo Norte', 'people': null},
        ],
      },
  ],
  'zones': [
    {'area': 'Bochalema', 'people': 11, 'homes': 2, 'close': 1},
  ],
  'scattered': 0,
});

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  late _Planner planner;
  late List<OtherDay> tried;
  setUp(() {
    planner = _Planner();
    tried = [];
  });

  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [plannerRepositoryProvider.overrideWithValue(planner)],
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('a pastor chooses a home, and it is asked first', (tester) async {
    await show(
      tester,
      PlanResult(plan: _plan(decides: true), search: _search, onTry: tried.add),
    );
    expect(find.textContaining('esperando menos de 5'), findsOneWidget);
    await tap(tester, 'Avisar a quienes esperan cerca');
    expect(find.textContaining('Les avisamos'), findsOneWidget);
    await tap(tester, 'Invitar a ofrecer casas');
    await tap(tester, 'Con menos casas');
    expect(find.text('Casa de Marcela o1'), findsNothing);
    await tap(tester, 'Preparar este grupo');
    await tester.enterText(find.byType(TextField).last, '0000AAAA');
    await tap(tester, 'Preguntar por la casa');
    expect(find.textContaining('Le preguntamos'), findsOneWidget);
    expect(planner.done, [
      'tell g1',
      'call Bochalema',
      'o2 Grupo San Antonio 0000AAAA '
          '{day: FRIDAY, time: 19:00, rhythm: ONCE_A_MONTH}',
    ]);
  });

  testWidgets('who runs the platform only looks', (tester) async {
    await show(
      tester,
      PlanResult(
        plan: _plan(decides: false),
        search: _search,
        onTry: tried.add,
      ),
    );
    expect(find.text('personas esperan un grupo'), findsOneWidget);
    await tap(tester, 'Martes, una vez al mes: 3 casas');
    expect(tried.single.rhythm, GroupRhythm.onceAMonth);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('the church asks everyone, and only when it needs to', (
    tester,
  ) async {
    await show(tester, const OpenCallCard());
    expect(find.textContaining('ofrecer tu hogar'), findsNothing);
    planner.calls = const ['Bochalema', 'El Peñón'];
    await tester.pumpWidget(const SizedBox());
    await show(tester, const OpenCallCard());
    expect(find.textContaining('Bochalema o El Peñón'), findsOneWidget);
  });
}
