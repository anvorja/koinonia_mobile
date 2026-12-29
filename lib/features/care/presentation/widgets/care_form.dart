import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/care.dart';
import '../providers/care_providers.dart';

/// Without [onClose] it asks for the first time.
class CareForm extends StatefulWidget {
  const CareForm({super.key, this.help = const {}, this.onClose});

  final Set<Help> help;
  final VoidCallback? onClose;

  @override
  State<CareForm> createState() => _CareFormState();
}

class _CareFormState extends State<CareForm> with Attempt {
  late Set<Help> _help = widget.help;

  Future<void> _send() async {
    final done = await attempt(
      () => changeCare(context, (care) => care.ask(_help)),
    );
    if (done) widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const FieldLabel('¿Qué ayuda necesitas?'),
      for (final each in Help.values)
        CheckField(
          label: each.label,
          value: _help.contains(each),
          onChanged: (checked) => setState(() {
            _help = checked ? {..._help, each} : _help.difference({each});
            error = null;
          }),
        ),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.go,
              foregroundColor: AppTheme.onGo,
            ),
            onPressed: busy || _help.isEmpty ? null : _send,
            child: Text(
              busy
                  ? 'Enviando…'
                  : widget.onClose == null
                  ? 'Pedir acompañamiento'
                  : 'Guardar',
            ),
          ),
          if (widget.onClose case final close?)
            OutlinedButton(
              onPressed: busy ? null : close,
              child: const Text('Volver'),
            ),
        ],
      ),
    ],
  );
}
