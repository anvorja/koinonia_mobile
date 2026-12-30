import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/home_offer.dart';
import '../providers/homes_providers.dart';

enum _Answer {
  always(HomeAvailability.always),
  sometimes(HomeAvailability.sometimes),
  dates(HomeAvailability.dates),
  askFirst(HomeAvailability.askFirst),

  /// Nothing is kept.
  notNow(null);

  const _Answer(this.availability);

  final HomeAvailability? availability;

  String get label => availability?.own ?? 'Por ahora no';
}

/// Without [offer] it is a new one.
class HomeOfferForm extends ConsumerStatefulWidget {
  const HomeOfferForm({super.key, this.offer, this.onClose});

  final HomeOffer? offer;
  final VoidCallback? onClose;

  @override
  ConsumerState<HomeOfferForm> createState() => _HomeOfferFormState();
}

class _HomeOfferFormState extends ConsumerState<HomeOfferForm> with Attempt {
  late final HomeTerms? _before = widget.offer?.terms;
  late final _capacity = TextEditingController(
    text: '${_before?.capacity ?? 10}',
  );
  late _Answer? _answer = _before == null
      ? null
      : _Answer.values.firstWhere(
          (each) => each.availability == _before.availability,
        );
  late final _days = {...?_before?.days};
  late String? _from = _before?.from;
  late String? _until = _before?.until;
  late HomeFrequency _frequency =
      _before?.frequency ?? HomeFrequency.onceAMonth;
  late bool _restWeek = _before?.restWeek ?? false;
  late bool _children = _before?.children ?? true;
  late bool _parking = _before?.parking ?? false;
  late HomeAccess? _access = _before?.access;
  late DateTime? _firstDay = _before?.firstDay;
  late DateTime? _lastDay = _before?.lastDay;
  late bool _agree = _before != null;

  @override
  void dispose() {
    _capacity.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    error = null;
  });

  Future<void> _send() async {
    final availability = _answer?.availability;
    final (from, until, access) = (_from, _until, _access);
    final problem = availability == null
        ? 'Elige cuándo puedes.'
        : availability == HomeAvailability.dates &&
              (_firstDay == null || _lastDay == null)
        ? 'Elige desde qué día y hasta qué día.'
        : _days.isEmpty
        ? 'Elige al menos un día.'
        : from == null || until == null
        ? 'Elige desde qué hora y hasta qué hora.'
        : access == null
        ? 'Elige cómo se entra a tu casa.'
        : !_agree
        ? 'Confirma que los demás adultos de tu casa están de acuerdo.'
        : null;
    if (problem != null ||
        availability == null ||
        from == null ||
        until == null ||
        access == null) {
      setState(() => error = problem);
      return;
    }
    FocusScope.of(context).unfocus();
    final terms = HomeTerms(
      availability: availability,
      capacity: int.tryParse(_capacity.text.trim()) ?? 0,
      days: {
        for (final day in GroupDay.values)
          if (_days.contains(day)) day,
      },
      from: from,
      until: until,
      frequency: _frequency,
      restWeek: _restWeek,
      children: _children,
      parking: _parking,
      access: access,
      firstDay: availability == HomeAvailability.dates ? _firstDay : null,
      lastDay: availability == HomeAvailability.dates ? _lastDay : null,
    );
    final done = await attempt(
      () => changeHomes(context, (homes) => homes.offer(terms, widget.offer)),
    );
    if (done && mounted) widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ChoiceField<_Answer>(
        label: '¿Quieres ofrecer tu casa?',
        value: _answer,
        options: {
          for (final each in _Answer.values)
            if (each != _Answer.notNow || widget.offer == null)
              each: each.label,
        },
        onChanged: (answer) => _edit(() => _answer = answer),
      ),
      if (_answer == _Answer.notNow)
        const Text(
          'Está bien. No guardamos nada ni te lo volvemos a preguntar. Si '
          'algún día quieres, esta página sigue aquí.',
        )
      else ...[
        ..._terms(context),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed: busy ? null : _send,
              child: Text(
                busy
                    ? 'Guardando…'
                    : widget.offer == null
                    ? 'Ofrecer mi casa'
                    : 'Guardar',
              ),
            ),
            if (widget.onClose case final close?)
              OutlinedButton(
                onPressed: busy ? null : close,
                child: const Text('Volver'),
              ),
          ],
        ),
      ],
    ],
  );

  List<Widget> _terms(BuildContext context) => [
    if (_answer == _Answer.dates) ...[
      DateField(
        label: 'Desde el día',
        value: _firstDay,
        daysAhead: 365,
        onChanged: (day) => _edit(() => _firstDay = day),
      ),
      DateField(
        label: 'Hasta el día',
        value: _lastDay,
        daysAhead: 365,
        onChanged: (day) => _edit(() => _lastDay = day),
      ),
    ],
    LabeledField(
      label: '¿Cuántas personas caben?',
      controller: _capacity,
      maxLength: 2,
      keyboardType: TextInputType.number,
    ),
    const FieldLabel('¿Qué días?'),
    Wrap(
      spacing: 8,
      children: [
        for (final day in GroupDay.values)
          FilterChip(
            label: Text(day.label),
            selected: _days.contains(day),
            onSelected: (chosen) =>
                _edit(() => chosen ? _days.add(day) : _days.remove(day)),
          ),
      ],
    ),
    const SizedBox(height: 20),
    HourField(
      label: 'Desde las',
      question: 'Desde qué hora puedes',
      value: _from,
      onChanged: (time) => _edit(() => _from = time),
    ),
    HourField(
      label: 'Hasta las',
      question: 'Hasta qué hora puedes',
      value: _until,
      onChanged: (time) => _edit(() => _until = time),
    ),
    ChoiceField<HomeFrequency>(
      label: '¿Cada cuánto?',
      value: _frequency,
      options: {for (final each in HomeFrequency.values) each: each.label},
      onChanged: (each) => _edit(() => _frequency = each ?? _frequency),
    ),
    ChoiceField<HomeAccess>(
      label: '¿Cómo se entra a tu casa?',
      value: _access,
      options: {for (final each in HomeAccess.values) each: each.label},
      onChanged: (each) => _edit(() => _access = each),
    ),
    CheckField(
      label: 'Nunca dos semanas seguidas',
      value: _restWeek,
      onChanged: (yes) => _edit(() => _restWeek = yes),
    ),
    CheckField(
      label: 'Recibo niños',
      value: _children,
      onChanged: (yes) => _edit(() => _children = yes),
    ),
    CheckField(
      label: 'Hay dónde parquear',
      value: _parking,
      onChanged: (yes) => _edit(() => _parking = yes),
    ),
    CheckField(
      label: 'Los demás adultos de mi casa están de acuerdo',
      help: 'Si vives solo, márcalo también.',
      value: _agree,
      onChanged: (yes) => _edit(() => _agree = yes),
    ),
  ];
}
