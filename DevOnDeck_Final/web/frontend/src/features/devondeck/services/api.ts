import type { CurrentUserInput } from "../context/AuthContext";

/** URL du backend Spring Boot (variable VITE_API_BASE_URL, sinon le port local par défaut). */
export const API_BASE_URL = String(import.meta.env["VITE_API_BASE_URL"] || "http://localhost:8081")
  .trim()
  .replace(/\/$/, "");


const TOKEN_KEY = "token";
const USER_KEY = "user";

function stores(): Storage[] {
  if (typeof window === "undefined") return [];
  const found: Storage[] = [];
  try {
    found.push(window.localStorage);
  } catch {
    /* stockage indisponible */
  }
  try {
    found.push(window.sessionStorage);
  } catch {
    /* stockage indisponible */
  }
  return found;
}

/** Token JWT : localStorage si « Se souvenir de moi », sinon sessionStorage. */
export function getStoredToken(): string | null {
  for (const store of stores()) {
    try {
      const value = store.getItem(TOKEN_KEY);
      if (value) return value;
    } catch {
      /* ignoré */
    }
  }
  return null;
}

export function getStoredUser(): CurrentUserInput | null {
  for (const store of stores()) {
    try {
      const value = store.getItem(USER_KEY);
      if (value) return JSON.parse(value) as CurrentUserInput;
    } catch {
      /* ignoré */
    }
  }
  return null;
}

/** Supprime toute trace de session des deux stockages. */
export function clearSession(): void {
  for (const store of stores()) {
    try {
      store.removeItem(TOKEN_KEY);
      store.removeItem(USER_KEY);
    } catch {
      /* ignoré */
    }
  }
}

export function storeSession(token: string, user: CurrentUserInput, remember: boolean): void {
  clearSession(); // jamais deux tokens différents dans les deux stockages
  if (typeof window === "undefined") return;
  try {
    const store = remember ? window.localStorage : window.sessionStorage;
    store.setItem(TOKEN_KEY, token);
    store.setItem(USER_KEY, JSON.stringify(user));
  } catch {
    /* stockage indisponible : la session durera seulement jusqu'au rechargement */
  }
}

/** Lit la date d'expiration (« exp ») dans le payload du JWT. La signature n'est vérifiée que par le serveur. */
export function tokenExpiration(token: string): number {
  try {
    const part = token.split(".")[1];
    if (!part) return 0;
    const base64 = part.replace(/-/g, "+").replace(/_/g, "/");
    const padded = base64 + "=".repeat((4 - (base64.length % 4)) % 4);
    const payload = JSON.parse(atob(padded)) as { exp?: number };
    return typeof payload.exp === "number" ? payload.exp * 1000 : 0;
  } catch {
    return 0; // token illisible = considéré comme invalide
  }
}

export function isTokenExpired(token: string): boolean {
  return tokenExpiration(token) <= Date.now();
}

export function sessionRemembered(): boolean {
  try {
    return !!window.localStorage.getItem(TOKEN_KEY);
  } catch {
    return false;
  }
}

export function authHeaders(): Record<string, string> {
  const token = getStoredToken();
  return token ? { Authorization: `Bearer ${token}` } : {};
}

/** Corps JSON d'une réponse, ou null s'il est vide / illisible (ex. erreur serveur en texte brut). */
export async function readJson<T = Record<string, unknown>>(response: Response): Promise<T | null> {
  const raw = await response.text();
  if (!raw) return null;
  try {
    return JSON.parse(raw) as T;
  } catch {
    return null;
  }
}

/** Message d'erreur renvoyé par l'API ({ message }), sinon un texte par défaut. */
export async function readErrorMessage(response: Response, fallback: string): Promise<string> {
  const data = await readJson<{ message?: unknown }>(response);
  return typeof data?.message === "string" && data.message ? data.message : fallback;
}

