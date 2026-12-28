import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'attempt.dart';
import 'labeled_field.dart';
import 'removal_dialog.dart';

/// A button that explains what will happen before doing it.
class ConfirmButton extends StatefulWidget {
  const ConfirmButton({
    super.key,
    required this.label,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.removes = false,
  });

  final String label;
  final String message;
  final String confirmLabel;
  final Future<void> Function() onConfirm;

  /// Something is lost: it is red and asks in a dialog.
  final bool removes;

  @override
  State<ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<ConfirmButton> with Attempt {
  bool _asking = false;

  Future<void> _confirm() async {
    final done = await attempt(widget.onConfirm);
    if (done && mounted) setState(() => _asking = false);
  }

  void _ask() => showDialog<bool>(
    context: context,
    builder: (_) => RemovalDialog(
      title: widget.label,
      message: widget.message,
      confirmLabel: widget.confirmLabel,
      onConfirm: widget.onConfirm,
    ),
  );

  @override
  Widget build(BuildContext context) => widget.removes
      ? OutlinedButton(
          style: AppTheme.asksToRemove(context),
          onPressed: _ask,
          child: Text(widget.label),
        )
      : _asking
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(widget.message),
            if (error case final error?) FormError(error),
            Wrap(
              spacing: 12,
              runSpacing: 4,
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
