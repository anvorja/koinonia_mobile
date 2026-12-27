import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';
import 'home_fields.dart';

/// Another home for the group.
class MoveForm extends ConsumerStatefulWidget {
  const MoveForm({super.key, required this.group, required this.onClose});

  final OwnGroup group;
  final VoidCallback onClose;

  @override
  ConsumerState<MoveForm> createState() => _MoveFormState();
}

class _MoveFormState extends ConsumerState<MoveForm> with Attempt {
  final _home = HomeChoice();

  @override
  void dispose() {
    _home.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_home.problem case final problem?) {
      setState(() => error = problem);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeGroups(
        container,
        () => repository.move(widget.group, _home.home),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.group.hostAgreed)
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text('La dirección anterior se borra en este momento.'),
        ),
      HomeFields(_home),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Guardar',
        busy: busy,
        onSend: _send,
        onBack: widget.onClose,
      ),
    ],
  );
}
