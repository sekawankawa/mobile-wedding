import 'package:flutter_test/flutter_test.dart';
import 'package:smart_wedding_planning_system/ui/pencarian/package_recommendation_service.dart';

void main() {
  test('WeddingPackage.fromMatch membaca rating dan status WO vendor', () {
    final p = WeddingPackage.fromMatch({
      'id': 'p1',
      'name': 'Gold',
      'price': '1000000',
      'vendor': {
        'id': 'v1',
        'storeName': 'Toko',
        'city': 'Tegal',
        'isWo': true,
        'ratingAvg': '4.50',
      },
    });
    expect(p.ratingAvg, 4.5);
    expect(p.isWo, isTrue);
    expect(p.vendorName, 'Toko');
  });

  test(
    'MatchedItem.fromJson memberi nilai bawaan bila vendor tanpa rating',
    () {
      final i = MatchedItem.fromJson({
        'id': 'i1',
        'name': 'Fotografer',
        'price': 500000,
        'vendor': {'id': 'v1', 'storeName': 'Toko'},
      });
      expect(i.ratingAvg, 0);
      expect(i.isWo, isFalse);
    },
  );
}
