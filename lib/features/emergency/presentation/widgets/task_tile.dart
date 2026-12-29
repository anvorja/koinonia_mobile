import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task});

  final EmergencyTask task;

  @override
  Widget build(BuildContext context) {
    final EmergencyTask(:id, :going, :accepted, :people) = task;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            going ? task.name ?? 'Sin nombre' : 'Alguien necesita ayuda',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${task.emergency}. Zona: ${task.zone}'),
          Text('Van: ${task.helpers.join(', ')}'),
          if (going)
            Text(
              'Necesita: ${Need.describe(task.needs)}'
              '${people == null ? '' : ', para ${countPeople(people)}'}',
            ),
          if (task.closedZones case final zones?)
            Text(
              'No entres a: $zones',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          if (accepted && !going)
            const Text(
              'Aceptaste. Cuando todos acepten, verás a quién ayudan y dónde '
              'está. No salgas todavía.',
            ),
          if (going) _PlaceReader(id),
          if (!accepted)
            ActionButton(
              label: 'Puedo ir',
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.go,
                foregroundColor: AppTheme.onGo,
              ),
              onPressed: () => changeEmergency(
                context,
                (repository) => repository.answerTask(id, going: true),
              ),
            ),
          if (going)
            ConfirmButton(
              label: 'Ya ayudamos',
              message:
                  'Dejan de ver el nombre y el lugar, y avisamos a quienes '
                  'dirigen la emergencia.',
              confirmLabel: 'Sí, ya ayudamos',
              onConfirm: () => changeEmergency(
                context,
                (repository) => repository.finish(id),
              ),
            ),
          ConfirmButton(
            removes: true,
            label: 'No puedo ir',
            message:
                'La salida se cancela para todos, porque nadie va solo. '
                'Avisamos a quienes dirigen para que elijan a otras personas.',
            confirmLabel: 'Sí, no puedo ir',
            onConfirm: () => changeEmergency(
              context,
              (repository) => repository.answerTask(id, going: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Each reading is recorded, so it happens only when asked for.
class _PlaceReader extends ConsumerStatefulWidget {
  const _PlaceReader(this.taskId);

  final String taskId;

  @override
  ConsumerState<_PlaceReader> createState() => _PlaceReaderState();
}

class _PlaceReaderState extends ConsumerState<_PlaceReader> with Attempt {
  HelpPlace? _place;

  Future<void> _read() => attempt(() async {
    final read = await ref
        .read(emergencyRepositoryProvider)
        .place(widget.taskId);
    if (mounted) setState(() => _place = read);
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: switch (_place) {
      final read? => [
        Text(
          read.place ?? 'No escribió dónde está. Pregunta a quien dirige.',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        if (read.note case final note?) Text(note),
      ],
      null => [
        OutlinedButton(
          onPressed: busy ? null : _read,
          child: Text(busy ? 'Abriendo…' : 'Ver el lugar'),
        ),
        if (error case final error?) FormError(error),
      ],
    },
  );
}
