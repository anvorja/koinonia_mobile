import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';

/// Does something at once, and tells below when it fails.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
  });

  final String label;
  final Future<void> Function() onPressed;
  final ButtonStyle? style;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> with Attempt {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      FilledButton(
        style: widget.style,
        onPressed: busy ? null : () => attempt(widget.onPressed),
        child: Text(busy ? 'Guardando…' : widget.label),
      ),
      if (error case final error?) FormError(error),
    ],
  );
}
