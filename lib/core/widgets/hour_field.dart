import 'package:flutter/material.dart';

import '../dates/church_dates.dart';
import 'labeled_field.dart';

/// An hour of the church, chosen in the clock of the phone.
class HourField extends StatefulWidget {
  const HourField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Hora',
    this.question = 'Hora en que se reúnen',
  });

  final String label;

  /// What the clock of the phone says above.
  final String question;

  /// HH:mm, or null while nobody chooses it.
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<HourField> createState() => _HourFieldState();
}

class _HourFieldState extends State<HourField> {
  late final _text = TextEditingController(text: _labelOf(widget.value));

  static String _labelOf(String? time) =>
      time == null ? '' : describeHour(time);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final [hour, minute, ...] = (widget.value ?? '19:00').split(':');
    final chosen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(hour), minute: int.parse(minute)),
      helpText: widget.question,
    );
    if (chosen == null || !mounted) return;
    String two(int number) => '$number'.padLeft(2, '0');
    final time = '${two(chosen.hour)}:${two(chosen.minute)}';
    _text.text = _labelOf(time);
    widget.onChanged(time);
  }

  @override
  Widget build(BuildContext context) => LabeledField(
    label: widget.label,
    controller: _text,
    onTap: _choose,
    tapIcon: Icons.schedule_outlined,
  );
}
