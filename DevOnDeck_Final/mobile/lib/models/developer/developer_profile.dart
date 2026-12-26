
// Modèle du profil développeur : données personnelles, photo et compétences.
class DeveloperProfile {
  final String prenom;
  final String nom;
  final String titreProfessionnel;
  final String ville;
  final String portfolioUrl;
  final String photoUrl;
  final String bio;
  final String description;
  final List<String> competencesPrincipales;
  final List<String> competencesSupplementaires;

  DeveloperProfile({
    required this.prenom,
    required this.nom,
    required this.titreProfessionnel,
    required this.ville,
    this.portfolioUrl = '',
    this.photoUrl = '',
    this.bio = '',
    this.description = '',
    this.competencesPrincipales = const [],
    this.competencesSupplementaires = const [],
  });

  factory DeveloperProfile.fromJson(Map<String, dynamic> json) {
    List<String> lireListe(dynamic value) => value is List
        ? value.map((item) => item.toString()).toList()
        : <String>[];

    return DeveloperProfile(
      prenom: json['prenom']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      titreProfessionnel: json['titreProfessionnel']?.toString() ?? '',
      ville: json['ville']?.toString() ?? '',
      portfolioUrl: json['portfolioUrl']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      competencesPrincipales: lireListe(json['competencesPrincipales']),
      competencesSupplementaires:
          lireListe(json['competencesSupplementaires']),
    );
  }

  Map<String, dynamic> toJson() => {
        'prenom': prenom.trim(),
        'nom': nom.trim(),
        'titreProfessionnel': titreProfessionnel.trim(),
        'ville': ville.trim(),
        'portfolioUrl': portfolioUrl.trim(),
        'photoUrl': photoUrl,
        'bio': bio.trim(),
        'description': description.trim(),
        'competencesPrincipales': competencesPrincipales,
        'competencesSupplementaires': competencesSupplementaires,
      };
}

class ProfileValidator {
  static String? champObligatoire(
      String? valeur, String nom, int longueurMax) {
    final texte = valeur?.trim() ?? '';
    if (texte.isEmpty) return 'Veuillez renseigner $nom.';
    if (texte.length > longueurMax) {
      return '$nom : $longueurMax caractères maximum.';
    }
    return null;
  }

  static String? lienPortfolio(String? valeur) {
    final texte = valeur?.trim() ?? '';
    if (texte.isEmpty) return null;
    if (texte.length > 250) {
      return 'Le lien est trop long (250 caractères max).';
    }

    final uri = Uri.tryParse(texte);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'Entrez un lien http:// ou https:// valide.';
    }
    return null;
  }

  static String? bio(String? valeur) => (valeur ?? '').length > 500
      ? 'La bio ne peut pas dépasser 500 caractères.'
      : null;

  static String? description(String? valeur) =>
      (valeur ?? '').length > 2000
          ? 'La description ne peut pas dépasser 2000 caractères.'
          : null;
}
