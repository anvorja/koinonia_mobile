import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../privacy/domain/entities/community_person.dart';
import '../../../talents/domain/entities/talent.dart';
import '../../domain/entities/safety_report.dart';
import '../providers/safety_providers.dart';
import 'choice_panel.dart';

class ReportForm extends ConsumerStatefulWidget {
  const ReportForm({super.key, this.about, this.talent});

  /// The person whose profile was open; without it, they are described.
  final CommunityPerson? about;

  /// The one of their talents that worries, if it is only one.
  final Talent? talent;

  @override
  ConsumerState<ReportForm> createState() => _ReportFormState();
}

// Kept alive so that scrolling never loses what was written.
class _ReportFormState extends ConsumerState<ReportForm>
    with AutomaticKeepAliveClientMixin {
  final _person = TextEditingController();
  final _description = TextEditingController();
  ReportCategory? _category;
  Avoid _avoid = Avoid.nobody;
  bool _busy = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _person.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final category = _category;
    if (category == null) {
      setState(() => _error = 'Elige qué pasó.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(safetyRepositoryProvider)
          .report(
            NewReport(
              category: category,
              description: _description.text,
              avoid: _avoid,
              person: widget.about?.name ?? _person.text,
              accountId: widget.about?.accountId,
              talentId: widget.talent?.id,
            ),
          );
      container.invalidate(ownReportsProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Recibimos tu denuncia')),
      );
      if (mounted) context.go('/perfil/seguridad');
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.about case final person?)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              widget.talent == null
                  ? 'Sobre ${person.name}'
                  : 'Sobre ${person.name}, por su talento '
                        '«${widget.talent!.about.title}»',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          )
        else
          LabeledField(
            label: '¿De quién se trata?',
            controller: _person,
            maxLength: 200,
            capitalization: TextCapitalization.words,
            help: 'Su nombre o cómo reconocerla. Si no lo sabes, déjalo vacío.',
          ),
        ChoicePanel<ReportCategory>(
          title: '¿Qué pasó?',
          options: {for (final each in ReportCategory.values) each: each.label},
          value: _category,
          onChanged: (chosen) => setState(() {
            _category = chosen;
            _error = null;
          }),
        ),
        LabeledField(
          label: 'Cuéntanos',
          controller: _description,
          maxLength: 2000,
          maxLines: 8,
          help:
              'Qué pasó, cuándo y dónde. Escribe solo lo necesario para '
              'entenderlo.',
        ),
        ChoicePanel<Avoid>(
          title: '¿Quién puede leerla?',
          options: {for (final each in Avoid.values) each: each.label},
          value: _avoid,
          onChanged: (chosen) => setState(() => _avoid = chosen),
          help:
              'Si se trata de alguien de ese equipo, déjalo por fuera. Nadie '
              'lee una denuncia sobre su propia cuenta.',
        ),
        const Text(
          'No le avisamos a la persona. El equipo sí verá que la enviaste tú, '
          'para poder ayudarte.',
        ),
        const SizedBox(height: 20),
        if (_error case final error?) FormError(error),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: Text(_busy ? 'Enviando…' : 'Enviar denuncia'),
        ),
      ],
    );
  }
}
