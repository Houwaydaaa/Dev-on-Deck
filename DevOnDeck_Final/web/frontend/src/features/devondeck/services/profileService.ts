import type { Profile } from "../utils/profileValidation";
import type { AuthUser } from "../context/AuthContext";

import {
  API_BASE_URL,
  authHeaders,
  readErrorMessage,
  readJson,
} from "./api";

/**
 * Vérifie que l'utilisateur connecté est bien un développeur.
 * Le backend identifie le compte grâce au token JWT.
 */
function assertDeveloper(
  user: AuthUser | null,
): asserts user is AuthUser {
  if (!user?.id || user.role !== "developpeur") {
    throw new Error("Accès réservé aux développeurs.");
  }
}

/**
 * Récupérer le profil du développeur connecté.
 * Le backend retourne 404 si le profil n'a pas encore été créé.
 */
export async function getDeveloperProfile(
  user: AuthUser | null,
): Promise<Partial<Profile> | null> {
  assertDeveloper(user);

  let response: Response;

  try {
    response = await fetch(`${API_BASE_URL}/profil`, {
      headers: {
        Accept: "application/json",
        ...authHeaders(),
      },
    });
  } catch {
    throw new Error("Impossible de contacter le serveur.");
  }

  if (response.status === 404) {
    return null;
  }

  if (response.status === 401) {
    throw new Error("Votre session a expiré. Veuillez vous reconnecter.");
  }

  if (!response.ok) {
    throw new Error(
      await readErrorMessage(
        response,
        "Impossible de récupérer le profil.",
      ),
    );
  }

  return (await readJson<Partial<Profile>>(response)) ?? null;
}

/**
 * Créer ou mettre à jour le profil du développeur.
 * POST : création du profil.
 * PUT : modification du profil existant.
 */
export async function saveDeveloperProfile(
  profile: Profile,
  user: AuthUser | null,
  exists = false,
) {
  assertDeveloper(user);

  let response: Response;

  try {
    response = await fetch(`${API_BASE_URL}/profil`, {
      method: exists ? "PUT" : "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        ...authHeaders(),
      },
      body: JSON.stringify(profile),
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
        `Impossible d'enregistrer le profil (${response.status}).`,
      ),
    );
  }

  return readJson(response);
}

/** Ancien nom conservé pour ne pas casser les imports existants. */
export const createDeveloperProfile = (
  profile: Profile,
  user: AuthUser | null,
) => saveDeveloperProfile(profile, user, false);