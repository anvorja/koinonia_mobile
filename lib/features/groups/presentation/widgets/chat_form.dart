import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';

/// The WhatsApp group that the leader made.
class ChatForm extends ConsumerStatefulWidget {
  const ChatForm({super.key, required this.group, required this.onClose});

  final OwnGroup group;
  final VoidCallback onClose;

  @override
  ConsumerState<ChatForm> createState() => _ChatFormState();
}

class _ChatFormState extends ConsumerState<ChatForm> with Attempt {
  late final _link = TextEditingController(text: widget.group.chat);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeGroups(
        container,
        () => repository.linkChat(widget.group.id, _link.text.trim()),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Enlace del grupo de WhatsApp',
        controller: _link,
        maxLength: 300,
        keyboardType: TextInputType.url,
        capitalization: TextCapitalization.none,
        autocorrect: false,
        help: '${WhatsAppGroup.help} Déjalo vacío para quitarlo.',
      ),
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
