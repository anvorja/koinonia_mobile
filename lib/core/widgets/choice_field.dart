import 'package:flutter/material.dart';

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
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Text(label, style: text.labelLarge)),
          const SizedBox(height: 8),
          Semantics(
            label: label,
            child: DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: true,
              itemHeight: null,
              style: text.bodyLarge,
              borderRadius: BorderRadius.circular(12),
              hint: Text(hint, style: text.bodyLarge),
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
