
class ExperienceProfessionnelle {
  final int? id;
  final String poste;
  final String entreprise;
  final String typeContrat;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final bool posteActuel;
  final String description;

  const ExperienceProfessionnelle({
    this.id,
    this.poste = '',
    this.entreprise = '',
    this.typeContrat = '',
    this.dateDebut,
    this.dateFin,
    this.posteActuel = false,
    this.description = '',
  });

  factory ExperienceProfessionnelle.fromJson(
    Map<String, dynamic> json,
  ) {
    return ExperienceProfessionnelle(
      id: (json['id'] as num?)?.toInt(),
      poste: json['poste']?.toString() ?? '',
      entreprise: json['entreprise']?.toString() ?? '',
      typeContrat: json['typeContrat']?.toString() ?? '',
      dateDebut: DateTime.tryParse(json['dateDebut']?.toString() ?? ''),
      dateFin: DateTime.tryParse(json['dateFin']?.toString() ?? ''),
      posteActuel: json['posteActuel'] == true,
      description: json['description']?.toString() ?? '',
    );
  }
}

class DeveloperSearchProfile {
  final int id;
  final int? utilisateurId;
  final String prenom;
  final String nom;
  final String titreProfessionnel;
  final String ville;
  final String? portfolioUrl;
  final String? photoUrl;
  final String? bio;
  final String? description;
  final List<String> competencesPrincipales;
  final List<String> competencesSupplementaires;
  final List<ExperienceProfessionnelle> experiencesProfessionnelles;

  const DeveloperSearchProfile({
    required this.id,
    this.utilisateurId,
    required this.prenom,
    required this.nom,
    required this.titreProfessionnel,
    required this.ville,
    this.portfolioUrl,
    this.photoUrl,
    this.bio,
    this.description,
    this.competencesPrincipales = const [],
    this.competencesSupplementaires = const [],
    this.experiencesProfessionnelles = const [],
  });

  factory DeveloperSearchProfile.fromJson(
    Map<String, dynamic> json,
  ) {
    List<String> lireListe(dynamic valeur) {
      if (valeur is! List) return [];
      return valeur.map((element) => element.toString()).toList();
    }

    List<ExperienceProfessionnelle> lireExperiences(dynamic valeur) {
      if (valeur is! List) return [];

      return valeur
          .whereType<Map>()
          .map(
            (element) => ExperienceProfessionnelle.fromJson(
              Map<String, dynamic>.from(element),
            ),
          )
          .toList();
    }

    return DeveloperSearchProfile(
      id: (json['id'] as num).toInt(),
      utilisateurId: (json['utilisateurId'] as num?)?.toInt(),
      prenom: json['prenom']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      titreProfessionnel: json['titreProfessionnel']?.toString() ?? '',
      ville: json['ville']?.toString() ?? '',
      portfolioUrl: json['portfolioUrl']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      bio: json['bio']?.toString(),
      description: json['description']?.toString(),
      competencesPrincipales: lireListe(json['competencesPrincipales']),
      competencesSupplementaires:
          lireListe(json['competencesSupplementaires']),
      experiencesProfessionnelles: lireExperiences(
        json['experiencesProfessionnelles'],
      ),
    );
  }
}
