import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'attempt.dart';
import 'labeled_field.dart';

/// Asks before losing something. It answers true once it is done.
class RemovalDialog extends StatefulWidget {
  const RemovalDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.onConfirm,
  });

  final String title;
  final String message;
  final String confirmLabel;

  /// Done before closing, so that a failure is told here.
  final Future<void> Function()? onConfirm;

  @override
  State<RemovalDialog> createState() => _RemovalDialogState();
}

class _RemovalDialogState extends State<RemovalDialog> with Attempt {
  Future<void> _confirm() async {
    final done = await attempt(() async => widget.onConfirm?.call());
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(widget.message),
          if (error case final error?) FormError(error),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        FilledButton(
          style: AppTheme.removes(context),
          onPressed: busy ? null : _confirm,
          child: Text(busy ? 'Un momento…' : widget.confirmLabel),
        ),
      ],
    ),
  );
}
