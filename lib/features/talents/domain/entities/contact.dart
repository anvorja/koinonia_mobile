enum ContactStatus { pending, accepted, rejected, withdrawn, ended }

/// Someone asked for contact and the other person decides.
class Contact {
  const Contact({
    required this.id,
    required this.sent,
    required this.name,
    required this.talent,
    required this.message,
    required this.status,
    required this.askedAt,
    this.accountId,
    this.answer,
    this.phone,
    this.sharing = false,
    this.done,
    this.otherDone,
  });

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json['id'] as String,
    sent: json['sent'] as bool,
    name: json['displayName'] as String? ?? 'Sin nombre',
    talent: json['talent'] as String,
    message: json['message'] as String,
    status: switch (json['status']) {
      'PENDING' => ContactStatus.pending,
      'ACCEPTED' => ContactStatus.accepted,
      'REJECTED' => ContactStatus.rejected,
      'WITHDRAWN' => ContactStatus.withdrawn,
      _ => ContactStatus.ended,
    },
    askedAt: DateTime.parse(json['createdAt'] as String),
    accountId: json['accountId'] as String?,
    answer: json['answer'] as String?,
    phone: json['phone'] as String?,
    sharing: json['sharing'] == true,
    done: json['done'] as bool?,
    otherDone: json['otherDone'] as bool?,
  );

  final String id;

  /// The one who looks at it asked for it.
  final bool sent;
  final String name;
  final String talent;
  final String message;
  final ContactStatus status;
  final DateTime askedAt;

  /// Null when the other person no longer shows their profile.
  final String? accountId;
  final String? answer;

  /// Only while the other person shares it.
  final String? phone;

  /// The one who looks at it shares their own.
  final bool sharing;

  /// Whether it was done, as each one says. Null when they do not say.
  final bool? done;
  final bool? otherDone;

  bool get hasResult =>
      status == ContactStatus.accepted || status == ContactStatus.ended;

  bool get waitsForMe => !sent && status == ContactStatus.pending;

  String get state => switch (status) {
    ContactStatus.pending =>
      sent ? 'Esperas su respuesta' : 'Espera tu respuesta',
    ContactStatus.accepted => 'En contacto',
    ContactStatus.rejected => sent ? 'No aceptó' : 'No aceptaste',
    ContactStatus.withdrawn =>
      sent ? 'Retiraste la solicitud' : 'Retiró la solicitud',
    ContactStatus.ended => 'Contacto terminado',
  };
}
