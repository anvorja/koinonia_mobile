import 'package:flutter/material.dart';

import '../../../../core/widgets/choice_field.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';
import 'report_button.dart';
import 'terms_form.dart';

class MentorTile extends StatefulWidget {
  const MentorTile({
    super.key,
    required this.mentor,
    required this.minors,
    this.watched = false,
  });

  /// The reader only looks.
  final bool watched;

  final Mentor mentor;

  /// Those the reader represents.
  final List<Ward> minors;

  @override
  State<MentorTile> createState() => _MentorTileState();
}

class _MentorTileState extends State<MentorTile> {
  bool _asking = false;
  String _minorId = '';

  @override
  Widget build(BuildContext context) {
    final Mentor(:id, :name, :areas, :about, :free, :minors) = widget.mentor;
    return SharingBlock(
      title: name,
      standing: Area.describe(areas),
      facts: [
        about,
        '${switch (free) {
          0 => 'Ahora no puede acompañar a nadie más.',
          1 => 'Puede acompañar a 1 persona más.',
          _ => 'Puede acompañar a $free personas más.',
        }}${minors ? ' También acompaña a menores, con su adulto.' : ''}',
      ],
      actions: [
        if (_asking)
          TermsForm(
            label: 'Enviar',
            before: minors && widget.minors.isNotEmpty
                ? ChoiceField<String>(
                    label: 'Para quién',
                    options: {
                      '': 'Para mí',
                      for (final each in widget.minors) each.id: each.name,
                    },
                    value: _minorId,
                    onChanged: (chosen) => _minorId = chosen ?? '',
                  )
                : null,
            onSend: (terms) => changeLearning(
              context,
              (learning) => learning.ask(
                id,
                terms,
                minorId: _minorId.isEmpty ? null : _minorId,
              ),
            ),
            onClose: () {
              if (mounted) setState(() => _asking = false);
            },
          )
        else ...[
          if (free > 0 && !widget.watched)
            FilledButton(
              onPressed: () => setState(() {
                _asking = true;
                _minorId = '';
              }),
              child: const Text('Pedir mentoría'),
            ),
          ReportButton(accountId: id, name: name),
          if (widget.watched)
            TextAction(
              removes: true,
              label: 'Quitar',
              field: 'Por qué lo quitas',
              help: 'Lo lee $name. Las mentorías que ya empezaron siguen.',
              maxLength: 300,
              send: 'Quitar',
              onSend: (reason) => changeLearning(
                context,
                (learning) => learning.takeDownMentor(id, reason),
              ),
            ),
        ],
      ],
    );
  }
}
