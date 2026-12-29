import 'package:flutter/material.dart';

import '../dates/church_dates.dart';
import 'labeled_field.dart';

/// A day chosen in the calendar of the phone: of the past, or with [daysAhead]
/// one of the next days.
class DateField extends StatefulWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
    this.optional = false,
    this.startYearsAgo = 30,
    this.daysAhead,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? help;

  /// It can go back to empty.
  final bool optional;

  /// Where the calendar opens while there is no value.
  final int startYearsAgo;

  /// How far it goes from today on. Null for the past.
  final int? daysAhead;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  late final _text = TextEditingController(text: _labelOf(widget.value));

  static String _labelOf(DateTime? day) => day == null ? '' : formatDate(day);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final today = DateTime.now();
    final ahead = widget.daysAhead;
    var start =
        widget.value ??
        (ahead == null ? DateTime(today.year - widget.startYearsAgo) : today);
    // Something kept from before may already have passed.
    if (ahead != null && start.isBefore(today)) start = today;
    final chosen = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: ahead == null ? DateTime(today.year - 119) : today,
      lastDate: ahead == null ? today : today.add(Duration(days: ahead)),
      initialDatePickerMode: ahead == null
          ? DatePickerMode.year
          : DatePickerMode.day,
      helpText: widget.label,
    );
    if (chosen != null && mounted) _change(chosen);
  }

  void _change(DateTime? day) {
    _text.text = _labelOf(day);
    widget.onChanged(day);
  }

  @override
  Widget build(BuildContext context) => LabeledField(
    label: widget.label,
    controller: _text,
    onTap: _choose,
    onClear: widget.optional && widget.value != null
        ? () => _change(null)
        : null,
    help: widget.help,
  );
}
