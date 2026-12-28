import 'package:flutter/material.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../verification/domain/entities/declaration.dart';
import '../../domain/entities/office_declaration.dart';

/// What the person declared, to compare one by one. The rest of the record is
/// completed on the web.
class NewRecordForm extends StatefulWidget {
  const NewRecordForm({
    super.key,
    required this.declared,
    required this.onSend,
    required this.onCancel,
  });

  final Declaration declared;
  final Future<void> Function(NewRecord record, {required bool anyway}) onSend;
  final VoidCallback onCancel;

  @override
  State<NewRecordForm> createState() => _NewRecordFormState();
}

class _NewRecordFormState extends State<NewRecordForm> {
  late final _said = widget.declared;
  late final _name = TextEditingController(text: _said.legalName);
  final _note = TextEditingController();
  late DateTime? _birthDate = _said.birthDate;
  late DateTime? _attendingSince = _said.attendingSince;
  late Membership _membership = Membership.declaredAs(_said.relation);
  late Baptism _baptism = Baptism.declaredAs(_said.baptism);
  DateTime? _baptizedOn;
  final _checked = <Checked>{};
  bool _busy = false;
  bool _repeated = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(_nameChanged);
  }

  late String _lastName = _name.text;

  // The controller also tells when only the cursor moves.
  void _nameChanged() {
    if (_name.text == _lastName) return;
    _lastName = _name.text;
    _edit(Checked.legalName, () {});
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  /// The mark was given to another value.
  void _edit(Checked? fact, VoidCallback change) => setState(() {
    change();
    _checked.remove(fact);
    _repeated = false;
    _error = null;
  });

  bool _isDeclared(Checked fact) => switch (fact) {
    Checked.birthDate => _said.birthDate != null,
    Checked.attendingSince => _said.attendingSince != null,
    Checked.baptism => _said.baptism != DeclaredBaptism.unsaid,
    _ => true,
  };

  /// Nothing to check in what was left empty or without verifying.
  bool _mustCheck(Checked fact) =>
      _isDeclared(fact) &&
      switch (fact) {
        Checked.legalName => _name.text.trim().isNotEmpty,
        Checked.birthDate => _birthDate != null,
        Checked.attendingSince => _attendingSince != null,
        Checked.baptism => _baptism != Baptism.unverified,
        Checked.membership => true,
      };

  Future<void> _send({bool anyway = false}) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final checks = Checked.values.where(_mustCheck).toSet();
    if (!_checked.containsAll(checks)) {
      setState(
        () =>
            _error = 'Marca «Lo comprobé» en cada dato que declaró la persona.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSend(
        NewRecord(
          legalName: _name.text.trim(),
          membership: _membership,
          birthDate: _birthDate,
          attendingSince: _attendingSince,
          baptism: _baptism,
          baptizedOn: _baptism == Baptism.confirmed ? _baptizedOn : null,
          note: _note.text.trim(),
          checked: checks,
        ),
        anyway: anyway,
      );
    } on AppFailure catch (failure) {
      _error = failure.message;
      _repeated = failure.code == 'POSSIBLE_DUPLICATE';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _check(Checked fact, String what) => _mustCheck(fact)
      ? CheckField(
          label: 'Lo comprobé',
          help: what,
          value: _checked.contains(fact),
          onChanged: (yes) => setState(() {
            yes ? _checked.add(fact) : _checked.remove(fact);
            _error = null;
          }),
        )
      : const SizedBox.shrink();

  String? _help(Checked fact) => _isDeclared(fact)
      ? 'Es lo que declaró. Compáralo y corrígelo si hace falta.'
      : null;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Crear una ficha nueva'),
      const Text(
        'Compara cada dato con su documento o con el registro de la iglesia, '
        'corrige lo que haga falta y marca «Lo comprobé». Al guardar, la '
        'cuenta queda verificada. Los demás datos de la ficha se completan en '
        'la web.',
      ),
      const SizedBox(height: 20),
      LabeledField(
        label: 'Nombre completo',
        controller: _name,
        maxLength: 120,
        autocorrect: false,
        capitalization: TextCapitalization.words,
        help: _help(Checked.legalName),
      ),
      _check(Checked.legalName, 'El nombre completo'),
      ChoiceField(
        label: 'Relación con la iglesia',
        options: {for (final each in Membership.values) each: each.label},
        value: _membership,
        onChanged: (value) =>
            _edit(Checked.membership, () => _membership = value!),
      ),
      _check(Checked.membership, 'La relación con la iglesia'),
      DateField(
        label: 'Fecha de nacimiento',
        value: _birthDate,
        optional: true,
        help: _help(Checked.birthDate),
        onChanged: (day) => _edit(Checked.birthDate, () => _birthDate = day),
      ),
      _check(Checked.birthDate, 'La fecha de nacimiento'),
      DateField(
        label: 'Asiste desde',
        value: _attendingSince,
        optional: true,
        startYearsAgo: 1,
        help: 'Déjala vacía si no puedes comprobarla.',
        onChanged: (day) =>
            _edit(Checked.attendingSince, () => _attendingSince = day),
      ),
      _check(Checked.attendingSince, 'Desde cuándo asiste'),
      ChoiceField(
        label: 'Bautismo. Si no puedes comprobarlo, elige «Sin verificar»',
        options: {for (final each in Baptism.values) each: each.label},
        value: _baptism,
        onChanged: (value) => _edit(Checked.baptism, () => _baptism = value!),
      ),
      _check(Checked.baptism, 'El bautismo'),
      if (_baptism == Baptism.confirmed)
        DateField(
          label: 'Fecha de bautismo',
          value: _baptizedOn,
          optional: true,
          startYearsAgo: 1,
          help: 'Déjala vacía si no se conoce.',
          onChanged: (day) => _edit(null, () => _baptizedOn = day),
        ),
      LabeledField(
        label: 'Motivo o soporte',
        controller: _note,
        maxLength: 300,
        maxLines: 5,
        help:
            'Con qué lo comprobaste. Por ejemplo, «Cédula y acta de '
            'bautismo». Queda en el historial.',
      ),
      if (_error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            onPressed: _busy ? null : _send,
            child: Text(_busy ? 'Guardando…' : 'Guardar'),
          ),
          if (_repeated)
            OutlinedButton(
              onPressed: _busy ? null : () => _send(anyway: true),
              child: const Text('Es otra persona, guardar'),
            ),
          OutlinedButton(
            onPressed: _busy ? null : widget.onCancel,
            child: const Text('Volver'),
          ),
        ],
      ),
    ],
  );
}
