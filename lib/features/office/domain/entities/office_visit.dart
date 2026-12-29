/// Someone who waits for a visit. Without the address: opening it leaves a
/// trace, so it is asked for apart.
class OfficeVisit {
  const OfficeVisit({
    required this.id,
    required this.name,
    required this.assigned,
    required this.askedAt,
    required this.version,
    this.visitor,
  });

  factory OfficeVisit.fromJson(Map<String, dynamic> json) => OfficeVisit(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    assigned: json['status'] == 'ASSIGNED',
    visitor: json['visitor'] as String?,
    askedAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
  );

  final String id;
  final String name;
  final bool assigned;

  /// Who goes.
  final String? visitor;
  final DateTime askedAt;
  final int version;
}
