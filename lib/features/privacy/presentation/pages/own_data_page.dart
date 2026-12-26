import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/own_data.dart';
import '../../domain/entities/privacy.dart';
import '../providers/privacy_providers.dart';
import '../widgets/ask_about_data_form.dart';
import '../widgets/consent_tile.dart';
import '../widgets/own_record.dart';
import '../widgets/policy_button.dart';
import '../widgets/written_data.dart';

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
    if (data.official case final record?)
      OwnRecord(record: record)
    else ...[
      const SectionTitle('Lo que lleva la iglesia'),
      const Text('La iglesia todavía no ha registrado datos oficiales tuyos.'),
    ],
    const SizedBox(height: 40),
    if (privacy.isGiven(Purpose.personalData))
      WrittenData(saved: data.personal)
    else ...[
      const SectionTitle('Lo que escribes tú'),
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
    const SectionTitle('Pedir un cambio'),
    const Text(
      'Los demás datos oficiales los cambia la iglesia. Te responderá aquí.',
    ),
    const SizedBox(height: 16),
    const AskAboutDataForm(),
    if (data.requests.isNotEmpty) ...[
      const SizedBox(height: 24),
      Panel(
        children: [
          for (final request in data.requests)
            Padding(
              padding: AppTheme.blockPadding,
              child: _Request(request: request),
            ),
        ],
      ),
    ],
  ];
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
