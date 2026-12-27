import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';
import '../group_labels.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';
import 'home_fields.dart';

/// Without [group] it proposes another one.
class GroupForm extends ConsumerStatefulWidget {
  const GroupForm({super.key, this.group, required this.onClose});

  final OwnGroup? group;
  final VoidCallback onClose;

  @override
  ConsumerState<GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends ConsumerState<GroupForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _name = TextEditingController(text: widget.group?.about.name);
  late final _about = TextEditingController(text: widget.group?.about.about);
  late final _zone = TextEditingController(text: widget.group?.about.zone);
  late final _capacity = TextEditingController(
    text: '${widget.group?.capacity ?? 10}',
  );
  final _hour = TextEditingController();
  final _home = HomeChoice();
  late GroupDay? _day = widget.group?.about.day;
  late String? _time = widget.group?.about.time;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _showHour();
  }

  @override
  void dispose() {
    for (final each in [_name, _about, _zone, _capacity, _hour]) {
      each.dispose();
    }
    _home.dispose();
    super.dispose();
  }

  void _showHour() {
    if (_time case final time?) _hour.text = describeHour(time);
  }

  Future<void> _chooseHour() async {
    final [hour, minute, ...] = (_time ?? '19:00').split(':');
    final chosen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(hour), minute: int.parse(minute)),
      helpText: 'Hora en que se reúnen',
    );
    if (chosen == null || !mounted) return;
    String two(int number) => '$number'.padLeft(2, '0');
    setState(() {
      _time = '${two(chosen.hour)}:${two(chosen.minute)}';
      error = null;
      _showHour();
    });
  }

  Future<void> _send() async {
    final group = widget.group;
    final (day, time) = (_day, _time);
    final problem = day == null || time == null
        ? 'Elige el día y la hora en que se reúnen.'
        : group == null
        ? _home.problem
        : null;
    if (problem != null || day == null || time == null) {
      setState(() => error = problem);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    final draft = GroupDraft(
      about: GroupAbout(
        name: _name.text,
        about: _about.text,
        zone: _zone.text,
        day: day,
        time: time,
      ),
      capacity: int.tryParse(_capacity.text.trim()) ?? 0,
    );
    final done = await attempt(
      () => changeGroups(
        container,
        () => group == null
            ? repository.propose(draft, _home.home)
            : repository.edit(group, draft),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final official = widget.group?.official == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!official)
          LabeledField(
            label: 'Nombre del grupo',
            controller: _name,
            maxLength: 80,
          ),
        LabeledField(
          label: 'De qué se trata',
          controller: _about,
          maxLength: 500,
          maxLines: 6,
          help: 'Por ejemplo: leemos la Biblia, oramos y compartimos un café.',
        ),
        LabeledField(
          label: 'Barrio',
          controller: _zone,
          maxLength: 80,
          help: 'Lo ve toda la comunidad. No escribas aquí la dirección.',
        ),
        ChoiceField<GroupDay>(
          label: 'Día',
          value: _day,
          hint: 'Elige un día',
          options: {for (final day in GroupDay.values) day: day.label},
          onChanged: (day) => setState(() {
            _day = day;
            error = null;
          }),
        ),
        LabeledField(
          label: 'Hora',
          controller: _hour,
          onTap: _chooseHour,
          tapIcon: Icons.schedule_outlined,
        ),
        LabeledField(
          label: 'Cupos',
          controller: _capacity,
          maxLength: 2,
          keyboardType: TextInputType.number,
          help:
              'Cuántas personas más pueden entrar, sin contarte a ti ni a '
              'quien presta la casa.',
        ),
        if (widget.group == null) HomeFields(_home),
        if (error case final error?) FormError(error),
        FormButtons(
          label: official ? 'Guardar' : 'Enviar propuesta',
          busy: busy,
          onSend: _send,
          onBack: widget.onClose,
        ),
      ],
    );
  }
}
