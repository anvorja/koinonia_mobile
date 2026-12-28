import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';

/// A button that opens a short text, because what it does needs an explanation.
class TextAction extends StatefulWidget {
  const TextAction({
    super.key,
    required this.label,
    required this.field,
    required this.help,
    required this.send,
    required this.onSend,
    this.message,
    this.maxLength = 1000,
    this.before,
    this.removes = false,
    this.code = false,
  });

  final String label;
  final String field;
  final String help;
  final String send;
  final Future<void> Function(String text) onSend;

  /// What will happen.
  final String? message;
  final int maxLength;

  /// Another field, before the text.
  final Widget? before;

  /// Someone loses something: it is red.
  final bool removes;

  /// It is a code of letters and numbers, not a text.
  final bool code;

  @override
  State<TextAction> createState() => _TextActionState();
}

class _TextActionState extends State<TextAction> with Attempt {
  final _text = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _close() => setState(() {
    _open = false;
    _text.clear();
    error = null;
  });

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(() => widget.onSend(_text.text.trim()));
    if (done && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return OutlinedButton(
        style: widget.removes ? AppTheme.asksToRemove(context) : null,
        onPressed: () => setState(() => _open = true),
        child: Text(widget.label),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.message case final message?) ...[
          Text(message),
          const SizedBox(height: 16),
        ],
        ?widget.before,
        LabeledField(
          label: widget.field,
          controller: _text,
          help: widget.help,
          maxLength: widget.maxLength,
          maxLines: widget.code ? 1 : 5,
          autocorrect: !widget.code,
          capitalization: widget.code
              ? TextCapitalization.characters
              : TextCapitalization.sentences,
        ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              style: widget.removes ? AppTheme.removes(context) : null,
              onPressed: busy ? null : _send,
              child: Text(busy ? 'Guardando…' : widget.send),
            ),
            OutlinedButton(
              onPressed: busy ? null : _close,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
