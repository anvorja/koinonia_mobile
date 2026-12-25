import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';

void main() {
  Map<String, dynamic> json(List<Map<String, String>>? responsibilities) => {
    'displayName': 'Paola',
    'code': '00000005',
    'communityAccess': true,
    'roles': ['WELCOME_TEAM', 'GROUP_LEADER'],
    'responsibilities': ?responsibilities,
  };

  test('a role that leads something says what', () {
    final account = Account.fromJson(
      json([
        {'role': 'GROUP_LEADER', 'scopeId': '1', 'scopeName': 'Grupo Norte'},
        {'role': 'GROUP_LEADER', 'scopeId': '2', 'scopeName': 'Grupo Centro'},
        {'role': 'FUTURE_ROLE', 'scopeId': '3', 'scopeName': 'Otro'},
      ]),
    );
    expect(account.roleNames, [
      'Equipo de bienvenida',
      'Líder de grupo: Grupo Norte',
      'Líder de grupo: Grupo Centro',
    ]);
  });

  test('an older server still shows the roles', () {
    expect(Account.fromJson(json(null)).roleNames, [
      'Equipo de bienvenida, Líder de grupo',
    ]);
  });
}
