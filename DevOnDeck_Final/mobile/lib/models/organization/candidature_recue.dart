

class CandidatureRecue {
  final int id;
  final DateTime dateCandidature;
  final String statut;
  final ProfilCandidat profil;
  final int offreEmploiId;
  final String titreOffre;

  const CandidatureRecue({
    required this.id,
    required this.dateCandidature,
    required this.statut,
    required this.profil,
    required this.offreEmploiId,
    required this.titreOffre,
  });

  factory CandidatureRecue.fromJson(Map<String, dynamic> json) {
  return CandidatureRecue(
    id: (json['id'] as num).toInt(),
    dateCandidature: DateTime.parse(
      json['dateCandidature'].toString(),
    ),
    statut: json['statut']?.toString() ?? 'EN_ATTENTE',
    profil: ProfilCandidat.fromJson(
      Map<String, dynamic>.from(json['profil'] as Map),
    ),
    offreEmploiId: (json['offreEmploiId'] as num).toInt(),
    titreOffre: json['titreOffre']?.toString() ?? 'Offre sans titre',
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

class ProfilCandidat {
  final int id;
  final String prenom;
  final String nom;
  final String titreProfessionnel;
  final String ville;
  final String portfolioUrl;
  final String bio;
  final String description;
  final List<String> competencesPrincipales;
  final List<String> competencesSupplementaires;

  const ProfilCandidat({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.titreProfessionnel,
    required this.ville,
    required this.portfolioUrl,
    required this.bio,
    required this.description,
    required this.competencesPrincipales,
    required this.competencesSupplementaires,
  });

  factory ProfilCandidat.fromJson(Map<String, dynamic> json) {
    List<String> liste(String cle) =>
        List<String>.from((json[cle] as List?) ?? const []);

    String texte(String cle) => (json[cle] ?? '').toString();

    return ProfilCandidat(
      id: (json['id'] as num?)?.toInt() ?? 0,
      prenom: texte('prenom'),
      nom: texte('nom'),
      titreProfessionnel: texte('titreProfessionnel'),
      ville: texte('ville'),
      portfolioUrl: texte('portfolioUrl'),
      bio: texte('bio'),
      description: texte('description'),
      competencesPrincipales: liste('competencesPrincipales'),
      competencesSupplementaires: liste('competencesSupplementaires'),
    );
  }
}
