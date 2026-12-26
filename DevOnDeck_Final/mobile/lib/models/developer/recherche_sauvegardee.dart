
class RechercheSauvegardee {
  final int id;
  final String nom;
  final String motCle;
  final String competence;
  final String dateCreation;

  const RechercheSauvegardee({
    required this.id,
    required this.nom,
    required this.motCle,
    required this.competence,
    required this.dateCreation,
  });

  factory RechercheSauvegardee.fromJson(
    Map<String, dynamic> json,
  ) {
    return RechercheSauvegardee(
      id: (json['id'] as num).toInt(),
      nom: (json['nom'] ?? '').toString(),
      motCle: (json['motCle'] ?? '').toString(),
      competence: (json['competence'] ?? '').toString(),
      dateCreation: (json['dateCreation'] ?? '').toString(),
    );
  }
}
