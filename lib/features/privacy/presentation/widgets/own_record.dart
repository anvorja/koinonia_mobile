import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/own_data.dart';
import '../providers/privacy_providers.dart';
import 'facts.dart';
import 'saved_notice.dart';

/// What the church registered, for the person to check. They change only what
/// they know better.
class OwnRecord extends ConsumerStatefulWidget {
  const OwnRecord({super.key, required this.record});

  final OfficialRecord record;

  @override
  ConsumerState<OwnRecord> createState() => _OwnRecordState();
}

// Kept alive so that scrolling the page does not lose what is being written.
class _OwnRecordState extends ConsumerState<OwnRecord>
    with AutomaticKeepAliveClientMixin {
  late OfficialRecord _record = widget.record;
  late final _place = TextEditingController(text: _record.neighborhood);
  late final _occupation = TextEditingController(text: _record.occupation);
  bool _editing = false;
  bool _busy = false;
  bool _justSaved = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(OwnRecord old) {
    super.didUpdateWidget(old);
    if (!identical(old.record, widget.record)) _record = widget.record;
  }

  @override
  void dispose() {
    _place.dispose();
    _occupation.dispose();
    super.dispose();
  }

  Future<void> _save(String? neighborhood, String? occupation) async {
    if (_busy) return;
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final kept = await ref
          .read(privacyRepositoryProvider)
          .updateRecord(
            neighborhood: neighborhood,
            occupation: occupation,
            version: _record.version,
          );
      container
        ..invalidate(ownDataProvider)
        ..invalidate(reviewPendingProvider);
      if (!mounted) return;
      // Before the page gets shorter, so the result is on the screen.
      Scrollable.ensureVisible(context);
      _record = kept ?? _record;
      _editing = false;
      _justSaved = true;
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _edit({required bool open}) {
    // The form is much shorter than the data: it would stay out of the screen.
    Scrollable.ensureVisible(context);
    setState(() {
      _place.text = _record.neighborhood ?? '';
      _occupation.text = _record.occupation ?? '';
      _editing = open;
      _justSaved = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Lo que lleva la iglesia'),
        if (_justSaved) const SavedNotice(),
        if (_editing) ..._form() else ..._facts(),
      ],
    );
  }

  List<Widget> _facts() => [
    if (!_record.reviewed)
      const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text(
          'La iglesia registró estos datos. Revísalos: puedes cambiar tu '
          'barrio y tu ocupación, y pedir más abajo que corrijan lo demás.',
        ),
      ),
    Facts(rows: _rows(_record)),
    const SizedBox(height: 4),
    if (_error case final error?) FormError(error),
    Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (!_record.reviewed)
          FilledButton(
            onPressed: _busy
                ? null
                : () => _save(_record.neighborhood, _record.occupation),
            child: Text(_busy ? 'Guardando…' : 'Mis datos están bien'),
          ),
        OutlinedButton(
          onPressed: _busy ? null : () => _edit(open: true),
          child: const Text('Cambiar barrio u ocupación'),
        ),
      ],
    ),
  ];

  List<Widget> _form() => [
    LabeledField(
      label: 'Barrio',
      controller: _place,
      maxLength: 80,
      capitalization: TextCapitalization.words,
      help: 'Solo el barrio, sin la dirección.',
    ),
    LabeledField(label: 'Ocupación', controller: _occupation, maxLength: 80),
    if (_error case final error?) FormError(error),
    Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton(
          onPressed: _busy ? null : () => _save(_place.text, _occupation.text),
          child: Text(_busy ? 'Guardando…' : 'Guardar'),
        ),
        OutlinedButton(
          onPressed: _busy ? null : () => _edit(open: false),
          child: const Text('Volver'),
        ),
      ],
    ),
  ];
}

List<(String, String)> _rows(OfficialRecord record) => [
  for (final (name, value) in [
    ('Nombre completo', record.legalName),
    ('Relación con la iglesia', record.membership),
    ('Fecha de nacimiento', _date(record.birthDate)),
    (
      'Edad',
      record.ageGroup == null
          ? null
          : '${_years(record.age)} (${record.ageGroup})',
    ),
    ('Próximo cumpleaños', _date(record.nextBirthday)),
    ('Asiste desde', _date(record.attendingSince)),
    ('Años congregándose', _years(record.yearsAttending)),
    ('Miembro desde', _date(record.memberSince)),
    ('Antigüedad como miembro', _years(record.yearsAsMember)),
    ('Bautismo', _date(record.baptizedOn) ?? record.baptism),
    ('Sede', record.campus),
    ('Correo', record.email),
    ('Barrio', record.neighborhood),
    ('Dirección', record.address),
    ('Ocupación', record.occupation),
  ])
    if (value != null && value.isNotEmpty) (name, value),
];

String? _date(DateTime? day) => day == null ? null : formatDate(day);

String? _years(int? count) => switch (count) {
  null => null,
  0 => 'Menos de un año',
  1 => '1 año',
  _ => '$count años',
};
