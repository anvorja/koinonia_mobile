import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../privacy/presentation/widgets/facts.dart';
import '../../../verification/domain/entities/declaration.dart';
import '../../domain/entities/office_declaration.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/answer_declaration.dart';
import '../widgets/office_gate.dart';

/// Without pulling to refresh: each reading is recorded.
class OfficeDeclarationPage extends StatelessWidget {
  const OfficeDeclarationPage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Verificación',
    allowed: OfficeWork.verifications.isFor,
    builder: (_) => _Found(accountId: accountId),
  );
}

class _Found extends ConsumerWidget {
  const _Found({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final found = ref.watch(officeDeclarationProvider(accountId));
    final review = found.value;
    if (review == null) {
      return SubPage(
        title: 'Verificación',
        children: [
          if (found.hasError && !found.isLoading)
            ErrorNotice(
              error: found.error!,
              onRetry: () =>
                  ref.invalidate(officeDeclarationProvider(accountId)),
            )
          else
            const LoadingNotice(),
        ],
      );
    }
    return SubPage(
      title: review.declared.legalName,
      description:
          'Código ${review.code}. Envió sus datos el '
          '${formatDate(review.sentOn)}.',
      children: [
        if (review.withdrawn) ...[
          const _Withdrawn(),
          const SizedBox(height: 28),
        ],
        const SectionTitle('Lo que declaró'),
        Panel(
          children: [
            Padding(
              padding: AppTheme.blockPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Facts(rows: _declared(review.declared)),
                  Text(
                    'Nadie ha verificado estos datos.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        if (review.self)
          const Text('Es tu propia solicitud: la debe responder otra persona.')
        else
          AnswerDeclaration(review: review),
      ],
    );
  }
}

class _Withdrawn extends StatelessWidget {
  const _Withdrawn();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: AppTheme.panelShape,
    ),
    child: const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'La iglesia ya le retiró la verificación a esta cuenta. Revisa por qué '
        'antes de aceptar.',
      ),
    ),
  );
}

/// It always reads as something that someone said.
List<(String, String)> _declared(Declaration said) => [
  ('Nombre completo', said.legalName),
  if (said.birthDate case final day?) ('Fecha de nacimiento', formatDate(day)),
  ('Relación con la iglesia', Membership.declaredAs(said.relation).label),
  if (said.attendingSince case final day?) ('Asiste desde', formatDate(day)),
  (
    'Se bautizó',
    switch (said.baptism) {
      DeclaredBaptism.unsaid => 'No lo dijo',
      DeclaredBaptism.yes => 'Dice que sí',
      DeclaredBaptism.no => 'Dice que no',
    },
  ),
  if (said.phone case final phone? when phone.isNotEmpty) ('Teléfono', phone),
  if (said.reference case final who? when who.isNotEmpty)
    ('Quién le conoce', who),
];
