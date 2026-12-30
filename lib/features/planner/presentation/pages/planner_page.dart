import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../groups/domain/entities/group.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/group_plan.dart';
import '../providers/planner_providers.dart';
import '../widgets/plan_result.dart';

/// Where new groups could meet. It suggests, and a person decides.
class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Planificar grupos',
    allowed: (account) => account.approvesGroups,
    builder: (_) => const _Planner(),
  );
}

class _Planner extends ConsumerStatefulWidget {
  const _Planner();

  @override
  ConsumerState<_Planner> createState() => _PlannerState();
}

class _PlannerState extends ConsumerState<_Planner> with Attempt {
  PlanGoal _goal = PlanGoal.newGroup;
  GroupDay _day = GroupDay.friday;
  String _time = '19:00';
  GroupRhythm _rhythm = GroupRhythm.everyWeek;
  (PlanSearch, GroupPlan)? _found;

  /// The fields keep what they had until they are built again.
  int _tries = 0;

  Future<void> _search() {
    final search = PlanSearch(
      goal: _goal,
      day: _day,
      time: _time,
      rhythm: _rhythm,
    );
    setState(() => _found = null);
    return attempt(() async {
      final plan = await ref.read(plannerRepositoryProvider).plan(search);
      _found = (search, plan);
    });
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Planificar grupos',
    description:
        'Sugiere dónde reunirse con las casas que la gente ofreció. Ves '
        'cantidades, nunca quién espera. Siempre decide una persona.',
    children: [
      ChoiceField<PlanGoal>(
        label: '¿Qué quieres lograr?',
        value: _goal,
        options: {for (final each in PlanGoal.values) each: each.title},
        onChanged: (goal) => setState(() => _goal = goal ?? _goal),
      ),
      Text(_goal.text),
      const SizedBox(height: 20),
      ChoiceField<GroupDay>(
        key: ValueKey('day $_tries'),
        label: 'Día',
        value: _day,
        options: {for (final each in GroupDay.values) each: each.label},
        onChanged: (day) => setState(() => _day = day ?? _day),
      ),
      HourField(
        value: _time,
        question: 'Hora en que se reunirían',
        onChanged: (time) => setState(() => _time = time),
      ),
      ChoiceField<GroupRhythm>(
        key: ValueKey('rhythm $_tries'),
        label: '¿Cada cuánto?',
        value: _rhythm,
        options: {for (final each in GroupRhythm.values) each: each.label},
        onChanged: (each) => setState(() => _rhythm = each ?? _rhythm),
      ),
      if (error case final error?) FormError(error),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          onPressed: busy ? null : _search,
          child: Text(busy ? 'Buscando…' : 'Buscar'),
        ),
      ),
      if (_found case (final search, final plan)) ...[
        const SizedBox(height: 28),
        PlanResult(
          key: ObjectKey(plan),
          plan: plan,
          search: search,
          onTry: (other) {
            setState(() {
              _day = other.day;
              _rhythm = other.rhythm;
              _tries++;
            });
            _search();
          },
        ),
      ],
    ],
  );
}
