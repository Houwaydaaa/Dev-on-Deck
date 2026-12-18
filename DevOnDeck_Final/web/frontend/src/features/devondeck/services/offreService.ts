
import {
  API_BASE_URL,
  authHeaders,
  readJson,
  readErrorMessage,
} from "./api";

// ===============================
// TYPES : OFFRES
// ===============================

export interface OffreEmploi {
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

export interface PageOffresResponse {
  content: OffreEmploi[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
  last: boolean;
}

export interface OffreFilters {
  motCle?: string;
  competence?: string;
  page?: number;
  size?: number;
}

// ===============================
// TYPES : CANDIDATURES RECUES
// ===============================

export interface ExperienceCandidat {
  id: number;
  poste: string;
  entreprise: string;
  typeContrat: string;
  dateDebut: string;
  dateFin: string | null;
  posteActuel: boolean;
  description: string;
}

export interface ProfilCandidat {
  id: number;
  prenom: string;
  nom: string;
  titreProfessionnel: string;
  ville: string;
  portfolioUrl: string;
  bio: string;
  description: string;
  competencesPrincipales: string[];
  competencesSupplementaires: string[];
  experiencesProfessionnelles: ExperienceCandidat[];
}

export interface CandidatureRecue {
  id: number;
  dateCandidature: string;
  statut: string;
  profil: ProfilCandidat;
}

// ===============================
// CONSTRUCTION URL
// ===============================

function buildUrl(filters: OffreFilters = {}): string {
  const params = new URLSearchParams();

  if (filters.motCle?.trim()) {
    params.set("motCle", filters.motCle.trim());
  }

  if (filters.competence?.trim()) {
    params.set("competence", filters.competence.trim());
  }

  params.set("page", String(filters.page ?? 0));
  params.set("size", String(filters.size ?? 5));

  return `${API_BASE_URL}/api/job-offers?${params.toString()}`;
}

// ===============================
// RECUPERATION DES OFFRES
// ===============================

async function getPage(url: string): Promise<PageOffresResponse> {
  let response: Response;

  try {
    response = await fetch(url, {
      method: "GET",
      headers: {
        ...authHeaders(),
        Accept: "application/json",
      },
    });
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, "Impossible de récupérer les offres.")
    );
  }

  const data = await readJson<PageOffresResponse>(response);

  if (!data || !Array.isArray(data.content)) {
    throw new Error("Format de réponse des offres invalide.");
  }

  return data;
}

// Offres publiques
export function getOffres(
  page = 0,
  size = 5
): Promise<PageOffresResponse> {
  return getPage(buildUrl({ page, size }));
}

// Recherche et filtres
export function rechercherOffres(
  filters: OffreFilters
): Promise<PageOffresResponse> {
  return getPage(buildUrl(filters));
}

// Détails d'une offre
export async function getOffreById(id: number): Promise<OffreEmploi> {
  let response: Response;

  try {
    response = await fetch(
      `${API_BASE_URL}/api/job-offers/${encodeURIComponent(String(id))}`,
      {
        method: "GET",
        headers: {
          ...authHeaders(),
          Accept: "application/json",
        },
      }
    );
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, "Impossible de récupérer cette offre.")
    );
  }

  const data = await readJson<OffreEmploi>(response);

  if (!data) {
    throw new Error("Réponse invalide du serveur.");
  }

  return data;
}

// Offres de l'organisation connectée
export function getMesOffres(
  page = 0,
  size = 5
): Promise<PageOffresResponse> {
  return getPage(
    `${API_BASE_URL}/api/job-offers/mes-offres?page=${page}&size=${size}`
  );
}

// ===============================
// CREATION ET MODIFICATION
// ===============================

export async function creerOffre(
  offre: Partial<OffreEmploi>
): Promise<OffreEmploi> {
  return envoyerOffre("/api/job-offers", "POST", offre);
}

export async function modifierOffre(
  id: number,
  offre: Partial<OffreEmploi>
): Promise<OffreEmploi> {
  return envoyerOffre(`/api/job-offers/${id}`, "PUT", offre);
}

// Suppression d'une offre
export async function supprimerOffre(id: number): Promise<void> {
  let response: Response;

  try {
    response = await fetch(
      `${API_BASE_URL}/api/job-offers/${encodeURIComponent(String(id))}`,
      {
        method: "DELETE",
        headers: {
          ...authHeaders(),
        },
      }
    );
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, "Impossible de supprimer l'offre.")
    );
  }
}

// Envoyer une offre au backend
async function envoyerOffre(
  endpoint: string,
  method: "POST" | "PUT",
  offre: Partial<OffreEmploi>
): Promise<OffreEmploi> {
  let response: Response;

  try {
    response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method,
      headers: {
        ...authHeaders(),
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        titre: offre.title,
        lieu: offre.location,
        descriptionCourte: offre.description,
        descriptionDetaillee: offre.details,
        descriptionEntreprise: offre.companyDescription,
        typeContrat: offre.contractType,
        modeTravail: offre.workMode,
        experience: offre.experience,
        duree: offre.duration,
        salaire: offre.salary,
        dateLimite: offre.deadline || null,
        missions: offre.missions?.join("\n"),
        profilRecherche: offre.profile?.join("\n"),
        competences: offre.skills?.join("\n"),
        avantages: offre.advantages?.join("\n"),
      }),
    });
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, "Impossible d'enregistrer l'offre.")
    );
  }

  const data = await readJson<OffreEmploi>(response);

  if (!data) {
    throw new Error("Réponse invalide du serveur.");
  }

  return data;
}

// ===============================
// POSTULER A UNE OFFRE
// ===============================

export async function postuler(offreId: number): Promise<void> {
  let response: Response;

  try {
    response = await fetch(`${API_BASE_URL}/api/candidatures`, {
      method: "POST",
      headers: {
        ...authHeaders(),
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        offreEmploiId: offreId,
      }),
    });
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible d'envoyer votre candidature."
      )
    );
  }
}

// ===============================
// CANDIDATURES RECUES PAR OFFRE
// ===============================

export async function getCandidaturesRecues(
  offreId: number
): Promise<CandidatureRecue[]> {
  let response: Response;

  try {
    response = await fetch(
      `${API_BASE_URL}/api/job-offers/${encodeURIComponent(String(offreId))}/candidatures`,
      {
        method: "GET",
        headers: {
          ...authHeaders(),
          Accept: "application/json",
        },
      }
    );
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (response.status === 403) {
    throw new Error(
      "Vous n'avez pas le droit de consulter ces candidatures."
    );
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible de récupérer les candidatures reçues."
      )
    );
  }

  const data = await readJson<CandidatureRecue[]>(response);

  if (!Array.isArray(data)) {
    throw new Error("Format de réponse des candidatures invalide.");
  }

  return data;
}
