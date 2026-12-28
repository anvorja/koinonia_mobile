import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../privacy/presentation/widgets/facts.dart';
import '../../../privacy/presentation/widgets/record_rows.dart';
import '../../domain/entities/office_declaration.dart';
import '../../domain/repositories/office_repository.dart';
import '../pages/office_declarations_page.dart';
import '../providers/office_providers.dart';
import 'new_record_form.dart';
import 'text_action.dart';

/// Joins the account to its record, writes a new one, or does not accept it.
class AnswerDeclaration extends StatefulWidget {
  const AnswerDeclaration({super.key, required this.review});

  final DeclarationReview review;

  @override
  State<AnswerDeclaration> createState() => _AnswerDeclarationState();
}

// Kept alive so that scrolling the page does not lose what is being written.
class _AnswerDeclarationState extends State<AnswerDeclaration>
    with AutomaticKeepAliveClientMixin {
  FoundRecord? _chosen;
  bool _writing = false;

  @override
  bool get wantKeepAlive => true;

  /// Answered, there is nothing left to read here.
  Future<void> _answer(Future<void> Function(OfficeRepository) change) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await changeOffice(context, change);
    } on AppFailure catch (failure) {
      // Someone answered or corrected it meanwhile.
      if (failure.status == 404 ||
          failure.status == 409 && failure.code != 'POSSIBLE_DUPLICATE') {
        container.invalidate(
          officeDeclarationProvider(widget.review.accountId),
        );
      }
      rethrow;
    }
    router.go(OfficeDeclarationsPage.path);
    messenger.showSnackBar(const SnackBar(content: Text('Quedó respondida')));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final review = widget.review;
    if (_writing) {
      return NewRecordForm(
        declared: review.declared,
        onSend: (record, {required anyway}) => _answer(
          (office) => office.registerPerson(review, record, anyway: anyway),
        ),
        onCancel: () => setState(() => _writing = false),
      );
    }
    if (_chosen case final chosen?) {
      return _Join(
        chosen: chosen,
        onSend: (note) =>
            _answer((office) => office.joinRecord(review, chosen.id, note)),
        onCancel: () => setState(() => _chosen = null),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('¿Ya tiene una ficha?'),
        if (review.similar.isEmpty)
          const Text('Ninguna ficha se parece a lo que declaró.')
        else
          Panel(
            children: [
              for (final each in review.similar)
                Padding(
                  padding: AppTheme.blockPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Facts(rows: recordRows(each.record)),
                      if (each.taken)
                        const Text('Esta ficha ya está unida a otra cuenta.')
                      else
                        _ItIsThisOne(
                          name: each.record.legalName,
                          onPressed: () => setState(
                            () => _chosen = FoundRecord(
                              id: each.id,
                              legalName: each.record.legalName,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: 20),
        _OtherRecord(onChoose: (record) => setState(() => _chosen = record)),
        const SizedBox(height: 28),
        const SectionTitle('Si no la tiene'),
        FilledButton(
          onPressed: () => setState(() => _writing = true),
          child: const Text('Crear una ficha nueva'),
        ),
        const SizedBox(height: 12),
        TextAction(
          label: 'No aceptar',
          field: '¿Por qué no se acepta?',
          help: 'La persona lo leerá, y podrá corregir y enviar de nuevo.',
          maxLength: 300,
          removes: true,
          send: 'Responder',
          onSend: (reason) =>
              _answer((office) => office.rejectDeclaration(review, reason)),
        ),
      ],
    );
  }
}

class _ItIsThisOne extends StatelessWidget {
  const _ItIsThisOne({required this.name, required this.onPressed});

  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    child: Text('Es esta persona', semanticsLabel: 'Es esta persona: $name'),
  );
}

class _Join extends StatefulWidget {
  const _Join({
    required this.chosen,
    required this.onSend,
    required this.onCancel,
  });

  final FoundRecord chosen;
  final Future<void> Function(String note) onSend;
  final VoidCallback onCancel;

  @override
  State<_Join> createState() => _JoinState();
}

class _JoinState extends State<_Join> with Attempt {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    attempt(() => widget.onSend(_note.text.trim()));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle('Unir la cuenta a la ficha de ${widget.chosen.legalName}'),
      const Text(
        'Esta cuenta quedará verificada y verá esa ficha. Los datos de la '
        'ficha no cambian. Solo si le falta la fecha de nacimiento, se guarda '
        'la que declaró: compárala antes con su documento.',
      ),
      const SizedBox(height: 20),
      LabeledField(
        label: '¿Cómo confirmaste quién es?',
        controller: _note,
        maxLength: 300,
        maxLines: 5,
        help:
            'Por ejemplo, «Vino a la oficina con su documento». Queda en el '
            'historial.',
      ),
      if (error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            onPressed: busy ? null : _send,
            child: Text(busy ? 'Guardando…' : 'Unir y verificar'),
          ),
          OutlinedButton(
            onPressed: busy ? null : widget.onCancel,
            child: const Text('Volver'),
          ),
        ],
      ),
    ],
  );
}

/// The name in the record may be written in a very different way.
class _OtherRecord extends ConsumerStatefulWidget {
  const _OtherRecord({required this.onChoose});

  final ValueChanged<FoundRecord> onChoose;

  @override
  ConsumerState<_OtherRecord> createState() => _OtherRecordState();
}

class _OtherRecordState extends ConsumerState<_OtherRecord> {
  final _text = TextEditingController();
  String _sought = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    setState(() => _sought = _text.text.trim());
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Buscar otra ficha por nombre',
        controller: _text,
        maxLength: 80,
        autocorrect: false,
        capitalization: TextCapitalization.words,
        onSubmitted: (_) => _search(),
      ),
      OutlinedButton(onPressed: _search, child: const Text('Buscar')),
      if (_sought.isNotEmpty) ...[
        const SizedBox(height: 16),
        AsyncSection<FoundRecord>(
          value: ref.watch(freeRecordsProvider(_sought)),
          empty: 'No hay fichas sin cuenta con ese nombre.',
          onRetry: () => ref.invalidate(freeRecordsProvider),
          builder: (records) => Panel(
            children: [
              for (final record in records)
                Padding(
                  padding: AppTheme.blockPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        record.legalName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      _ItIsThisOne(
                        name: record.legalName,
                        onPressed: () => widget.onChoose(record),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );
}
