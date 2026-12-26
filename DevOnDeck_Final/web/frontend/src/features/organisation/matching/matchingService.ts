import { API_BASE_URL, authHeaders, readErrorMessage, readJson } from "../../devondeck/services/api";
import { getMesOffres, type OffreEmploi } from "../../devondeck/services/offreService";
import type { ClassementMatching, MatchingResultat } from "./types";

async function lireJson<T>(response: Response, messageParDefaut: string): Promise<T> {
  if (!response.ok) {
    throw new Error(await readErrorMessage(response, messageParDefaut));
  }
  const data = await readJson<T>(response);
  if (!data) {
    throw new Error("La réponse du serveur est invalide.");
  }
  return data;
}

/** US-26 : GET /api/matching?offre=&developpeur= */
export async function obtenirMatching(
  offreId: number,
  developpeurId: number,
): Promise<MatchingResultat> {
  const params = new URLSearchParams({
    offre: String(offreId),
    developpeur: String(developpeurId),
  });
  const response = await fetch(`${API_BASE_URL}/api/matching?${params.toString()}`, {
    method: "GET",
    headers: { ...authHeaders(), Accept: "application/json" },
  });
  return lireJson<MatchingResultat>(response, "Impossible de calculer le matching.");
}

/** US-27 : GET /api/matching/classement?offre= */
export async function obtenirClassement(offreId: number): Promise<ClassementMatching> {
  const params = new URLSearchParams({ offre: String(offreId) });
  const response = await fetch(`${API_BASE_URL}/api/matching/classement?${params.toString()}`, {
    method: "GET",
    headers: { ...authHeaders(), Accept: "application/json" },
  });
  const data = await lireJson<ClassementMatching>(response, "Impossible de charger le classement.");
  if (!Array.isArray(data.developpeurs)) {
    throw new Error("Le classement reçu du serveur est invalide.");
  }
  return data;
}

/** Toutes les offres de l'organisation connectée (le serveur limite chaque page à 50). */
export async function listerMesOffres(): Promise<OffreEmploi[]> {
  const offres: OffreEmploi[] = [];
  for (let page = 0; page < 10; page += 1) {
    const resultat = await getMesOffres(page, 50);
    offres.push(...resultat.content);
    if (resultat.last) break;
  }
  return offres;
}

