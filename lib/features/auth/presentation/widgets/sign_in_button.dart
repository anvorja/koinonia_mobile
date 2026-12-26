import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../controllers/auth_controller.dart';

class SignInButton extends ConsumerStatefulWidget {
  const SignInButton({super.key, this.style, this.secondFactor = false});

  /// The page that asks for the code belongs to the identity provider and does
  /// not say when it sends another one.
  static const codeNotice =
      'Al crear tu cuenta te llega un código por correo. Si pides otro, espera '
      'un minuto y usa el último.';

  final ButtonStyle? style;
  final bool secondFactor;

  @override
  ConsumerState<SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends ConsumerState<SignInButton> {
  bool _busy = false;

  Future<void> _signIn() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(secondFactor: widget.secondFactor);
    } on AppFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    style: widget.style,
    onPressed: _busy ? null : _signIn,
    child: Text(widget.secondFactor ? 'Confirmar con un código' : 'Ingresar'),
  );
}
