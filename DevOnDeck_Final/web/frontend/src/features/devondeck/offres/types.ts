
/** Offre d'emploi telle que renvoyée par GET /api/job-offers. */
export interface Offre {
  id: number;
  title: string;
  description: string;
  details: string;
  company: string;
  companyDescription: string;
  location: string;
  contractType: string;
  workMode: string;
  duration: string;
  experience: string;
  salary: string;
  status: string;
  publishedDate: string;
  deadline: string;
  skills: string[];
  missions: string[];
  profile: string[];
  advantages: string[];
}

/** Page d'offres (pagination côté serveur). */
export interface PageOffres {
  content: Offre[];
  number: number;
  size: number;
  totalElements: number;
  totalPages: number;
  last: boolean;
}

/** Candidature renvoyée par GET /api/candidatures. */
export interface Candidature {
  id: number;
  offreEmploiId: number;
  titreOffre: string;
  dateCandidature: string;
  statut: string;
}
