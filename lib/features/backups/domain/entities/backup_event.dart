/// What was done with the copies of the data, and from where. The copies are
/// only downloaded on a computer; here they are only watched.
class BackupEvent {
  const BackupEvent({
    required this.id,
    required this.title,
    required this.at,
    required this.facts,
  });

  factory BackupEvent.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String;
    final copy = json['copy'] as Map<String, dynamic>?;
    return BackupEvent(
      id: json['id'] as String,
      title: switch (kind) {
        'COPY_MADE' when copy?['delivered'] != true =>
          'Copia que no se descargó completa',
        'COPY_MADE' => 'Copia de los datos',
        'PERMITTED' => 'Copia permitida',
        'REFUSED' => 'Confirmación que no se pudo comprobar',
        'DEVICE_ADDED' => 'Equipo agregado',
        'DEVICE_REMOVED' => 'Equipo quitado',
        _ => 'Movimiento',
      },
      at: DateTime.parse(json['at'] as String),
      facts: [
        if (json['by'] case final String by) 'Quién: $by (${json['code']})',
        if (json['device'] case final String device)
          '${kind.startsWith('DEVICE') ? 'Equipo' : 'Confirmó con'}: $device',
        'Desde: ${json['browser']}, ${json['system']}',
        'Dirección IP: ${json['address']}',
        if (copy != null) ...[
          'Archivo: ${copy['name']}',
          'Huella digital: ${copy['digest']}',
        ],
      ],
    );
  }

  final String id;
  final String title;
  final DateTime at;
  final List<String> facts;
}
