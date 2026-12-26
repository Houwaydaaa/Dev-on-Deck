// Matching profils / offres (US-26 et US-27).
// Ce fichier ne dépend que de Dart : on peut le tester sans lancer l'application.

enum NiveauMatching { excellent, bon, partiel, faible }

/// Ramène un pourcentage dans l'intervalle 0 à 100 (valeur absente ou invalide = 0).
int pourcentageBorne(num? valeur) {
  if (valeur == null || valeur.isNaN || valeur.isInfinite) return 0;
  final arrondi = valeur.round();
  if (arrondi < 0) return 0;
  if (arrondi > 100) return 100;
  return arrondi;
}

NiveauMatching niveauMatching(int pourcentage) {
  final p = pourcentageBorne(pourcentage);
  if (p >= 80) return NiveauMatching.excellent;
  if (p >= 60) return NiveauMatching.bon;
  if (p >= 40) return NiveauMatching.partiel;
  return NiveauMatching.faible;
}

String libelleNiveau(NiveauMatching niveau) {
  switch (niveau) {
    case NiveauMatching.excellent:
      return 'Très bon profil';
    case NiveauMatching.bon:
      return 'Bon profil';
    case NiveauMatching.partiel:
      return 'Profil partiel';
    case NiveauMatching.faible:
      return 'Profil éloigné';
  }
}

List<String> _liste(dynamic valeur) {
  if (valeur is! List) return <String>[];
  return valeur.map((e) => e.toString()).toList();
}

/// Résultat du matching d'un développeur pour une offre (réponse de /api/matching).
class MatchingResult {
  final int offreId;
  final String offreTitre;

  /// Identifiant du profil développeur (le même que pour /api/developpeurs/{id}).
  final int developpeurId;
  final String prenom;
  final String nom;
  final String titreProfessionnel;
  final String ville;
  final int pourcentage;

  /// false quand l'offre n'a aucune compétence requise : le calcul est impossible.
  final bool evaluable;
  final List<String> competencesRequises;
  final List<String> competencesCommunes;
  final List<String> competencesManquantes;

  /// Rang dans le classement (null pour un calcul unitaire).
  final int? rang;

  const MatchingResult({
    required this.offreId,
    this.offreTitre = '',
    required this.developpeurId,
    this.prenom = '',
    this.nom = '',
    this.titreProfessionnel = '',
    this.ville = '',
    required this.pourcentage,
    this.evaluable = true,
    this.competencesRequises = const [],
    this.competencesCommunes = const [],
    this.competencesManquantes = const [],
    this.rang,
  });

  factory MatchingResult.fromJson(Map<String, dynamic> json) {
    String texte(String cle) => (json[cle] ?? '').toString();

    return MatchingResult(
      offreId: (json['offreId'] as num?)?.toInt() ?? 0,
      offreTitre: texte('offreTitre'),
      developpeurId: (json['developpeurId'] as num?)?.toInt() ?? 0,
      prenom: texte('prenom'),
      nom: texte('nom'),
      titreProfessionnel: texte('titreProfessionnel'),
      ville: texte('ville'),
      pourcentage: pourcentageBorne(json['pourcentage'] as num?),
      evaluable: json['evaluable'] != false,
      competencesRequises: _liste(json['competencesRequises']),
      competencesCommunes: _liste(json['competencesCommunes']),
      competencesManquantes: _liste(json['competencesManquantes']),
      rang: (json['rang'] as num?)?.toInt(),
    );
  }

  String get nomComplet {
    final complet = '$prenom $nom'.trim();
    return complet.isEmpty ? 'Développeur' : complet;
  }

  String get initiales {
    final p = prenom.trim().isEmpty ? '' : prenom.trim()[0];
    final n = nom.trim().isEmpty ? '' : nom.trim()[0];
    final lettres = '$p$n'.toUpperCase();
    return lettres.isEmpty ? '?' : lettres;
  }

  NiveauMatching get niveau => niveauMatching(pourcentage);

  /// Phrase qui explique le calcul, utile pour la démonstration et le jury.
  String get explicationCalcul {
    if (!evaluable) {
      return 'Cette offre ne précise aucune compétence requise : le calcul est impossible.';
    }
    return '${competencesCommunes.length} compétence(s) commune(s) ÷ '
        '${competencesRequises.length} requise(s) × 100 = $pourcentage %';
  }
}

/// Réponse de /api/matching/classement : développeurs triés du meilleur au moins bon.
class MatchingRanking {
  final int offreId;
  final String offreTitre;
  final List<String> competencesRequises;
  final bool evaluable;
  final int total;
  final List<MatchingResult> developpeurs;

  const MatchingRanking({
    required this.offreId,
    this.offreTitre = '',
    this.competencesRequises = const [],
    this.evaluable = true,
    this.total = 0,
    this.developpeurs = const [],
  });

  factory MatchingRanking.fromJson(Map<String, dynamic> json) {
    final lignes = json['developpeurs'];
    final developpeurs = lignes is List
        ? lignes
              .map(
                (e) => MatchingResult.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
        : <MatchingResult>[];

    return MatchingRanking(
      offreId: (json['offreId'] as num?)?.toInt() ?? 0,
      offreTitre: (json['offreTitre'] ?? '').toString(),
      competencesRequises: _liste(json['competencesRequises']),
      evaluable: json['evaluable'] != false,
      total: (json['total'] as num?)?.toInt() ?? developpeurs.length,
      developpeurs: developpeurs,
    );
  }

  int get meilleurScore => developpeurs.isEmpty
      ? 0
      : pourcentageBorne(developpeurs.first.pourcentage);

  int get profilsExcellents =>
      developpeurs.where((d) => d.pourcentage >= 80).length;
}

/// Rangs partagés par plusieurs développeurs (égalité de pourcentage).
Set<int> rangsExAequo(List<MatchingResult> developpeurs) {
  final compteur = <int, int>{};
  for (final dev in developpeurs) {
    final rang = dev.rang;
    if (rang != null) compteur[rang] = (compteur[rang] ?? 0) + 1;
  }
  return compteur.entries.where((e) => e.value > 1).map((e) => e.key).toSet();
}

String libelleRang(int? rang, bool exAequo) {
  if (rang == null) return '—';
  return exAequo ? '$rang ex æquo' : '$rang';
}
