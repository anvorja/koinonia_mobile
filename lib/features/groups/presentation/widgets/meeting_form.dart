import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/meeting.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';
import '../../../../core/widgets/hour_field.dart';

/// Without [meeting] it adds one more.
class MeetingForm extends ConsumerStatefulWidget {
  const MeetingForm({
    super.key,
    required this.groupId,
    this.meeting,
    required this.onClose,
  });

  final String groupId;
  final Meeting? meeting;
  final VoidCallback onClose;

  @override
  ConsumerState<MeetingForm> createState() => _MeetingFormState();
}

class _MeetingFormState extends ConsumerState<MeetingForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _topic = TextEditingController(text: widget.meeting?.topic);
  late DateTime? _day = widget.meeting?.day;
  late String? _time = widget.meeting?.time;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final (day, time) = (_day, _time);
    if (day == null || time == null) {
      setState(() => error = 'Elige la fecha y la hora.');
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeGroups(
        container,
        () => repository.plan(
          widget.groupId,
          MeetingPlan(day: day, time: time, topic: _topic.text),
        ),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.meeting == null)
          DateField(
            label: 'Fecha',
            value: _day,
            daysAhead: 60,
            onChanged: (day) => setState(() {
              _day = day;
              error = null;
            }),
          ),
        HourField(
          value: _time,
          onChanged: (time) => setState(() {
            _time = time;
            error = null;
          }),
        ),
        LabeledField(
          label: 'Tema (opcional)',
          controller: _topic,
          maxLength: 120,
          help: 'Por ejemplo: Salmo 23. No escribas aquí la dirección.',
        ),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Guardar',
          busy: busy,
          onSend: _send,
          onBack: widget.onClose,
        ),
      ],
    );
  }
}
