import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../../learning/presentation/widgets/report_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';
import 'market_words.dart';

class AdTile extends StatefulWidget {
  const AdTile({
    super.key,
    required this.ad,
    required this.applied,
    required this.mayApply,
    this.watched = false,
  });

  final Ad ad;
  final bool applied;

  /// An adult who lets the church keep their data.
  final bool mayApply;

  /// The reader only looks, and takes down what should not be there.
  final bool watched;

  @override
  State<AdTile> createState() => _AdTileState();
}

class _AdTileState extends State<AdTile> {
  bool _applying = false;

  @override
  Widget build(BuildContext context) {
    final Ad(:details, :owner, :ownerId, :lastDay) = widget.ad;
    return SharingBlock(
      title: details.title,
      standing: widget.applied ? 'Ya te postulaste.' : null,
      facts: [
        ...adFacts(details),
        'Lo publicó $owner.'
            '${details.isJob && lastDay != null ? ' Hasta el '
                      '${formatDate(lastDay)}.' : ''}',
      ],
      actions: [
        if (_applying)
          _Application(
            ad: widget.ad,
            onClose: () {
              if (mounted) setState(() => _applying = false);
            },
          )
        else ...[
          if (details.isJob && widget.mayApply && !widget.applied)
            FilledButton(
              style: goStyle(),
              onPressed: () => setState(() => _applying = true),
              child: Text(
                'Postularme',
                semanticsLabel: 'Postularme a ${details.title}',
              ),
            ),
          ReportButton(accountId: ownerId, name: owner),
          if (widget.watched)
            TextAction(
              removes: true,
              label: 'Quitar',
              field: 'Por qué lo quitas',
              help: 'Lo lee $owner.',
              maxLength: 300,
              send: 'Quitar',
              onSend: (reason) => changeMarket(
                context,
                (market) => market.takeDown(widget.ad.id, reason),
              ),
            ),
        ],
      ],
    );
  }
}

class _Application extends StatefulWidget {
  const _Application({required this.ad, required this.onClose});

  final Ad ad;
  final VoidCallback onClose;

  @override
  State<_Application> createState() => _ApplicationState();
}

class _ApplicationState extends State<_Application> with Attempt {
  final _message = TextEditingController();
  bool _phone = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final done = await attempt(
      () => changeMarket(
        context,
        (market) =>
            market.apply(widget.ad.id, _message.text, sharesPhone: _phone),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          'Solo lo lee ${widget.ad.owner}. Nunca pagues para conseguir un '
          'empleo.',
        ),
      ),
      LabeledField(
        label: 'Tu experiencia',
        controller: _message,
        maxLength: 1000,
        maxLines: 6,
      ),
      CheckField(
        label: 'Compartir mi teléfono',
        help: 'Solo con quien publicó el empleo.',
        value: _phone,
        onChanged: (checked) => setState(() => _phone = checked),
      ),
      FormButtons(
        label: 'Enviar',
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
