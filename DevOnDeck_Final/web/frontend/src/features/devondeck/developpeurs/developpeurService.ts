
import {
  API_BASE_URL,
  authHeaders,
  readErrorMessage,
  readJson,
} from "../services/api";

import type { Developpeur } from "./types";

// Vérifie la réponse du serveur et récupère un développeur.
async function traiterReponse(response: Response): Promise<Developpeur> {
  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible de récupérer le profil.",
      ),
    );
  }

  const data = await readJson<Developpeur>(response);

  if (!data) {
    throw new Error("La réponse du serveur est invalide.");
  }

  return data;
}

// Récupère la liste complète des développeurs.
export async function listerDeveloppeurs(): Promise<Developpeur[]> {
  const response = await fetch(`${API_BASE_URL}/api/developpeurs`, {
    method: "GET",
    headers: {
      ...authHeaders(),
      Accept: "application/json",
    },
  });

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible de charger les développeurs.",
      ),
    );
  }

  const data = await readJson<Developpeur[]>(response);

  if (!Array.isArray(data)) {
    throw new Error("La liste reçue du serveur est invalide.");
  }

  return data;
}

// Recherche des développeurs selon leurs compétences.
export async function rechercherDeveloppeurs(
  competences: string,
): Promise<Developpeur[]> {
  const params = new URLSearchParams({ competences });

  const response = await fetch(
    `${API_BASE_URL}/api/developpeurs/recherche?${params.toString()}`,
    {
      method: "GET",
      headers: {
        ...authHeaders(),
        Accept: "application/json",
      },
    },
  );

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible de rechercher les développeurs.",
      ),
    );
  }

  const data = await readJson<Developpeur[]>(response);

  if (!Array.isArray(data)) {
    throw new Error("La liste des résultats est invalide.");
  }

  return data;
}

// Récupère les détails d'un développeur à partir de son identifiant.
export async function obtenirDeveloppeur(
  id: number,
): Promise<Developpeur> {
  const response = await fetch(
    `${API_BASE_URL}/api/developpeurs/${id}`,
    {
      method: "GET",
      headers: {
        ...authHeaders(),
        Accept: "application/json",
      },
    },
  );

  return traiterReponse(response);
}
