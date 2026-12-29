import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/ask_to_keep.dart';
import '../../domain/entities/newcomer.dart';
import '../providers/newcomers_providers.dart';
import '../widgets/ask_company.dart';

/// For who is new in the church. It does not need a verified account.
class CompanyPage extends ConsumerWidget {
  const CompanyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    return SubPage(
      title: 'Te acompañamos',
      description:
          'Si eres nuevo en la iglesia o vienes por primera vez, alguien del '
          'equipo de bienvenida puede acompañarte. Es voluntario y lo dejas '
          'cuando quieras.',
      onRefresh: account == null
          ? null
          : () async => ref.invalidate(companyProvider),
      children: [
        if (account == null) ...[
          const Text(
            'Para pedirlo necesitas una cuenta. Si prefieres no crearla, '
            'búscanos en la entrada de la iglesia.',
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signIn(),
              child: const Text('Ingresar o crear mi cuenta'),
            ),
          ),
        ] else
          const _Own(),
      ],
    );
  }
}

class _Own extends ConsumerWidget {
  const _Own();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final own = ref.watch(ownDataProvider);
    final privacy = ref.watch(privacyProvider);
    final (data, choices) = (own.value, privacy.value);
    if (!company.hasValue || data == null || choices == null) {
      final error = company.error ?? own.error ?? privacy.error;
      final loading = company.isLoading || own.isLoading || privacy.isLoading;
      return error != null && !loading
          ? ErrorNotice(
              error: error,
              onRetry: () => ref
                ..invalidate(companyProvider)
                ..invalidate(ownDataProvider)
                ..invalidate(privacyProvider),
            )
          : const LoadingNotice();
    }
    if (company.value case final asked?) return _Asked(company: asked);
    return choices.isGiven(Purpose.personalData)
        ? AskCompany(phone: data.personal?.phone)
        : AskToKeep(
            why: 'Para contactarte, primero danos permiso.',
            privacy: choices,
          );
  }
}

class _Asked extends StatefulWidget {
  const _Asked({required this.company});

  final Company company;

  @override
  State<_Asked> createState() => _AskedState();
}

class _AskedState extends State<_Asked> {
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    if (_changing) {
      return AskCompany(
        company: company,
        onClose: () => setState(() => _changing = false),
      );
    }
    final reach = company.reach;
    return Panel(
      children: [
        Padding(
          padding: AppTheme.blockPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                company.waiting
                    ? 'Ya recibimos tu solicitud'
                    : 'Te acompaña ${company.companion ?? 'alguien del equipo'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (company.waiting)
                const Text(
                  'Te avisamos cuando alguien del equipo pueda acompañarte.',
                ),
              if (company.nextStep case final step?)
                Text('Próximo paso: $step'),
              Text(
                'Cómo te contactamos: ${reach.channel.label}'
                '${reach.phone == null ? '' : ', ${reach.phone}'}',
              ),
              if (reach.interests.isNotEmpty)
                Text('Te interesa: ${reach.wishes}'),
              if (company.message case final message?)
                Text('Tu mensaje: $message'),
              OutlinedButton(
                onPressed: () => setState(() => _changing = true),
                child: const Text('Cambiar lo que pedí'),
              ),
              ConfirmButton(
                removes: true,
                label: 'Ya no lo necesito',
                message:
                    'Borramos tu solicitud. Puedes volver a pedir que te '
                    'acompañen cuando quieras.',
                confirmLabel: 'Sí, borrarla',
                onConfirm: () =>
                    changeNewcomers(context, (newcomers) => newcomers.leave()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
