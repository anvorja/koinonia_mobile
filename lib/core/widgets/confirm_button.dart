import 'package:flutter/material.dart';

import 'attempt.dart';
import 'labeled_field.dart';

/// A button that explains what will happen before doing it.
class ConfirmButton extends StatefulWidget {
  const ConfirmButton({
    super.key,
    required this.label,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String label;
  final String message;
  final String confirmLabel;
  final Future<void> Function() onConfirm;

  @override
  State<ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<ConfirmButton> with Attempt {
  bool _asking = false;

  Future<void> _confirm() async {
    final done = await attempt(widget.onConfirm);
    if (done && mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) => _asking
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(widget.message),
            if (error case final error?) FormError(error),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  onPressed: busy ? null : _confirm,
                  child: Text(busy ? 'Un momento…' : widget.confirmLabel),
                ),
                OutlinedButton(
                  onPressed: () => setState(() {
                    _asking = false;
                    error = null;
                  }),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ],
        )
      : OutlinedButton(
          onPressed: () => setState(() => _asking = true),
          child: Text(widget.label),
        );
}
