import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/second_factor_notice.dart';
import '../../../auth/presentation/widgets/sign_in_button.dart';
import '../widgets/account_summary.dart';
import '../widgets/appearance_setting.dart';
import '../widgets/invitation_form.dart';
import '../widgets/privacy_links.dart';
import '../widgets/profile_name_form.dart';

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
        if (signedIn) ...[
          Semantics(
            header: true,
            child: Text(
              'Tu nombre',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 16),
          const ProfileNameForm(),
          const SizedBox(height: 40),
        ],
        if (account != null) ...[
          AccountSummary(account: account),
          const SizedBox(height: 40),
          const PrivacyLinks(),
          const SizedBox(height: 40),
          if (account.secondFactorNeeded) ...[
            const SecondFactorNotice(),
            const SizedBox(height: 40),
          ] else if (!account.communityAccess) ...[
            const InvitationForm(),
            const SizedBox(height: 40),
          ],
        ],
        if (signedIn) ...[
          Semantics(
            header: true,
            child: Text('Ayuda', style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 16),
          const Text(
            'Paso a paso, lo que puedes hacer con tu cuenta y tus roles.',
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => context.push('/perfil/manual'),
              child: const Text('Manual de usuario'),
            ),
          ),
          const SizedBox(height: 40),
        ],
        const AppearanceSetting(),
        const SizedBox(height: 40),
        if (visitor) ...[
          const Text('Ingresa para guardar tu nombre y ver lo que es para ti.'),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: SignInButton()),
          const SizedBox(height: 16),
          const Text(SignInButton.codeNotice),
        ],
        // Also when the account could not be read, such as a suspended one.
        if (signedIn || auth.hasError)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              child: const Text('Cerrar sesión'),
            ),
          ),
      ],
    );
  }
}
