import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/talent.dart';
import '../providers/talents_providers.dart';

/// Without [talent] it adds another one.
class TalentForm extends ConsumerStatefulWidget {
  const TalentForm({super.key, this.talent, required this.onClose});

  final OwnTalent? talent;
  final VoidCallback onClose;

  @override
  ConsumerState<TalentForm> createState() => _TalentFormState();
}

class _TalentFormState extends ConsumerState<TalentForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _title = TextEditingController(text: widget.talent?.about.title);
  late final _description = TextEditingController(
    text: widget.talent?.about.description,
  );
  late TalentKind? _kind = widget.talent?.about.kind;
  late TalentCategory? _category = widget.talent?.about.category;
  late Terms _terms = widget.talent?.about.terms ?? Terms.notOffered;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final (kind, category) = (_kind, _category);
    if (kind == null || category == null) {
      setState(() => error = 'Elige qué es y de qué área.');
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => ref
          .read(talentsRepositoryProvider)
          .save(
            TalentDraft(
              kind: kind,
              category: category,
              title: _title.text,
              description: _description.text,
              terms: _terms,
            ),
            before: widget.talent,
          ),
    );
    if (!done) return;
    container.invalidate(ownTalentsProvider);
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceField<TalentKind>(
          label: '¿Qué es?',
          value: _kind,
          options: {for (final each in TalentKind.values) each: each.label},
          onChanged: (chosen) => setState(() {
            _kind = chosen;
            error = null;
          }),
        ),
        LabeledField(
          label: 'Nombre',
          controller: _title,
          maxLength: 80,
          help: 'Por ejemplo: electricista, guitarra o contadora.',
        ),
        ChoiceField<TalentCategory>(
          label: 'Área',
          value: _category,
          options: {for (final each in TalentCategory.values) each: each.label},
          onChanged: (chosen) => setState(() {
            _category = chosen;
            error = null;
          }),
        ),
        LabeledField(
          label: 'Descripción (opcional)',
          controller: _description,
          maxLength: 300,
          maxLines: 6,
          help: 'No escribas aquí tu teléfono ni tu dirección.',
        ),
        ChoiceField<Terms>(
          label: '¿Lo ofreces?',
          value: _terms,
          options: {for (final each in Terms.values) each: each.label},
          onChanged: (chosen) =>
              setState(() => _terms = chosen ?? Terms.notOffered),
        ),
        if (widget.talent?.review == Review.verified)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'Si cambias qué es, el nombre, el área o la descripción, la '
              'iglesia tendrá que revisar tu documento otra vez.',
            ),
          ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: busy ? null : _save,
              child: Text(busy ? 'Guardando…' : 'Guardar'),
            ),
            OutlinedButton(
              onPressed: busy ? null : widget.onClose,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
