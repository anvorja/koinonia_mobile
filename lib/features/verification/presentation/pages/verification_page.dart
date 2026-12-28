import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/sign_in_button.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/consent_tile.dart';
import '../../../privacy/presentation/widgets/policy_button.dart';
import '../../domain/entities/declaration.dart';
import '../providers/declaration_providers.dart';
import '../widgets/declaration_form.dart';
import '../widgets/sent_notice.dart';

class VerificationPage extends ConsumerWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return SubPage(
      title: 'Verificar tu cuenta',
      description:
          'Cuéntanos quién eres. La oficina de la iglesia lo confirma y te '
          'abre la comunidad.',
      children: [
        if (auth.value case final account?)
          if (account.communityAccess)
            const Text('Tu cuenta ya está verificada.')
          else
            const _Declare()
        else if (auth.hasError && !auth.isLoading)
          ErrorNotice(
            error: auth.error!,
            onRetry: () => ref.invalidate(authControllerProvider),
          )
        else if (auth.isLoading)
          const LoadingNotice()
        else
          const Align(alignment: Alignment.centerLeft, child: SignInButton()),
      ],
    );
  }
}

class _Declare extends ConsumerStatefulWidget {
  const _Declare();

  @override
  ConsumerState<_Declare> createState() => _DeclareState();
}

// Kept alive with the form that it contains.
class _DeclareState extends ConsumerState<_Declare>
    with AutomaticKeepAliveClientMixin {
  bool _editing = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final own = ref.watch(ownDeclarationProvider);
    final privacy = ref.watch(privacyProvider);
    final choices = privacy.value;
    if (!own.hasValue || choices == null) {
      final error = own.error ?? privacy.error;
      return error == null || own.isLoading || privacy.isLoading
          ? const LoadingNotice()
          : ErrorNotice(
              error: error,
              onRetry: () => ref
                ..invalidate(ownDeclarationProvider)
                ..invalidate(privacyProvider),
            );
    }
    final sent = own.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!choices.isGiven(Purpose.personalData))
          ..._permission(choices)
        else if (sent != null && !sent.rejected && !_editing)
          SentNotice(sent: sent, onEdit: () => setState(() => _editing = true))
        else ...[
          if (sent != null && sent.rejected) _Rejected(sent: sent),
          DeclarationForm(
            sent: sent?.content,
            onSent: () => setState(() => _editing = false),
            onCancel: _editing ? () => setState(() => _editing = false) : null,
          ),
        ],
      ],
    );
  }

  List<Widget> _permission(Privacy privacy) => [
    const Text(
      'Para recibir tus datos, primero necesitamos tu permiso. Si prefieres no '
      'enviarlos por aquí, acércate a la oficina de la iglesia.',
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
  ];
}

class _Rejected extends StatelessWidget {
  const _Rejected({required this.sent});

  final SentDeclaration sent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Todavía no pudimos confirmar tu cuenta',
              style: theme.textTheme.titleLarge,
            ),
          ),
          if (sent.answer case final answer?) Text(answer),
          const Text('Corrige lo que haga falta y envíalo de nuevo.'),
        ],
      ),
    );
  }
}
