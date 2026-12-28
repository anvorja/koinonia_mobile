import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/declaration.dart';
import '../providers/declaration_providers.dart';

/// The office has it and has not answered.
class SentNotice extends ConsumerStatefulWidget {
  const SentNotice({super.key, required this.sent, required this.onEdit});

  final SentDeclaration sent;
  final VoidCallback onEdit;

  @override
  ConsumerState<SentNotice> createState() => _SentNoticeState();
}

class _SentNoticeState extends ConsumerState<SentNotice> {
  bool _busy = false;
  String? _error;

  Future<void> _withdraw() async {
    if (_busy || await _confirm() != true || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(declarationRepositoryProvider).withdraw();
      container.invalidate(ownDeclarationProvider);
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirm() => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Retirar la solicitud?'),
      content: const Text(
        'Borraremos lo que enviaste. Podrás enviarlo de nuevo cuando quieras.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Borrar y retirar'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            header: true,
            child: Text(
              'Recibimos tus datos',
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Los enviaste el ${formatDate(widget.sent.sentOn)} a nombre de '
            '${widget.sent.content.legalName}. La oficina los revisa en orden '
            'de llegada.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Mientras no te respondan, puedes corregirlos sin perder tu turno. '
            'Cuando lo hagan, te llegará un aviso y verás aquí la respuesta.',
          ),
          const SizedBox(height: 16),
          if (_error case final error?) FormError(error),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              OutlinedButton(
                onPressed: _busy ? null : widget.onEdit,
                child: const Text('Corregir mis datos'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : _withdraw,
                child: Text(_busy ? 'Borrando…' : 'Retirar la solicitud'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
