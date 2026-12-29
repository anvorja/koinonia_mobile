import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';
import 'ad_form.dart';
import 'market_words.dart';
import 'received_list.dart';

class OwnAdTile extends StatefulWidget {
  const OwnAdTile({super.key, required this.ad});

  final OwnAd ad;

  @override
  State<OwnAdTile> createState() => _OwnAdTileState();
}

class _OwnAdTileState extends State<OwnAdTile> {
  bool _editing = false;
  bool _reading = false;

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final OwnAd(:details, :applications) = ad;
    if (_editing) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: AdForm(
          ad: ad,
          onClose: () {
            if (mounted) setState(() => _editing = false);
          },
        ),
      );
    }
    return SharingBlock(
      title: details.title,
      standing: sayOwnState(ad),
      facts: [
        ...adFacts(details),
        if (applications > 0) countApplications(applications),
      ],
      actions: [
        if (ad.mayConfirm)
          ActionButton(
            label: 'Sigue vigente',
            style: goStyle(),
            onPressed: () =>
                changeMarket(context, (market) => market.confirm(ad)),
          ),
        if (applications > 0)
          OutlinedButton(
            onPressed: () => setState(() => _reading = !_reading),
            child: Text(
              _reading ? 'Ocultar postulaciones' : 'Ver postulaciones',
            ),
          ),
        if (_reading) ReceivedList(adId: ad.id),
        if (ad.mayEdit)
          OutlinedButton(
            onPressed: () => setState(() => _editing = true),
            child: const Text('Corregir'),
          ),
        if (ad.status != AdState.closed)
          ConfirmButton(
            removes: true,
            label: 'Cerrar',
            message: details.isJob
                ? 'Deja de mostrarse y avisamos a quienes se postularon. A los '
                      '30 días borramos sus postulaciones.'
                : 'Deja de mostrarse. Para volver a publicarlo, tendrás que '
                      'enviarlo otra vez.',
            confirmLabel: 'Sí, cerrarlo',
            onConfirm: () =>
                changeMarket(context, (market) => market.close(ad)),
          ),
      ],
    );
  }
}
