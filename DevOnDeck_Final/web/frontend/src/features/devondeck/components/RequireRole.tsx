import { Navigate } from "@tanstack/react-router";
import type { ReactNode } from "react";
import { useAuth } from "../context/AuthContext";
import { normalizeRole, type Role } from "../utils/roles";

// Garde d'interface : le backend vérifie aussi les permissions sur les API.
// Non connecté -> page de connexion ; connecté avec un autre rôle -> accès refusé.
export default function RequireRole({ role, children }: { role: Role; children: ReactNode }) {
  const { user, ready } = useAuth();
  if (!ready) return null;
  if (!user) return <Navigate to="/connexion" replace />;
  if (normalizeRole(user.role) !== normalizeRole(role))
    return <Navigate to="/acces-refuse" replace />;
  return <>{children}</>;
}
