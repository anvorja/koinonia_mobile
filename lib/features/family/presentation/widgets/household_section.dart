import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/family.dart';
import '../providers/family_providers.dart';
import 'family_section.dart';
import 'form_actions.dart';
import 'yes_or_no.dart';

class HouseholdSection extends StatelessWidget {
  const HouseholdSection({super.key, required this.family});

  final Family family;

  @override
  Widget build(BuildContext context) {
    final home = family.home;
    return FamilySection(
      title: home?.name ?? 'Tu hogar',
      text:
          'Quiénes viven juntos, sean familia o no. No guardamos la dirección.',
      addLabel: !family.ready
          ? null
          : home == null
          ? 'Crear un hogar'
          : 'Invitar a un adulto',
      form: (close) => _HomeForm(inviting: home != null, onClose: close),
      children: [
        FamilyPanel(
          children: [
            for (final each in family.invitations)
              _InvitationTile(
                key: ValueKey(each.id),
                invitation: each,
                housed: home != null,
              ),
          ],
        ),
        if (home != null) ...[
          FamilyPanel(
            children: [
              for (final each in home.residents)
                _ResidentTile(
                  key: ValueKey(each.id),
                  resident: each,
                  last: home.hasOneAdult,
                ),
            ],
          ),
          if (family.ready)
            for (final minor in family.awayFromHome)
              _BringMinor(key: ValueKey(minor.id), minor: minor),
        ],
      ],
    );
  }
}

class _InvitationTile extends StatelessWidget {
  const _InvitationTile({
    super.key,
    required this.invitation,
    required this.housed,
  });

  final HomeInvitation invitation;

  /// Already lives in another home.
  final bool housed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppTheme.blockPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          '${invitation.by} te invita a «${invitation.home}»',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (housed)
          const Text('Para entrar, sal primero del hogar en el que estás.'),
        YesOrNo(
          yes: 'Entrar',
          about: invitation.home,
          onAnswer: (accepted) => changeFamily(
            context,
            (family) =>
                family.answerInvitation(invitation.id, accepted: accepted),
          ),
        ),
      ],
    ),
  );
}

class _ResidentTile extends StatelessWidget {
  const _ResidentTile({super.key, required this.resident, required this.last});

  final Resident resident;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Resident(:id, :name, :minor, :active, :self) = resident;
    final (label, message, confirm) = switch ((self, active)) {
      (true, _) => (
        'Salir del hogar',
        last
            ? 'Eres el último adulto. El hogar se borrará.'
            : 'También saldrán los menores que agregaste. Para volver, alguien '
                  'del hogar debe invitarte.',
        'Sí, salir',
      ),
      (_, true) => (
        'Quitar',
        '$name dejará de aparecer en este hogar.',
        'Sí, quitar',
      ),
      _ => (
        'Cancelar',
        '$name ya no podrá usar la invitación.',
        'Sí, cancelar',
      ),
    };
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(self ? '$name (tú)' : name, style: theme.textTheme.titleMedium),
          if (minor || !active)
            Text(
              minor ? 'Menor de edad' : 'Invitación enviada',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (resident.removable)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ConfirmButton(
                removes: true,
                label: label,
                message: message,
                confirmLabel: confirm,
                onConfirm: () => changeFamily(
                  context,
                  (family) => family.removeFromHome(id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BringMinor extends StatefulWidget {
  const _BringMinor({super.key, required this.minor});

  final Minor minor;

  @override
  State<_BringMinor> createState() => _BringMinorState();
}

class _BringMinorState extends State<_BringMinor> with Attempt {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        OutlinedButton(
          onPressed: busy
              ? null
              : () => attempt(
                  () => changeFamily(
                    context,
                    (family) => family.bring(widget.minor.id),
                  ),
                ),
          child: Text('Agregar a ${widget.minor.legalName}'),
        ),
        if (error case final error?) FormError(error),
      ],
    ),
  );
}

/// Names a new home, or invites someone to the one there is.
class _HomeForm extends StatefulWidget {
  const _HomeForm({required this.inviting, required this.onClose});

  final bool inviting;
  final VoidCallback onClose;

  @override
  State<_HomeForm> createState() => _HomeFormState();
}

class _HomeFormState extends State<_HomeForm> with Attempt {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(
        () => error = widget.inviting
            ? 'Escribe el código.'
            : 'Escribe un nombre para el hogar.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeFamily(
        context,
        (family) =>
            widget.inviting ? family.invite(text) : family.openHome(text),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: widget.inviting ? 'Código de su cuenta' : 'Nombre del hogar',
        controller: _text,
        maxLength: widget.inviting ? 20 : 60,
        capitalization: widget.inviting
            ? TextCapitalization.characters
            : TextCapitalization.sentences,
        help: widget.inviting
            ? 'Está en su perfil. Entrará solo si acepta.'
            : 'Por ejemplo: Casa de los Pérez. No escribas la dirección.',
      ),
      FormActions(
        label: widget.inviting ? 'Invitar' : 'Crear',
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
