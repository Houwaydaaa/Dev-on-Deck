
class Candidature {
  final int id;
  final int offreEmploiId;
  final String titreOffre;
  final DateTime dateCandidature;
  final String statut;

  const Candidature({
    required this.id,
    required this.offreEmploiId,
    required this.titreOffre,
    required this.dateCandidature,
    required this.statut,
  });

  factory Candidature.fromJson(Map<String, dynamic> json) {
    return Candidature(
      id: (json['id'] as num).toInt(),
      offreEmploiId: (json['offreEmploiId'] as num).toInt(),
      titreOffre: json['titreOffre']?.toString() ?? '',
      dateCandidature: DateTime.parse(
        json['dateCandidature'].toString(),
      ),
      statut: json['statut']?.toString() ?? 'EN_ATTENTE',
    );
  }

  String get statutLisible {
    switch (statut.toUpperCase()) {
      case 'EN_ATTENTE':
        return 'En attente';
      case 'ACCEPTEE':
        return 'Acceptée';
      case 'REFUSEE':
        return 'Refusée';
      default:
        return statut;
    }
  }
}
