import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_record.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

class OfficeRecordsPage extends StatelessWidget {
  const OfficeRecordsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Fichas',
    allowed: (account) => account.verifiesPeople,
    builder: (_) => const _Search(),
  );
}

class _Search extends ConsumerStatefulWidget {
  const _Search();

  @override
  ConsumerState<_Search> createState() => _SearchState();
}

class _SearchState extends ConsumerState<_Search> {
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
  Widget build(BuildContext context) => SubPage(
    title: 'Fichas',
    description: 'Para consultar. Se registran, corrigen y exportan en la web.',
    children: [
      LabeledField(
        label: 'Buscar por nombre',
        controller: _text,
        maxLength: 60,
        autocorrect: false,
        onSubmitted: (_) => _search(),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(onPressed: _search, child: const Text('Buscar')),
      ),
      const SizedBox(height: 28),
      // The whole list never comes to the phone.
      if (_sought.isNotEmpty) _found(),
    ],
  );

  Widget _found() {
    final found = ref.watch(officeRecordsProvider(_sought));
    final (:total, :shown) = switch (found.value) {
      null => (total: 0, shown: 0),
      final value => (total: value.total, shown: value.items.length),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        AsyncSection<ListedRecord>(
          value: found.whenData((value) => value.items),
          empty: 'Nadie tiene ese nombre en las fichas.',
          onRetry: () => ref.invalidate(officeRecordsProvider),
          builder: (records) => Panel(
            children: [
              for (final record in records)
                LinkRow(
                  icon: Icons.person_outlined,
                  title: record.legalName,
                  text: [
                    record.hasAccount ? 'Con cuenta' : 'Sin cuenta',
                    if (record.campus case final campus?) 'sede $campus',
                    for (final role in record.roles) role.label,
                  ].join(', '),
                  onTap: () =>
                      context.go('/perfil/administracion/fichas/${record.id}'),
                ),
            ],
          ),
        ),
        if (total > shown)
          Text(
            'Hay $total personas y aquí ves $shown. Escribe el nombre más '
            'completo.',
          ),
      ],
    );
  }
}
