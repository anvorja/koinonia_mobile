import 'package:flutter/material.dart';

import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/talent.dart';

/// It searches when asked to, and not with each letter: every search counts.
class TalentFilterForm extends StatefulWidget {
  const TalentFilterForm({super.key, required this.onSearch});

  final ValueChanged<TalentFilters> onSearch;

  @override
  State<TalentFilterForm> createState() => _TalentFilterFormState();
}

class _TalentFilterFormState extends State<TalentFilterForm>
    with AutomaticKeepAliveClientMixin {
  final _text = TextEditingController();
  final _place = TextEditingController();
  TalentCategory? _category;
  TalentKind? _kind;
  Terms? _terms;
  bool _open = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _text.dispose();
    _place.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    widget.onSearch((
      text: _text.text,
      category: _category,
      kind: _kind,
      terms: _terms,
      neighborhood: _place.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: '¿Qué necesitas?',
          controller: _text,
          maxLength: 80,
        ),
        if (_open) ...[
          ChoiceField<TalentCategory?>(
            label: 'Área',
            hint: 'Todas',
            value: _category,
            options: {
              null: 'Todas',
              for (final each in TalentCategory.values) each: each.label,
            },
            onChanged: (chosen) => _category = chosen,
          ),
          ChoiceField<TalentKind?>(
            label: 'Qué es',
            hint: 'Cualquiera',
            value: _kind,
            options: {
              null: 'Cualquiera',
              for (final each in TalentKind.values) each: each.label,
            },
            onChanged: (chosen) => _kind = chosen,
          ),
          ChoiceField<Terms?>(
            label: 'Cómo lo ofrece',
            hint: 'Cualquiera',
            value: _terms,
            options: {
              null: 'Cualquiera',
              for (final each in [Terms.volunteer, Terms.paid])
                each: each.label,
            },
            onChanged: (chosen) => _terms = chosen,
          ),
          LabeledField(
            label: 'Barrio',
            controller: _place,
            maxLength: 80,
            capitalization: TextCapitalization.words,
          ),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(onPressed: _search, child: const Text('Buscar')),
            if (!_open)
              OutlinedButton(
                onPressed: () => setState(() => _open = true),
                child: const Text('Más filtros'),
              ),
          ],
        ),
      ],
    );
  }
}
