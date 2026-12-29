import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../privacy/presentation/widgets/facts.dart';
import '../../../privacy/presentation/widgets/record_rows.dart';
import '../../domain/entities/office_record.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

class OfficeRecordPage extends StatelessWidget {
  const OfficeRecordPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Ficha',
    allowed: (account) => account.verifiesPeople,
    builder: (_) => _Record(id: id),
  );
}

class _Record extends ConsumerWidget {
  const _Record({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(personFileProvider(id));
    return SubPage(
      title: file.value?.name ?? 'Ficha',
      description: 'Queda registro de quién consulta esta ficha.',
      children: switch (file) {
        AsyncValue(:final value?) => _sections(value),
        AsyncValue(:final error?, isLoading: false) => [
          ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(personFileProvider),
          ),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }

  List<Widget> _sections(PersonFile file) {
    final official = file.official;
    final written = [
      for (final (name, value) in [
        ('Teléfono', file.written.phone),
        ('Barrio', file.written.neighborhood),
        ('Dirección', file.written.address),
        (
          'Fecha de nacimiento',
          switch (file.written.birthDate) {
            null => null,
            final day => formatDate(day),
          },
        ),
      ])
        if (value != null && value.isNotEmpty) (name, value),
    ];
    return [
      Text(
        file.code == null ? 'Todavía no tiene cuenta.' : 'Código ${file.code}',
      ),
      const SizedBox(height: 24),
      const SectionTitle('Datos oficiales'),
      if (official == null)
        const Text('Todavía no hay datos registrados.')
      else
        _Block(rows: recordRows(official)),
      const SizedBox(height: 28),
      const SectionTitle('Lo que escribió la persona'),
      if (written.isEmpty)
        const Text('No ha compartido datos con la iglesia.')
      else ...[
        Text(
          file.mayContact ?? false
              ? 'Autoriza que la iglesia la contacte.'
              : 'No ha autorizado que la iglesia la contacte.',
        ),
        const SizedBox(height: 12),
        _Block(rows: written),
        const SizedBox(height: 12),
        const Text('Nadie ha verificado estos datos.'),
      ],
    ];
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Panel(
    children: [
      Padding(
        padding: AppTheme.blockPadding,
        child: Facts(rows: rows),
      ),
    ],
  );
}
