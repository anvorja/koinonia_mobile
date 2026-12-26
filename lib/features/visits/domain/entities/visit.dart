/// The visit that the person asked for and is still open.
class OwnVisit {
  const OwnVisit({required this.assigned, this.visitor});

  /// Null when there is none open.
  static OwnVisit? fromJson(Map<String, dynamic> json) =>
      switch (json['visit']) {
        final Map<String, dynamic> visit => OwnVisit(
          assigned: visit['status'] == 'ASSIGNED',
          visitor: visit['visitor'] as String?,
        ),
        _ => null,
      };

  final bool assigned;
  final String? visitor;
}

/// Someone who waits for the visit of this person. Without the address:
/// opening it leaves a trace, so it is asked for apart.
class AssignedVisit {
  const AssignedVisit({
    required this.id,
    required this.name,
    required this.askedAt,
  });

  factory AssignedVisit.fromJson(Map<String, dynamic> json) => AssignedVisit(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    askedAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String name;
  final DateTime askedAt;
}

class HomeAddress {
  const HomeAddress({this.address, this.phone});

  factory HomeAddress.fromJson(Map<String, dynamic> json) => HomeAddress(
    address: json['address'] as String?,
    phone: json['phone'] as String?,
  );

  final String? address;

  /// Null when the person does not let the church call them.
  final String? phone;
}
