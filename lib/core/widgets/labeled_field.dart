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
    this.onClear,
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

  /// Leaves the value empty again.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            maxLength: maxLength,
            minLines: maxLines == 1 ? null : 3,
            maxLines: maxLines,
            keyboardType: keyboardType,
            textCapitalization: capitalization,
            autofillHints: autofillHints,
            readOnly: onTap != null,
            onTap: onTap,
            decoration: InputDecoration(
              counterText: '',
              helperText: help,
              suffixIcon: switch ((onTap, onClear)) {
                (null, _) => null,
                (_, null) => const Icon(Icons.calendar_month_outlined),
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
