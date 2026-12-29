import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';

/// Only a pastor decides who else sees who asked for help.
class TeamBlock extends StatefulWidget {
  const TeamBlock({super.key, required this.board});

  final EmergencyBoard board;

  @override
  State<TeamBlock> createState() => _TeamBlockState();
}

class _TeamBlockState extends State<TeamBlock> with Attempt {
  String? _chosen;

  Future<void> _add(String accountId) async {
    final id = widget.board.emergency.id;
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.letIn(id, accountId),
      ),
    );
    if (done && mounted) setState(() => _chosen = null);
  }

  @override
  Widget build(BuildContext context) {
    final EmergencyBoard(:emergency, :team, :trusted) = widget.board;
    final inside = {for (final each in team) each.id};
    final others = {
      for (final each in trusted)
        if (!inside.contains(each.id)) each.id: each.name,
    };
    final chosen = others.containsKey(_chosen) ? _chosen : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Quién dirige'),
        const Text(
          'Los pastores, y las personas que agregues aquí. Ven quién pidió '
          'ayuda y dónde está.',
        ),
        const SizedBox(height: 12),
        for (final (:id, :name) in team) ...[
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          ConfirmButton(
            key: ValueKey(id),
            removes: true,
            label: 'Quitar',
            message: '$name deja de ver quién pidió ayuda.',
            confirmLabel: 'Sí, quitar',
            onConfirm: () => changeEmergency(
              context,
              (repository) => repository.takeOut(emergency.id, id),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (others.isEmpty)
          const Text(
            'Para agregar a alguien, primero autorízalo en «Tareas delicadas», '
            'con «Activar y dirigir emergencias».',
          )
        else ...[
          ChoiceField<String>(
            // It keeps its first value otherwise.
            key: ValueKey((others.length, chosen)),
            label: 'Agregar a alguien',
            hint: 'Elige a una persona',
            value: chosen,
            options: others,
            onChanged: (id) => setState(() {
              _chosen = id;
              error = null;
            }),
          ),
          if (error case final error?) FormError(error),
          OutlinedButton(
            onPressed: busy || chosen == null ? null : () => _add(chosen),
            child: Text(busy ? 'Agregando…' : 'Agregar'),
          ),
        ],
      ],
    );
  }
}
