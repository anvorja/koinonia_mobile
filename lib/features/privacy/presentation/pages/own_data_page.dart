import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/own_data.dart';
import '../../domain/entities/privacy.dart';
import '../providers/privacy_providers.dart';
import '../widgets/ask_about_data_form.dart';
import '../widgets/consent_tile.dart';
import '../widgets/personal_data_form.dart';
import '../widgets/policy_button.dart';

class OwnDataPage extends ConsumerWidget {
  const OwnDataPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(ownDataProvider);
    final privacy = ref.watch(privacyProvider);
    final error = own.error ?? privacy.error;
    return SubPage(
      title: 'Tus datos',
      description: 'Todo lo que la iglesia tiene de ti en la aplicación.',
      children: [
        if ((own.value, privacy.value) case (final data?, final choices?))
          ..._content(data, choices)
        else if (error != null && !own.isLoading && !privacy.isLoading)
          ErrorNotice(
            error: error,
            onRetry: () => ref
              ..invalidate(ownDataProvider)
              ..invalidate(privacyProvider),
          )
        else
          const LoadingNotice(),
      ],
    );
  }

  List<Widget> _content(OwnData data, Privacy privacy) => [
    const SectionTitle('Lo que escribes tú'),
    if (privacy.isGiven(Purpose.personalData))
      PersonalDataForm(saved: data.personal)
    else ...[
      const Text(
        'Es opcional. Para guardar tu teléfono, tu barrio o una presentación, '
        'primero danos permiso.',
      ),
      const SizedBox(height: 16),
      Panel(
        children: [
          for (final choice in privacy.choices)
            if (choice.purpose == Purpose.personalData)
              ConsentTile(privacy: privacy, choice: choice),
        ],
      ),
      const SizedBox(height: 16),
      const PolicyButton(),
    ],
    const SizedBox(height: 40),
    const SectionTitle('Lo que lleva la iglesia'),
    if (data.official case final record?)
      _Record(record: record)
    else
      const Text('La iglesia todavía no ha registrado datos oficiales tuyos.'),
    const SizedBox(height: 40),
    const SectionTitle('Pedir un cambio'),
    const Text(
      'Los datos oficiales los cambia la iglesia. Te responderá aquí.',
    ),
    const SizedBox(height: 16),
    const AskAboutDataForm(),
    if (data.requests.isNotEmpty) ...[
      const SizedBox(height: 24),
      Panel(
        children: [
          for (final request in data.requests)
            Padding(
              padding: const EdgeInsets.all(20),
              child: _Request(request: request),
            ),
        ],
      ),
    ],
  ];
}

class _Record extends StatelessWidget {
  const _Record({required this.record});

  final OfficialRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = [
      ('Fecha de nacimiento', record.birthDate),
      ('Asiste desde', record.attendingSince),
      ('Miembro desde', record.memberSince),
      ('Bautismo', record.baptizedOn),
    ];
    final rows = [
      ('Nombre completo', record.legalName),
      ('Relación con la iglesia', record.membership),
      for (final (name, day) in dates)
        if (day != null) (name, formatDate(day)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, value) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(value, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Request extends StatelessWidget {
  const _Request({required this.request});

  final DataRequest request;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(
        '${request.title}: ${request.state}',
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      Text(request.message),
      if (request.answer case final answer?) Text('Respuesta: $answer'),
    ],
  );
}
