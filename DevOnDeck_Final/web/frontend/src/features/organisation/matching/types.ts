/** Résultat du matching d'un développeur pour une offre (réponse de /api/matching). */
export interface MatchingResultat {
  offreId: number;
  offreTitre: string;
  /** Identifiant du profil développeur (le même que dans /organisation/developpeurs/:id). */
  developpeurId: number;
  prenom: string;
  nom: string;
  titreProfessionnel: string | null;
  ville: string | null;
  pourcentage: number;
  /** false quand l'offre n'a aucune compétence requise : le calcul est impossible. */
  evaluable: boolean;
  competencesRequises: string[];
  competencesCommunes: string[];
  competencesManquantes: string[];
  /** Rang dans le classement (vide pour un calcul unitaire). */
  rang: number | null;
}

/** Réponse de /api/matching/classement : développeurs triés du meilleur au moins bon. */
export interface ClassementMatching {
  offreId: number;
  offreTitre: string;
  competencesRequises: string[];
  evaluable: boolean;
  total: number;
  developpeurs: MatchingResultat[];
}

