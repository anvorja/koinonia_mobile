import '../../../volunteers/domain/entities/volunteering.dart';

/// Someone offered themselves for a delicate task.
class WaitingClearance {
  const WaitingClearance({
    required this.name,
    required this.code,
    required this.risk,
    required this.service,
    required this.ministry,
    required this.own,
  });

  factory WaitingClearance.fromJson(Map<String, dynamic> json) =>
      WaitingClearance(
        name: json['name'] as String? ?? 'Sin nombre',
        code: json['code'] as String,
        risk: Risk.of(json['risk']),
        service: json['service'] as String,
        ministry: json['ministry'] as String,
        own: json['own'] == true,
      );

  final String name;
  final String code;
  final Risk risk;
  final String service;
  final String ministry;

  /// It is the reader: another pastor decides.
  final bool own;
}

class Clearance {
  const Clearance({
    required this.accountId,
    required this.name,
    required this.code,
    required this.risk,
    required this.basis,
    required this.until,
    required this.current,
    this.by,
  });

  factory Clearance.fromJson(Map<String, dynamic> json) => Clearance(
    accountId: json['accountId'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    risk: Risk.of(json['risk']),
    basis: json['basis'] as String,
    until: DateTime.parse(json['until'] as String),
    current: json['current'] == true,
    by: json['by'] as String?,
  );

  final String accountId;
  final String name;
  final String code;
  final Risk risk;

  /// What was checked.
  final String basis;
  final DateTime until;
  final bool current;

  /// Who gave it, while that account exists.
  final String? by;
}

class ClearanceDesk {
  const ClearanceDesk({required this.waiting, required this.cleared});

  factory ClearanceDesk.fromJson(Map<String, dynamic> json) => ClearanceDesk(
    waiting: [
      for (final item in json['waiting'] as List<dynamic>)
        WaitingClearance.fromJson(item as Map<String, dynamic>),
    ],
    cleared: [
      for (final item in json['cleared'] as List<dynamic>)
        Clearance.fromJson(item as Map<String, dynamic>),
    ],
  );

  final List<WaitingClearance> waiting;
  final List<Clearance> cleared;
}
