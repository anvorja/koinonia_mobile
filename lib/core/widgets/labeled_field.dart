import 'package:flutter/material.dart';

/// Text field with its label always visible above it.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.help,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.capitalization = TextCapitalization.sentences,
    this.autofillHints,
    this.onTap,
    this.tapIcon = Icons.calendar_month_outlined,
    this.onClear,
    this.error,
    this.onSubmitted,
    this.autocorrect = true,
    this.secret = false,
  });

  final String label;
  final TextEditingController controller;
  final String? help;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final List<String>? autofillHints;

  /// The value is chosen elsewhere, such as in a calendar.
  final VoidCallback? onTap;
  final IconData tapIcon;

  /// Leaves the value empty again.
  final VoidCallback? onClear;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  final bool autocorrect;

  /// Hidden while it is written.
  final bool secret;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            style: fieldStyle(context),
            maxLength: maxLength,
            // It starts with one line and grows with the text.
            minLines: maxLines == 1 ? null : 1,
            maxLines: maxLines,
            obscureText: secret,
            autocorrect: autocorrect && !secret,
            enableSuggestions: autocorrect && !secret,
            onSubmitted: onSubmitted,
            textInputAction: onSubmitted == null ? null : TextInputAction.done,
            keyboardType: keyboardType,
            textCapitalization: capitalization,
            autofillHints: autofillHints,
            readOnly: onTap != null,
            onTap: onTap,
            decoration: InputDecoration(
              counterText: '',
              helperText: help,
              errorText: error,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 40,
              ),
              suffixIcon: switch ((onTap, onClear)) {
                (null, _) => null,
                (_, null) => Icon(tapIcon),
                (_, final clear?) => IconButton(
                  onPressed: clear,
                  tooltip: 'Borrar la fecha',
                  icon: const Icon(Icons.close),
                ),
              },
            ),
          ),
        ),
      ],
    ),
  );
}

/// What the field is for, small and always visible.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// What the person writes stands out more than its label.
TextStyle? fieldStyle(BuildContext context) => Theme.of(
  context,
).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500);

/// Why the last attempt to save failed.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}
