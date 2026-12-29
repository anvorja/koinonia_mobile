import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/labeled_field.dart';
import '../providers/territory_providers.dart';

/// Suggests the official names while the person writes, and accepts any other:
/// people also live outside Cali.
class AreaField extends ConsumerWidget {
  const AreaField({super.key, required this.controller, required this.help});

  static const _shown = 5;
  static const _from = 3;

  final TextEditingController controller;
  final String help;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(areaNamesProvider).value ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Barrio',
          controller: controller,
          maxLength: 80,
          capitalization: TextCapitalization.words,
          help: help,
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) {
            final found = _matches(names, value.text);
            if (found.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final name in found)
                    ActionChip(
                      label: Text(name),
                      onPressed: () => controller.value = TextEditingValue(
                        text: name,
                        selection: TextSelection.collapsed(offset: name.length),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  static List<String> _matches(List<String> names, String written) {
    final wanted = _plain(written);
    if (wanted.length < _from || names.contains(written.trim())) {
      return const [];
    }
    return [
      ...names.where((name) => _plain(name).contains(wanted)).take(_shown),
    ];
  }

  static String _plain(String text) {
    const marks = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    return text
        .trim()
        .toLowerCase()
        .split('')
        .map((letter) => marks[letter] ?? letter)
        .join();
  }
}
