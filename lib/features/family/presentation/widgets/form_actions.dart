import 'package:flutter/material.dart';

import '../../../../core/widgets/labeled_field.dart';

/// The end of a form: what failed, the action and the way back.
class FormActions extends StatelessWidget {
  const FormActions({
    super.key,
    required this.label,
    required this.busy,
    required this.error,
    required this.onSend,
    required this.onClose,
  });

  final String label;
  final bool busy;
  final String? error;
  final VoidCallback onSend;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton(
            onPressed: busy ? null : onSend,
            child: Text(busy ? 'Enviando…' : label),
          ),
          OutlinedButton(
            onPressed: busy ? null : onClose,
            child: const Text('Volver'),
          ),
        ],
      ),
    ],
  );
}
