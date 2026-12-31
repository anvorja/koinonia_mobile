import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/second_factor_notice.dart';
import '../../../auth/presentation/widgets/sign_in_button.dart';
import '../widgets/account_error.dart';
import '../widgets/account_summary.dart';
import '../widgets/appearance_setting.dart';
import '../widgets/change_password.dart';
import '../widgets/delete_account.dart';
import '../widgets/invitation_form.dart';
import '../widgets/privacy_links.dart';
import '../widgets/own_name.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final account = auth.value;
    final signedIn = account != null;
    final visitor = auth.hasValue && !signedIn;
    return PageBody(
      title: 'Perfil',
      children: [
        if (account != null) ...[
          OwnName(account: account),
          const SizedBox(height: 12),
          AccountSummary(account: account),
          const SizedBox(height: 28),
          PrivacyLinks(technical: account.technical),
          const SizedBox(height: 28),
          if (account.secondFactorNeeded) ...[
            const SecondFactorNotice(),
            const SizedBox(height: 28),
          ] else if (!account.communityAccess && !account.technical) ...[
            const InvitationForm(),
            const SizedBox(height: 28),
          ],
        ],
        if (signedIn) ...[
          Panel(
            children: [
              if (account.opensOffice)
                LinkRow(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Administración',
                  text: 'Lo que espera una respuesta de la iglesia',
                  onTap: () => context.push('/perfil/administracion'),
                ),
              const ChangePassword(),
              LinkRow(
                icon: Icons.help_outline,
                title: 'Manual de usuario',
                text: 'Paso a paso, lo que puedes hacer',
                onTap: () => context.push('/perfil/manual'),
              ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        if (auth.hasError && !auth.isLoading) ...[
          AccountError(auth.error!),
          const SizedBox(height: 28),
        ],
        const AppearanceSetting(),
        const SizedBox(height: 28),
        if (visitor) ...[
          const Text('Ingresa para guardar tu nombre y ver lo que es para ti.'),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: SignInButton()),
          const SizedBox(height: 16),
          const Text(SignInButton.codeNotice),
        ],
        // Also when the account could not be read, such as a suspended one.
        if (signedIn || auth.hasError)
          Panel(
            children: [
              LinkRow(
                icon: Icons.logout,
                title: 'Cerrar sesión',
                onTap: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          ),
        if (account != null && !account.technical) ...[
          const SizedBox(height: 28),
          const DeleteAccount(),
        ],
      ],
    );
  }
}
