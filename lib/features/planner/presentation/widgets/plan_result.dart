import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/group_plan.dart';
import '../providers/planner_providers.dart';

class PlanResult extends StatefulWidget {
  const PlanResult({
    super.key,
    required this.plan,
    required this.search,
    required this.onTry,
  });

  final GroupPlan plan;
  final PlanSearch search;
  final ValueChanged<OtherDay> onTry;

  @override
  State<PlanResult> createState() => _PlanResultState();
}

class _PlanResultState extends State<PlanResult> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final gaps = widget.search.goal == PlanGoal.gaps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Panel(
          children: [
            _Figure(plan.count(plan.waiting), 'personas esperan un grupo'),
            _Figure('${plan.offered}', 'casas aprobadas en total'),
            _Figure(
              '${plan.fit}',
              'casas pueden el ${widget.search.day.label.toLowerCase()} a las '
                  '${describeHour(widget.search.time)}, '
                  '${widget.search.rhythm.label.toLowerCase()}',
            ),
          ],
        ),
        if (plan.unplaced != 0)
          Text(
            'De ${plan.count(plan.unplaced)} no sabemos el barrio, y por eso no '
            'están en las opciones.',
          ),
        if (!gaps && plan.options.isEmpty)
          const Text('Con las casas de ese día no se completa un grupo.'),
        if (plan.others.isNotEmpty) ...[
          const SectionTitle('Otros días con más casas, a la misma hora'),
          for (final other in plan.others)
            OutlinedButton(
              onPressed: () => widget.onTry(other),
              child: Text(
                '${other.day.label}, ${other.rhythm.label.toLowerCase()}: '
                '${other.homes == 1 ? '1 casa' : '${other.homes} casas'}',
              ),
            ),
        ],
        if (plan.options.isNotEmpty) ..._options(context, plan),
        if (plan.zones.isNotEmpty || gaps) ...[
          const SectionTitle('Dónde faltan casas'),
          if (plan.zones.isEmpty)
            const Text('No hay un barrio con varias personas sin lugar.')
          else
            Panel(
              children: [
                for (final zone in plan.zones)
                  _Zone(zone: zone, decides: plan.decides),
              ],
            ),
          if (plan.scattered != 0)
            Text(
              'Además, ${plan.count(plan.scattered)} viven lejos unas de otras '
              'y no completan un grupo.',
            ),
        ],
      ],
    );
  }

  List<Widget> _options(BuildContext context, GroupPlan plan) {
    final option = plan.options[_shown];
    return [
      if (plan.options.length > 1)
        Wrap(
          spacing: 8,
          children: [
            for (final (index, each) in plan.options.indexed)
              ChoiceChip(
                label: Text(each.title),
                selected: index == _shown,
                onSelected: (_) => setState(() => _shown = index),
              ),
          ],
        ),
      Text(
        'Tendrían lugar ${plan.count(option.seated)} personas.'
        '${option.pending == 0 ? '' : ' Quedarían esperando ${plan.count(option.pending)}.'}',
      ),
      if (option.homes.isNotEmpty)
        Panel(
          children: [
            for (final home in option.homes)
              _Home(
                key: ValueKey(home.offerId),
                home: home,
                search: widget.search,
                decides: plan.decides,
              ),
          ],
        ),
      if (option.groups.isNotEmpty) ...[
        const SectionTitle('Grupos que ya existen y tienen cupo'),
        Panel(
          children: [
            for (final group in option.groups)
              _Going(
                key: ValueKey(group.id),
                name: group.name,
                people: plan.count(group.people),
                id: plan.decides ? group.id : null,
              ),
          ],
        ),
      ],
    ];
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.headlineSmall),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Home extends ConsumerStatefulWidget {
  const _Home({
    super.key,
    required this.home,
    required this.search,
    required this.decides,
  });

  final ChosenHome home;
  final PlanSearch search;
  final bool decides;

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> with Attempt {
  late final _name = TextEditingController(
    text: widget.home.area == null ? '' : 'Grupo ${widget.home.area}',
  );
  final _code = TextEditingController();
  bool _open = false;
  bool _done = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => ref
          .read(plannerRepositoryProvider)
          .prepare(
            widget.home,
            widget.search,
            name: _name.text,
            leaderCode: _code.text.trim(),
          ),
    );
    if (done && mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final home = widget.home;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            'Casa de ${home.host ?? 'alguien sin nombre'}',
            style: theme.textTheme.titleMedium,
          ),
          if (home.area case final area?)
            Text(area, style: theme.textTheme.labelLarge),
          for (final reason in home.why) Text(reason),
          if (_done)
            const Text(
              'Listo. Le preguntamos a quien ofreció la casa. Si acepta, el '
              'grupo te llega a «Propuestas de grupos».',
            )
          else if (widget.decides && !_open)
            OutlinedButton(
              onPressed: () => setState(() => _open = true),
              child: const Text('Preparar este grupo'),
            )
          else if (_open) ...[
            const SizedBox(height: 8),
            LabeledField(
              label: 'Nombre del grupo',
              controller: _name,
              maxLength: 80,
            ),
            LabeledField(
              label: 'Código de quien lo lideraría',
              controller: _code,
              maxLength: 8,
              autocorrect: false,
              capitalization: TextCapitalization.characters,
              help: 'Está en su «Perfil». Pregúntale antes si acepta.',
            ),
            if (error case final error?) FormError(error),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                FilledButton(
                  onPressed: busy ? null : _prepare,
                  child: Text(busy ? 'Guardando…' : 'Preguntar por la casa'),
                ),
                OutlinedButton(
                  onPressed: busy ? null : () => setState(() => _open = false),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Going extends ConsumerStatefulWidget {
  const _Going({
    super.key,
    required this.name,
    required this.people,
    required this.id,
  });

  final String name;
  final String people;

  /// Null for who only looks.
  final String? id;

  @override
  ConsumerState<_Going> createState() => _GoingState();
}

class _GoingState extends ConsumerState<_Going> with Attempt {
  String? _answer;

  Future<void> _tell(String id) => attempt(() async {
    final told = await ref.read(plannerRepositoryProvider).tell(id);
    _answer = told == 0
        ? 'Ya les habíamos avisado hace poco.'
        : 'Les avisamos. Cada persona decide si pide ingreso.';
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppTheme.blockPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(widget.name, style: Theme.of(context).textTheme.titleMedium),
        Text('Podrían entrar ${widget.people} personas.'),
        if (_answer case final answer?)
          Text(answer)
        else if (widget.id case final id?)
          OutlinedButton(
            onPressed: busy ? null : () => _tell(id),
            child: Text(busy ? 'Avisando…' : 'Avisar a quienes esperan cerca'),
          ),
        if (error case final error?) FormError(error),
      ],
    ),
  );
}

class _Zone extends ConsumerStatefulWidget {
  const _Zone({required this.zone, required this.decides});

  final PlanZone zone;
  final bool decides;

  @override
  ConsumerState<_Zone> createState() => _ZoneState();
}

class _ZoneState extends ConsumerState<_Zone> with Attempt {
  bool _done = false;

  Future<void> _call(String area) => attempt(() async {
    await ref.read(plannerRepositoryProvider).callForHomes(area);
    _done = true;
  });

  @override
  Widget build(BuildContext context) {
    final zone = widget.zone;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            zone.area ?? 'Fuera de Cali',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${zone.people} personas esperan por aquí. '
            '${zone.homes == 1 ? 'Hace falta una casa más.' : 'Hacen falta ${zone.homes} casas más.'}',
          ),
          if (zone.close > 0)
            Text(
              zone.close == 1
                  ? 'Hay una casa ofrecida cerca, pero ese día no puede o ya '
                        'no tiene lugar. Prueba otro día.'
                  : 'Hay ${zone.close} casas ofrecidas cerca, pero ese día no '
                        'pueden o ya no tienen lugar. Prueba otro día.',
            ),
          if (_done)
            const Text(
              'Les avisamos a los adultos que no han ofrecido su casa. Queda '
              '30 días en «Grupos en hogares» y no nombra a nadie.',
            )
          else if (zone.area case final area? when widget.decides)
            OutlinedButton(
              onPressed: busy ? null : () => _call(area),
              child: Text(busy ? 'Publicando…' : 'Invitar a ofrecer casas'),
            ),
          if (error case final error?) FormError(error),
        ],
      ),
    );
  }
}
