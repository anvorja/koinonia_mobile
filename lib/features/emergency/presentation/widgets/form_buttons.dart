import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/labeled_field.dart';

/// Why it failed, sending and the way back, in that order.
class FormButtons extends StatelessWidget {
  const FormButtons({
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

  /// Null while something is missing.
  final VoidCallback? onSend;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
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
