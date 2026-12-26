import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/own_data.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/privacy.dart';

void main() {
  test('a permission this version does not know is ignored', () {
    final privacy = Privacy.fromJson({
      'policyVersion': 2,
      'choices': [
        {
          'purpose': 'PERSONAL_DATA',
          'audience': 'CHURCH_OFFICE',
          'requires': null,
          'status': 'RENEWAL_NEEDED',
        },
        {
          'purpose': 'COMMUNITY_PROFILE',
          'audience': 'COMMUNITY',
          'requires': 'PERSONAL_DATA',
          'status': 'NOT_GIVEN',
        },
        {'purpose': 'FUTURE', 'audience': 'COMMUNITY', 'status': 'GIVEN'},
      ],
    });
    expect(privacy.choices, hasLength(2));
    expect(privacy.isGiven(Purpose.personalData), isFalse);
    expect(privacy.missingFor(privacy.choices.last), Purpose.personalData);
  });

  test('the preview has only what the server sent', () {
    final data = OwnData.fromJson({
      'personal': null,
      'official': {
        'legalName': 'Ana Prueba',
        'membership': 'MEMBER',
        'memberSince': '2019-08-18',
        'baptism': 'UNVERIFIED',
        'reviewed': false,
        'version': 3,
        'figures': {'age': 36, 'ageGroup': 'ADULT', 'yearsAsMember': 7},
      },
      'requests': [
        {'kind': 'CORRECTION', 'message': 'Mi fecha', 'status': 'OPEN'},
      ],
      'visibility': 'VISIBLE',
      'community': {
        'accountId': '0193f000-0000-7000-a000-0000000000ab',
        'displayName': 'Ana',
        'about': null,
        'neighborhood': 'La Floresta',
        'member': true,
        'memberSinceYear': 2019,
        'baptized': false,
      },
    });
    expect(data.hiddenReason, isNull);
    final person = data.community!;
    expect(person.name, 'Ana');
    expect(person.facts, ['Barrio La Floresta', 'Miembro desde 2019']);
    expect(person.hasCode('000000AB'), isTrue);
    expect(data.official?.memberSince, DateTime(2019, 8, 18));
    expect(data.official?.ageGroup, 'adultez');
    expect(data.official?.reviewed, isFalse);
    expect(data.official?.version, 3);
    expect(data.requests.single.state, 'En espera de respuesta');
  });
}
