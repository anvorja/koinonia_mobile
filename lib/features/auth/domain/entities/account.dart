class Account {
  const Account({required this.displayName, required this.communityAccess});

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    displayName: json['displayName'] as String?,
    communityAccess: json['communityAccess'] as bool,
  );

  final String? displayName;

  /// Decided by the server; here it only chooses what to show.
  final bool communityAccess;
}
