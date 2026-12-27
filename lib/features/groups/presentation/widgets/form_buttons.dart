import 'package:flutter/material.dart';

/// Sends what was written, or goes back without changing anything.
class FormButtons extends StatelessWidget {
  const FormButtons({
    super.key,
    required this.label,
    required this.busy,
    required this.onSend,
    required this.onBack,
    this.back = 'Volver',
  });

  final String label;
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onBack;
  final String back;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    children: [
      FilledButton(
        onPressed: busy ? null : onSend,
        child: Text(busy ? 'Un momento…' : label),
      ),
      OutlinedButton(onPressed: busy ? null : onBack, child: Text(back)),
    ],
  );
}
