import 'package:flutter/material.dart';

/// One bar for each day of a month. The list of days has the same numbers.
class DayBars extends StatelessWidget {
  const DayBars({super.key, required this.name, required this.values});

  final String name;

  /// From the first day of the month.
  final List<int> values;

  static const _height = 72.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = values.fold(0, (all, each) => all + each);
    final most = values.fold(1, (top, each) => each > top ? each : top);
    return Semantics(
      label: '$name por día: $total este mes, $most en el día de más uso.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text('$name: $total'),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: SizedBox(
              height: _height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final each in values)
                    Expanded(
                      child: Container(
                        height: each == 0
                            ? 0
                            : (_height * each / most).clamp(2, _height),
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          DefaultTextStyle.merge(
            style: theme.textTheme.bodySmall,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('1'), Text('${values.length}')],
            ),
          ),
        ],
      ),
    );
  }
}
