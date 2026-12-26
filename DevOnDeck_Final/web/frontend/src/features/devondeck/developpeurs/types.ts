
export interface Developpeur {
  id: number;
  utilisateurId?: number;

  prenom: string;
  nom: string;
  titreProfessionnel: string;
  ville: string;

  // URL de la photo de profil enregistrée dans le backend.
  photoUrl?: string | null;

  portfolioUrl: string | null;
  bio: string | null;
  description: string | null;

  competencesPrincipales: string[];
  competencesSupplementaires: string[];
  experiencesProfessionnelles: string[];
}
