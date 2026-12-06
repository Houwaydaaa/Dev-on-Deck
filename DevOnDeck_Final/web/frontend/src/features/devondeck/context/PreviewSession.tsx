import { useEffect, useMemo, useState, type ReactNode } from "react";
import { useLocation, useNavigate } from "@tanstack/react-router";
import { AuthProvider, type CurrentUserInput } from "./AuthContext";
import { getHomePath, normalizeRole, ROLES, ROLE_LABELS, type Role } from "../utils/roles";

// UNIQUEMENT pour lancer la maquette sans module de connexion.
// Ce composant n'inscrit personne, ne gère aucun mot de passe et n'émet aucun JWT.
const DEMO_ROLES: Role[] = [ROLES.DEVELOPPEUR, ROLES.ORGANISATION, ROLES.ADMINISTRATEUR];
const DEMO_USERS: Record<Role, CurrentUserInput> = {
  developpeur: { id: "demo-dev", role: ROLES.DEVELOPPEUR, email: "developpeur@demo.test", displayName: "Alex", prenom: "Alex", nom: "Martin", ville: "Tunis" },
  organisation: { id: "demo-org", role: ROLES.ORGANISATION, email: "contact@demo.test", displayName: "Studio Digital" },
  administrateur: { id: "demo-admin", role: ROLES.ADMINISTRATEUR, email: "administrateur@demo.test", displayName: "Administrateur" },
};
const STORAGE_KEY = "devondeck_demo_role";

export default function PreviewSession({ children }: { children: ReactNode }) {
  const navigate = useNavigate();
  const search = useLocation({ select: (l) => l.searchStr });
  const requestedRole = normalizeRole(new URLSearchParams(search).get("role"));
  const [role, setRole] = useState<Role | null>(null);

  // Lecture du stockage après l'hydratation pour éviter un décalage serveur/navigateur.
  useEffect(() => {
    let stored: Role | null = null;
    try { stored = normalizeRole(sessionStorage.getItem(STORAGE_KEY)); } catch { /* sans stockage */ }
    setRole((current) => requestedRole || current || stored || ROLES.DEVELOPPEUR);
  }, [requestedRole]);

  useEffect(() => {
    if (!role) return;
    try { sessionStorage.setItem(STORAGE_KEY, role); } catch { /* sans stockage */ }
  }, [role]);

  const effectiveRole = role;
  const currentUser = useMemo(() => (effectiveRole ? DEMO_USERS[effectiveRole] : null), [effectiveRole]);

  const [switching, setSwitching] = useState(false);

  // Pendant le changement de rôle, les gardes attendent pour ne pas rediriger la page quittée.
  function switchRole(nextRole: Role) {
    setSwitching(true);
    setRole(nextRole);
    void navigate({ to: getHomePath(nextRole) as "/" }).finally(() => setSwitching(false));
  }

  return (
    <AuthProvider currentUser={currentUser} ready={Boolean(effectiveRole) && !switching}>
      {children}
      <div className="demo-switcher">
        <label className="demo-switcher-label" htmlFor="demo-role">Mode démo <span>Outil de développement</span></label>
        <select id="demo-role" className="demo-switcher-select" aria-label="Choisir un rôle de démonstration" value={effectiveRole || ROLES.DEVELOPPEUR} onChange={(event) => switchRole(event.target.value as Role)}>
          {DEMO_ROLES.map((r) => <option key={r} value={r}>{ROLE_LABELS[r]}</option>)}
        </select>
      </div>
    </AuthProvider>
  );
}
