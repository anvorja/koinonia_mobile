import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';

/// The office says what is needed, looking at what there is.
class WantedDesk extends ConsumerWidget {
  const WantedDesk({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(wantedProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Qué se necesita hoy'),
        const Text(
          'Lo lee cualquier persona, aunque no tenga cuenta. Las cantidades no '
          'se muestran.',
        ),
        const SizedBox(height: 16),
        switch (reading.value) {
          final wanted? => Panel(
            children: [
              for (final category in Category.values)
                _Row(
                  key: ValueKey(category),
                  category: category,
                  total: store.totalOf(category),
                  wanted: wanted
                      .where((each) => each.category == category)
                      .firstOrNull,
                ),
            ],
          ),
          null when reading.hasError && !reading.isLoading => ErrorNotice(
            error: reading.error!,
            onRetry: () => ref.invalidate(wantedProvider),
          ),
          null => const LoadingNotice(),
        },
      ],
    );
  }
}

class _Row extends StatefulWidget {
  const _Row({
    super.key,
    required this.category,
    required this.total,
    required this.wanted,
  });

  final Category category;
  final String total;
  final Wanted? wanted;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> with Attempt {
  late final _note = TextEditingController(text: widget.wanted?.note);
  late Level? _level = widget.wanted?.level;
  bool _open = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(Level level) async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeStore(
        context,
        (store) => store.saveWanted(widget.category, level, _note.text.trim()),
      ),
    );
    if (done && mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final wanted = widget.wanted;
    final level = _level;
    return SharingBlock(
      title: widget.category.label,
      standing: wanted?.level.label ?? 'Sin decir',
      facts: [
        if (!_open) wanted?.note,
        widget.total.isEmpty
            ? 'No hay nada en la iglesia'
            : 'Hay ${widget.total}',
      ],
      actions: [
        if (_open) ...[
          ChoiceField<Level>(
            label: 'Cuánto se necesita',
            hint: 'Elige una',
            value: level,
            options: {for (final each in Level.values) each: each.label},
            onChanged: (chosen) => setState(() {
              _level = chosen;
              error = null;
            }),
          ),
          LabeledField(
            label: 'Nota (opcional)',
            controller: _note,
            maxLength: 160,
            maxLines: 3,
          ),
          if (error case final error?) FormError(error),
          FormButtons(
            label: 'Guardar',
            busy: busy,
            onSend: level == null ? null : () => _send(level),
            onClose: () => setState(() => _open = false),
          ),
        ] else
          OutlinedButton(
            onPressed: () => setState(() => _open = true),
            child: const Text('Cambiar'),
          ),
      ],
    );
  }
}
