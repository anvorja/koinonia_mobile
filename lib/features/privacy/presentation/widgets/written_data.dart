import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/own_data.dart';
import 'facts.dart';
import 'personal_data_form.dart';

/// What the person wrote. Saving closes the form, so it is clear that it was
/// kept.
class WrittenData extends StatefulWidget {
  const WrittenData({super.key, required this.saved});

  final PersonalData? saved;

  @override
  State<WrittenData> createState() => _WrittenDataState();
}

// Kept alive so that scrolling the page does not lose what is being written.
class _WrittenDataState extends State<WrittenData>
    with AutomaticKeepAliveClientMixin {
  late PersonalData? _data = widget.saved;
  late bool _editing = _rows.isEmpty;
  bool _justSaved = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(WrittenData old) {
    super.didUpdateWidget(old);
    if (!identical(old.saved, widget.saved)) _data = widget.saved;
  }

  List<(String, String)> get _rows => [
    for (final (name, value) in [
      ('Teléfono', _data?.phone),
      ('Barrio', _data?.neighborhood),
      (
        'Fecha de nacimiento',
        switch (_data?.birthDate) {
          final day? => formatDate(day),
          null => null,
        },
      ),
      ('Sobre ti', _data?.about),
    ])
      if (value != null && value.isNotEmpty) (name, value),
  ];

  void _close({required bool saved}) {
    // Before the page gets shorter, so the result is on the screen.
    Scrollable.ensureVisible(context);
    setState(() {
      _justSaved = saved;
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final rows = _rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Lo que escribes tú'),
        if (_justSaved) ...[
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Icon(Icons.check_circle, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Datos guardados',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_editing)
          PersonalDataForm(
            saved: _data,
            onSaved: (data) {
              _data = data;
              _close(saved: true);
            },
            onCancel: rows.isEmpty ? null : () => _close(saved: false),
          )
        else ...[
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('No has escrito ningún dato.'),
            )
          else
            Facts(rows: rows),
          const SizedBox(height: 4),
          OutlinedButton(
            onPressed: () => setState(() {
              _justSaved = false;
              _editing = true;
            }),
            child: const Text('Editar mis datos'),
          ),
        ],
      ],
    );
  }
}
