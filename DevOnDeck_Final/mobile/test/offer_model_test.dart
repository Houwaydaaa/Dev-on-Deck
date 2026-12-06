import 'package:flutter_test/flutter_test.dart';

import 'package:devondeck_mobile/models/offer.dart';
import 'package:devondeck_mobile/services/demo_offers.dart';

void main() {
  test('Offer.fromJson lit les champs de /api/job-offers', () {
    final offre = Offer.fromJson({
      'id': 7,
      'title': 'Développeur Flutter',
      'company': 'Mobile Tech',
      'contractType': 'CDI',
      'skills': ['Flutter', 'Dart'],
    });

    expect(offre.id, 7);
    expect(offre.title, 'Développeur Flutter');
    expect(offre.skills, ['Flutter', 'Dart']);
    expect(offre.missions, isEmpty);
    expect(offre.salary, '');
  });

  test('les offres de démonstration sont complètes', () {
    expect(offresDemo.length, 12);
    expect(offresDemo.every((o) => o.title.isNotEmpty && o.skills.isNotEmpty), isTrue);
  });
}
