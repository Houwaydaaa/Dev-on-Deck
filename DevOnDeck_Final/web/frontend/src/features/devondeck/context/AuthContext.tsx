import { createContext, useContext, useMemo, type ReactNode } from "react";
import { normalizeRole, type Role } from "../utils/roles";

export interface AuthUser {
  id: string;
  role: Role;
  email: string;
  displayName: string;
  ville: string;
  nom: string;
  prenom: string;
}

export interface CurrentUserInput {
  id?: string | number;
  _id?: string | number;
  role?: string;
  email?: string;
  displayName?: string;
  prenom?: string;
  ville?: string;
  nom?: string;
}

interface AuthValue {
  user: AuthUser | null;
  ready: boolean;
  /** Enregistre la session reçue de POST /api/auth/login. */
  signIn: (token: string, user: CurrentUserInput, remember: boolean) => void;
  /** Révoque le token côté serveur puis vide la session locale. */
  signOut: () => Promise<void>;
}

const AuthContext = createContext<AuthValue | null>(null);

export function AuthProvider({
  children,
  currentUser = null,
  ready = true,
  onSignIn,
  onSignOut,
}: {
  children: ReactNode;
  currentUser?: CurrentUserInput | null;
  ready?: boolean;
  onSignIn?: (token: string, user: CurrentUserInput, remember: boolean) => void;
  onSignOut?: () => Promise<void> | void;
}) {
  const user = useMemo<AuthUser | null>(() => {
    const role = normalizeRole(currentUser?.role);
    const id = currentUser?.id ?? currentUser?._id;
    if (!role || id === undefined || !currentUser) return null;
    return {
      id: String(id),
      role,
      email: String(currentUser.email ?? ""),
      displayName: String(currentUser.displayName ?? currentUser.prenom ?? currentUser.nom ?? ""),
      ville: String(currentUser.ville ?? ""),
      nom: String(currentUser.nom ?? ""),
      prenom: String(currentUser.prenom ?? ""),
    };
  }, [currentUser]);

  const value = useMemo<AuthValue>(
    () => ({
      user,
      ready,
      signIn: (token, nextUser, remember) => onSignIn?.(token, nextUser, remember),
      signOut: async () => {
        await onSignOut?.();
      },
    }),
    [user, ready, onSignIn, onSignOut],
  );
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const value = useContext(AuthContext);
  if (!value) throw new Error("AuthProvider manquant : entourer l'application de <Session>.");
  return value;
}
