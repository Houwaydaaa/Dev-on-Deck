import type { Profile } from "../utils/profileValidation";
import type { AuthUser } from "../context/AuthContext";
import { API_BASE_URL, DEMO_MODE, authHeaders, readErrorMessage, readJson } from "./api";

// Contrat avec le backend : GET /profil (404 si absent), POST /profil (création), PUT /profil (mise à jour).
// Le compte est identifié par le JWT (en-tête Authorization), jamais par un identifiant du formulaire.
// En mode démonstration, le navigateur conserve temporairement les informations.
const keyFor = (id: string) => `devondeck_profile_${id}`;

function assertDeveloper(user: AuthUser | null): asserts user is AuthUser {
  if (!user?.id || user.role !== "developpeur") throw new Error("Accès réservé aux développeurs.");
}

export async function getDeveloperProfile(user: AuthUser | null): Promise<Partial<Profile> | null> {
  assertDeveloper(user);
  if (!DEMO_MODE) {
    const response = await fetch(`${API_BASE_URL}/profil`, { headers: { ...authHeaders() } });
    if (response.status === 404) return null;
    if (!response.ok) throw new Error(await readErrorMessage(response, "Impossible de récupérer le profil."));
    return (await readJson<Partial<Profile>>(response)) ?? null;
  }
  try {
    return JSON.parse(localStorage.getItem(keyFor(user.id)) || "null");
  } catch {
    return null;
  }
}

/** Crée le profil, ou le met à jour s'il existe déjà (`exists`). */
export async function saveDeveloperProfile(profile: Profile, user: AuthUser | null, exists = false) {
  assertDeveloper(user);
  if (!DEMO_MODE) {
    const response = await fetch(`${API_BASE_URL}/profil`, {
      method: exists ? "PUT" : "POST",
      headers: { "Content-Type": "application/json", ...authHeaders() },
      body: JSON.stringify(profile),
    });
    if (!response.ok) {
      throw new Error(await readErrorMessage(response, `Impossible d'enregistrer le profil (${response.status}).`));
    }
    return readJson(response);
  }
  const saved = { ...profile, id: user.id, email: user.email, savedAt: new Date().toISOString() };
  localStorage.setItem(keyFor(user.id), JSON.stringify(saved));
  return saved;
}

/** Ancien nom conservé pour compatibilité. */
export const createDeveloperProfile = (profile: Profile, user: AuthUser | null) =>
  saveDeveloperProfile(profile, user, false);
