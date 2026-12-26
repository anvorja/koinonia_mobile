import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/features/nearby/domain/entities/nearby.dart';

void main() {
  test('the zoom shows the whole distance, and never gets to the doors', () {
    // 1 km to each side in 352 pixels: about 5.7 meters each.
    expect(Closeness.oneKm.zoomFor(400, 3.4), closeTo(13.75, 0.05));
    expect(
      Closeness.oneKm.zoomFor(400, 3.4) - Closeness.twoKm.zoomFor(400, 3.4),
      closeTo(1, 0.001),
    );
    expect(Closeness.steps.zoomFor(400, 3.4), 17);
    expect(Closeness.fiveKm.zoomFor(0, 3.4).isFinite, isTrue);
  });

  test('what the server sends is understood', () {
    final own = OwnNearby.fromJson(const {
      'need': null,
      'home': {'latitude': 3.4, 'longitude': -76},
    });
    expect(own.need, isNull);
    expect(own.home, const Place(3.4, -76));
    expect(
      OwnNearby.fromJson(const {'need': 'FUTURE', 'home': null}).need,
      NearbyNeed.verification,
    );
    final result = Neighbours.fromJson(const {
      'found': [
        {
          'accountId': 'p1',
          'displayName': null,
          'neighborhood': null,
          'point': {'latitude': 3.4, 'longitude': -76.5},
          'closeness': 'HALF_KM',
        },
      ],
      'more': false,
    });
    expect(result.found.single.name, 'Sin nombre');
    expect(result.found.single.closeness, Closeness.halfKm);
  });
}
