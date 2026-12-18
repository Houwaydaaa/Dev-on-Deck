
import {
  API_BASE_URL,
  DEMO_MODE,
  authHeaders,
  readErrorMessage,
  readJson,
} from "../services/api";

import { DEMO_OFFRES } from "./demoOffres";
import type { Candidature, Offre, PageOffres } from "./types";

const URL_OFFRES = `${API_BASE_URL}/api/job-offers`;
const URL_CANDIDATURES = `${API_BASE_URL}/api/candidatures`;
const TAILLE_PAGE_SERVEUR = 50;

async function appeler<T>(
  url: string,
  messageParDefaut: string
): Promise<T> {
  let response: Response;

  try {
    response = await fetch(url, {
      headers: {
        Accept: "application/json",
        ...authHeaders(),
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
      await readErrorMessage(response, messageParDefaut)
    );
  }

  const data = await readJson<T>(response);

  if (!data) {
    throw new Error(messageParDefaut);
  }

  return data;
}

/** Récupérer une page d'offres. */
export async function getOffres(
  page = 0,
  size = TAILLE_PAGE_SERVEUR
): Promise<PageOffres> {
  if (DEMO_MODE) {
    const debut = page * size;

    return {
      content: DEMO_OFFRES.slice(debut, debut + size),
      number: page,
      size,
      totalElements: DEMO_OFFRES.length,
      totalPages: Math.max(1, Math.ceil(DEMO_OFFRES.length / size)),
      last: debut + size >= DEMO_OFFRES.length,
    };
  }

  return appeler<PageOffres>(
    `${URL_OFFRES}?page=${page}&size=${size}`,
    "Erreur lors du chargement des offres."
  );
}

/** Récupérer toutes les offres. */
export async function getToutesLesOffres(): Promise<Offre[]> {
  const premiere = await getOffres(0);
  const offres = [...premiere.content];

  for (let page = 1; page < premiere.totalPages; page++) {
    offres.push(...(await getOffres(page)).content);
  }

  return offres;
}

/** Récupérer une offre par son identifiant. */
export async function getOffre(
  id: string | number
): Promise<Offre> {
  if (DEMO_MODE) {
    const offre = DEMO_OFFRES.find(
      (o) => String(o.id) === String(id)
    );

    if (!offre) {
      throw new Error("Offre introuvable.");
    }

    return offre;
  }

  return appeler<Offre>(
    `${URL_OFFRES}/${encodeURIComponent(String(id))}`,
    "Erreur lors du chargement de l'offre."
  );
}

/** Envoyer une candidature à une offre. */
export async function postuler(offreId: number): Promise<void> {
  if (DEMO_MODE) {
    throw new Error(
      "La candidature n'est pas disponible en mode démonstration."
    );
  }

  let response: Response;

  try {
    response = await fetch(URL_CANDIDATURES, {
      method: "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        ...authHeaders(),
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
        "Impossible d'envoyer la candidature."
      )
    );
  }
}

/** Récupérer les candidatures du développeur connecté. */
export async function getMesCandidatures(): Promise<Candidature[]> {
  if (DEMO_MODE) {
    return [];
  }

  const candidatures = await appeler<Candidature[]>(
    URL_CANDIDATURES,
    "Impossible de récupérer vos candidatures."
  );

  if (!Array.isArray(candidatures)) {
    throw new Error("Format de réponse des candidatures invalide.");
  }

  return candidatures;
}
