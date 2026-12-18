
import {
  API_BASE_URL,
  authHeaders,
  readErrorMessage,
  readJson,
} from "./api";

export interface Developpeur {
  id: number;
  prenom: string;
  nom: string;
  titreProfessionnel: string;
  ville: string;
  portfolioUrl?: string | null;
  bio?: string | null;
  description?: string | null;
  competencesPrincipales: string[];
  competencesSupplementaires: string[];
  experiencesProfessionnelles: unknown[];
}

async function verifierReponse(response: Response): Promise<Developpeur> {
  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, `Erreur serveur (${response.status}).`)
    );
  }

  const data = await readJson<Developpeur>(response);
  if (!data) throw new Error("Réponse serveur invalide.");
  return data;
}

export async function listerDeveloppeurs(): Promise<Developpeur[]> {
  const response = await fetch(`${API_BASE_URL}/api/developpeurs`, {
    method: "GET",
    headers: { ...authHeaders() },
  });

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, `Impossible de charger les développeurs (${response.status}).`)
    );
  }

  const data = await readJson<Developpeur[]>(response);
  if (!Array.isArray(data)) {
    throw new Error("Format de la liste des développeurs invalide.");
  }

  return data;
}

export async function obtenirDeveloppeur(id: number): Promise<Developpeur> {
  const response = await fetch(`${API_BASE_URL}/api/developpeurs/${id}`, {
    method: "GET",
    headers: { ...authHeaders() },
  });

  return verifierReponse(response);
}

export async function rechercherDeveloppeurs(
  competences: string[]
): Promise<Developpeur[]> {
  const parametres = encodeURIComponent(competences.join(","));
  const response = await fetch(
    `${API_BASE_URL}/api/developpeurs/recherche?competences=${parametres}`,
    {
      method: "GET",
      headers: { ...authHeaders() },
    }
  );

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, `Erreur de recherche (${response.status}).`)
    );
  }

  const data = await readJson<Developpeur[]>(response);
  if (!Array.isArray(data)) {
    throw new Error("Format des résultats de recherche invalide.");
  }

  return data;
}
