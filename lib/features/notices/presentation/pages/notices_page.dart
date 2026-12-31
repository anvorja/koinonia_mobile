import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../domain/entities/notice.dart';
import '../providers/notices_providers.dart';
import '../widgets/push_choice.dart';

/// Opening the list reads it. The new ones stay marked until it closes.
class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  final _new = <String>{};
  DateTime? _readUntil;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      inboxProvider,
      (_, inbox) => _read(inbox.value),
      fireImmediately: true,
    );
  }

  Future<void> _read(Inbox? inbox) async {
    if (inbox == null || inbox.unread == 0) return;
    final newest = inbox.notices.first.sentAt;
    if (newest == _readUntil) return;
    _readUntil = newest;
    _new.addAll([
      for (final notice in inbox.notices)
        if (!notice.read) notice.id,
    ]);
    try {
      await ref.read(noticesRepositoryProvider).markRead(newest);
      if (mounted) ref.invalidate(inboxProvider);
    } on Exception {
      // They stay unread, and the next visit tries again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(inboxProvider);
    final signedIn = ref.watch(
      authControllerProvider.select((auth) => auth.value != null),
    );
    return SubPage(
      title: 'Avisos',
      onRefresh: () async {
        ref.invalidate(inboxProvider);
        try {
          await ref.read(inboxProvider.future);
        } on Exception {
          // The list itself explains the failure.
        }
      },
      children: [
        const PushChoice(),
        if (signedIn) ...[
          Panel(
            children: [
              LinkRow(
                icon: Icons.tune,
                title: 'Elegir qué avisos llegan al celular',
                onTap: () => context.go('/inicio/avisos/preferencias'),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        AsyncSection(
          value: inbox.whenData((inbox) => inbox.notices),
          empty: 'No tienes avisos. Aquí verás lo que espera tu respuesta.',
          onRetry: () => ref.invalidate(inboxProvider),
          builder: (notices) => Panel(
            children: [
              for (final notice in notices)
                _NoticeRow(
                  notice,
                  isNew: !notice.read || _new.contains(notice.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow(this.notice, {required this.isNew});

  final Notice notice;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final (icon, path) = switch (notice.kind) {
      'ACCOUNT_VERIFIED' => (Icons.verified_user_outlined, '/inicio'),
      'ACCOUNT_ANSWERED' => (
        Icons.verified_user_outlined,
        '/perfil/verificacion',
      ),
      'DATA_CHANGED' ||
      'DATA_ANSWERED' => (Icons.badge_outlined, '/perfil/datos'),
      'AUTHENTICATOR_REMOVED' => (Icons.shield_outlined, null),
      // It is decided on the web.
      'BACKUP_MADE' || 'BACKUP_DEVICE_ADDED' => (Icons.backup_outlined, null),
      'ERASURE_WAITING' => (Icons.delete_outline, null),
      'VERIFICATION_WAITING' => (
        Icons.how_to_reg_outlined,
        '/perfil/administracion/verificaciones',
      ),
      'URGENT_REPORT' => (
        Icons.shield_outlined,
        '/perfil/administracion/denuncias',
      ),
      'CONTACT_ASKED' ||
      'CONTACT_ANSWERED' => (Icons.handshake_outlined, '/talentos/contactos'),
      'FAMILY_ASKED' ||
      'HOME_INVITED' => (Icons.home_outlined, '/perfil/familia'),
      'PRAYER_WAITING' => (
        Icons.volunteer_activism_outlined,
        '/perfil/administracion/oracion',
      ),
      'PRAYER_ANSWERED' => (
        Icons.volunteer_activism_outlined,
        '/inicio/oracion/mias',
      ),
      'PRAYER_REMINDER' => (
        Icons.volunteer_activism_outlined,
        '/inicio/oracion',
      ),
      'GROUP_WAITING' => (
        Icons.groups_outlined,
        '/perfil/administracion/propuestas',
      ),
      'GROUP_HOST_ASKED' ||
      'GROUP_JOIN_ASKED' ||
      'GROUP_CHANGED' => (Icons.groups_outlined, '/inicio/grupos/mios'),
      'GROUP_NEAR' => (Icons.groups_outlined, '/inicio/grupos'),
      'HOME_CALL' => (Icons.house_outlined, '/inicio/grupos/mi-casa'),
      'HOME_OFFER_WAITING' => (
        Icons.house_outlined,
        '/perfil/administracion/casas',
      ),
      'HOME_OFFER_ANSWERED' => (Icons.house_outlined, '/inicio/grupos/mi-casa'),
      'SERVICE_OFFERED' || 'SERVICE_LEFT' => (
        Icons.volunteer_activism_outlined,
        '/inicio/voluntariado/pedir',
      ),
      'SERVICE_CHANGED' => (
        Icons.volunteer_activism_outlined,
        '/inicio/voluntariado',
      ),
      'CLEARANCE_WAITING' => (
        Icons.verified_user_outlined,
        '/perfil/administracion/autorizaciones',
      ),
      'WELCOME_WAITING' || 'WELCOME_FOLLOW_UP' || 'WELCOME_WITHDRAWN' => (
        Icons.waving_hand_outlined,
        '/perfil/administracion/nuevos',
      ),
      'WELCOME_CHANGED' => (
        Icons.waving_hand_outlined,
        '/inicio/acompanamiento',
      ),
      'CARE_WAITING' || 'CARE_INCIDENT' => (
        Icons.home_outlined,
        '/perfil/administracion/acompanamiento',
      ),
      'CARE_VISIT' ||
      'CARE_CHANGED' => (Icons.home_outlined, '/perfil/acompanamiento'),
      'TRIP_ASKED' ||
      'TRIP_LEFT' ||
      'TRIP_CHANGED' => (Icons.directions_car_outlined, '/inicio/transporte'),
      'SHARING_WAITING' => (
        Icons.card_giftcard_outlined,
        '/perfil/administracion/donaciones',
      ),
      'SHARING_CHANGED' || 'LOAN_ASKED' || 'MEDICINE_WAITING' => (
        Icons.card_giftcard_outlined,
        '/inicio/donaciones',
      ),
      'STORE_WAITING' => (
        Icons.inventory_2_outlined,
        '/inicio/donaciones/inventario',
      ),
      'EMERGENCY' ||
      'EMERGENCY_HELP' ||
      'EMERGENCY_TASK' ||
      'EMERGENCY_CHANGED' => (Icons.emergency_outlined, '/inicio/emergencias'),
      'ASSISTANT_WAITING' => (
        Icons.question_answer_outlined,
        '/perfil/administracion/preguntas',
      ),
      'ASSISTANT_ANSWERED' => (
        Icons.question_answer_outlined,
        '/inicio/asistente',
      ),
      'MARKET_WAITING' => (
        Icons.storefront_outlined,
        '/perfil/administracion/emprendimientos',
      ),
      'MARKET_ANSWERED' ||
      'BUSINESS_ENDING' ||
      'JOB_APPLIED' ||
      'JOB_CHANGED' => (Icons.storefront_outlined, '/inicio/emprendimientos'),
      'LEARNING_WAITING' => (
        Icons.school_outlined,
        '/perfil/administracion/talleres',
      ),
      'LEARNING_ANSWERED' ||
      'WORKSHOP_CHANGED' ||
      'MENTORING_ASKED' ||
      'MENTORING_CHANGED' => (Icons.school_outlined, '/inicio/talleres'),
      'EVENT_CHANGED' => (Icons.event_outlined, '/agenda'),
      'VISIT_ASSIGNED' => (Icons.place_outlined, '/perfil/visitas'),
      _ => (Icons.notifications_outlined, null),
    };
    return ListTile(
      titleAlignment: ListTileTitleAlignment.top,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
        child: Icon(icon, size: 20),
      ),
      title: Row(
        spacing: 8,
        children: [
          Flexible(
            child: Text(notice.title, style: theme.textTheme.titleMedium),
          ),
          if (isNew)
            Semantics(
              label: 'Nuevo',
              child: const CircleAvatar(
                radius: 4,
                backgroundColor: AppTheme.gold,
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notice.text, style: quiet),
          const SizedBox(height: 2),
          Text(
            '${formatDay(notice.sentAt)}, ${formatTime(notice.sentAt)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: path == null
          ? null
          : () {
              // What it announces is newer than what the page may still have.
              if (path == '/perfil/datos') {
                ProviderScope.containerOf(
                  context,
                  listen: false,
                ).invalidate(ownDataProvider);
              }
              context.go(path);
            },
    );
  }
}
