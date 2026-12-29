import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../../learning/presentation/widgets/report_button.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart' show goStyle;
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';

class ReceivedList extends ConsumerWidget {
  const ReceivedList({super.key, required this.adId});

  final String adId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(receivedProvider(adId));
    return switch (reading.value) {
      final all? => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final each in all) ...[
            const Divider(height: 28),
            _Received(key: ValueKey((each.id, each.status)), application: each),
          ],
          const Divider(height: 28),
        ],
      ),
      null when reading.hasError && !reading.isLoading => ErrorNotice(
        error: reading.error!,
        onRetry: () => ref.invalidate(receivedProvider(adId)),
      ),
      null => const LoadingNotice(),
    };
  }
}

class _Received extends StatefulWidget {
  const _Received({super.key, required this.application});

  final ReceivedApplication application;

  @override
  State<_Received> createState() => _ReceivedState();
}

class _ReceivedState extends State<_Received> with Attempt {
  final _reply = TextEditingController();
  bool? _chosen;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send(bool chosen) async {
    final reply = _reply.text.trim();
    final done = await attempt(
      () => changeMarket(
        context,
        (market) => market.answer(
          widget.application.id,
          reply.isEmpty ? null : reply,
          chosen: chosen,
        ),
      ),
    );
    if (done && mounted) setState(() => _chosen = null);
  }

  @override
  Widget build(BuildContext context) {
    final ReceivedApplication(
      :name,
      :accountId,
      :message,
      :phone,
      :status,
      :reply,
    ) = widget.application;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(name, style: Theme.of(context).textTheme.titleMedium),
        Text(message),
        if (phone != null) ...[
          Text('Teléfono: $phone'),
          OutsideButton(
            label: 'Llamar',
            link: 'tel:$phone',
            failure: 'No pudimos abrir el teléfono.',
          ),
        ],
        if (status != ApplicationState.sent)
          Text(
            '${status == ApplicationState.chosen ? 'Te interesa.' : 'No sigue en el proceso.'}'
            '${reply == null ? '' : ' Le escribiste: $reply'}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        if (_chosen case final chosen?) ...[
          Text(
            chosen
                ? 'Cuéntale cómo sigue el proceso.'
                : 'Dejas de ver su teléfono, y esto no se puede deshacer.',
          ),
          LabeledField(
            label: 'Mensaje para $name (opcional)',
            controller: _reply,
            maxLength: 300,
            maxLines: 4,
          ),
          FormButtons(
            label: 'Enviar respuesta',
            busy: busy,
            error: error,
            onSend: () => _send(chosen),
            onClose: () => setState(() => _chosen = null),
          ),
        ] else ...[
          if (status == ApplicationState.sent)
            FilledButton(
              style: goStyle(),
              onPressed: () => setState(() => _chosen = true),
              child: Text('Me interesa', semanticsLabel: 'Me interesa $name'),
            ),
          if (status != ApplicationState.declined)
            OutlinedButton(
              onPressed: () => setState(() => _chosen = false),
              child: Text('No seguir', semanticsLabel: 'No seguir con $name'),
            ),
          ReportButton(accountId: accountId, name: name),
        ],
      ],
    );
  }
}
