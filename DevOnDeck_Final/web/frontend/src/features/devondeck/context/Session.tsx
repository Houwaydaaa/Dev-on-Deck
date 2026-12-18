import { useCallback, useEffect, useState, type ReactNode } from "react";
import { AuthProvider, type CurrentUserInput } from "./AuthContext";
import PreviewSession from "./PreviewSession";
import {
  API_BASE_URL,
  DEMO_MODE,
  clearSession,
  getStoredToken,
  getStoredUser,
  isTokenExpired,
  tokenExpiration,
  sessionRemembered,
  storeSession,
} from "../services/api";

/**
 * Session réelle : le token JWT (stocké par la page de connexion) est vérifié auprès du backend
 * avec GET /api/auth/me, puis le compte alimente tout le site (rôles, menus, redirections).
 * Avec VITE_DEMO_MODE=true : mode démonstration (sélecteur de rôle, sans connexion).
 */
function ServerSession({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<CurrentUserInput | null>(null);
  const [ready, setReady] = useState(false);

  useEffect(() => {
    let active = true;
    const token = getStoredToken();
    if (!token || isTokenExpired(token)) {
      clearSession();
      setReady(true);
      return;
    }
    fetch(`${API_BASE_URL}/api/auth/me`, { headers: { Authorization: `Bearer ${token}` } })
      .then((response) => {
        if (response.ok) return response.json() as Promise<CurrentUserInput>;
        clearSession(); // token refusé (révoqué, compte supprimé…)
        return null;
      })
      .then((data) => { if (active) setUser(data); })
      .catch(() => {
        // Serveur injoignable : on garde le compte mémorisé à la connexion plutôt que de déconnecter.
        if (active) setUser(getStoredUser());
      })
      .finally(() => { if (active) setReady(true); });
    return () => { active = false; };
  }, []);

  // Renouvellement avant expiration, uniquement tant qu'une session est active.
  useEffect(() => {
    if (!user) return;
    let actif = true;
    let enCours = false;
    async function verifierSession() {
      const token = getStoredToken();
      if (!token || isTokenExpired(token)) {
        clearSession();
        if (actif) setUser(null);
        return;
      }
      if (enCours || tokenExpiration(token) - Date.now() > 5 * 60 * 1000) return;
      enCours = true;
      try {
        const response = await fetch(`${API_BASE_URL}/api/auth/renouveler`, {
          method: "POST", headers: { Authorization: `Bearer ${token}` },
        });
        // Une déconnexion ou une autre session a pu intervenir pendant l'appel.
        if (!actif || getStoredToken() !== token) return;
        if (response.status === 401 || response.status === 403) {
          clearSession();
          setUser(null);
        } else if (response.ok) {
          const data = await response.json() as { token: string; user: CurrentUserInput };
          if (actif && getStoredToken() === token && data.token && data.user) {
            storeSession(data.token, data.user, sessionRemembered());
            setUser(data.user);
          }
        }
      } catch { /* Réessai au prochain intervalle. */ }
      finally { enCours = false; }
    }
    const timer = window.setInterval(verifierSession, 30000);
    void verifierSession();
    return () => { actif = false; window.clearInterval(timer); };
  }, [user]);

  const onSignIn = useCallback((token: string, nextUser: CurrentUserInput, remember: boolean) => {
    storeSession(token, nextUser, remember);
    setUser(nextUser);
    setReady(true);
  }, []);

  const onSignOut = useCallback(async () => {
    const token = getStoredToken();
    try {
      if (token) {
        await fetch(`${API_BASE_URL}/api/auth/logout`, {
          method: "POST",
          headers: { Authorization: `Bearer ${token}` },
        });
      }
    } catch {
      /* hors ligne : la déconnexion locale suffit */
    } finally {
      clearSession();
      setUser(null);
    }
  }, []);

  return (
    <AuthProvider currentUser={user} ready={ready} onSignIn={onSignIn} onSignOut={onSignOut}>
      {children}
    </AuthProvider>
  );
}

export default function Session({ children }: { children: ReactNode }) {
  return DEMO_MODE ? <PreviewSession>{children}</PreviewSession> : <ServerSession>{children}</ServerSession>;
}
