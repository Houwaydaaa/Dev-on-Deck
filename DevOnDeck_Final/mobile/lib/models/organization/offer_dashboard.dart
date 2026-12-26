
import 'package:devondeck_mobile/models/shared/offer.dart';

class OfferDashboard {
  final Offer offre;
  final int nombreCandidatures;

  const OfferDashboard({
    required this.offre,
    required this.nombreCandidatures,
  });

  factory OfferDashboard.fromJson(Map<String, dynamic> json) {
    return OfferDashboard(
      offre: Offer.fromJson(
        Map<String, dynamic>.from(json['offre'] as Map),
      ),
      nombreCandidatures:
          (json['nombreCandidatures'] as num?)?.toInt() ?? 0,
    );
  }
}
