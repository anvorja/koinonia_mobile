import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'labeled_field.dart';

/// One answer among many, with its label always visible above it.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint = 'Elige una opción',
  });

  final String label;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final text = fieldStyle(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          Semantics(
            label: label,
            child: DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: true,
              itemHeight: null,
              style: text,
              // Tall enough for any finger.
              decoration: const InputDecoration(
                constraints: BoxConstraints(minHeight: 50),
              ),
              borderRadius: AppTheme.controlShape,
              hint: Text(hint, style: text),
              items: [
                for (final MapEntry(:key, value: name) in options.entries)
                  DropdownMenuItem(
                    value: key,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(name),
                    ),
                  ),
              ],
              // Closed, it takes one line.
              selectedItemBuilder: (_) => [
                for (final name in options.values)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
