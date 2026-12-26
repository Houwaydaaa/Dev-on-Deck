import type { MatchingResultat } from "./types";

export type NiveauMatching = "excellent" | "bon" | "partiel" | "faible";

/** Ramène un pourcentage dans l'intervalle 0 à 100 (valeur absente ou invalide = 0). */
export function pourcentageBorne(valeur: number | null | undefined): number {
  if (typeof valeur !== "number" || Number.isNaN(valeur)) return 0;
  return Math.min(100, Math.max(0, Math.round(valeur)));
}

export function niveauMatching(pourcentage: number): NiveauMatching {
  const p = pourcentageBorne(pourcentage);
  if (p >= 80) return "excellent";
  if (p >= 60) return "bon";
  if (p >= 40) return "partiel";
  return "faible";
}

export const LIBELLES_NIVEAU: Record<NiveauMatching, string> = {
  excellent: "Très bon profil",
  bon: "Bon profil",
  partiel: "Profil partiel",
  faible: "Profil éloigné",
};

export function initiales(
  prenom: string | null | undefined,
  nom: string | null | undefined,
): string {
  const lettres = `${(prenom ?? "").trim().charAt(0)}${(nom ?? "").trim().charAt(0)}`.toUpperCase();
  return lettres || "?";
}

/** Rangs partagés par plusieurs développeurs (égalité de pourcentage). */
export function rangsExAequo(developpeurs: MatchingResultat[]): Set<number> {
  const compteur = new Map<number, number>();
  for (const dev of developpeurs) {
    if (dev.rang != null) compteur.set(dev.rang, (compteur.get(dev.rang) ?? 0) + 1);
  }
  return new Set([...compteur.entries()].filter(([, n]) => n > 1).map(([rang]) => rang));
}

/** Phrase qui explique le calcul, utile pour la démonstration et le jury. */
export function expliquerCalcul(
  resultat: Pick<
    MatchingResultat,
    "competencesCommunes" | "competencesRequises" | "pourcentage" | "evaluable"
  >,
): string {
  if (!resultat.evaluable) {
    return "Cette offre ne précise aucune compétence requise : le calcul est impossible.";
  }
  const communes = resultat.competencesCommunes.length;
  const requises = resultat.competencesRequises.length;
  return `${communes} compétence(s) commune(s) ÷ ${requises} requise(s) × 100 = ${pourcentageBorne(resultat.pourcentage)} %`;
}

export function libelleRang(rang: number | null, exAequo: boolean): string {
  if (rang == null) return "—";
  return exAequo ? `${rang} ex æquo` : String(rang);
}

