import { ROLES, type Role } from "./roles";
import type { IconName } from "../components/Icon";

export interface NavItem {
  path: string;
  label: string;
  icon: IconName;
  end?: boolean;
  panel?: "messages" | "activity";
}

/** Navigation par rôle : une source unique pour la sidebar et les tableaux de bord. */
export const NAVIGATION: Record<Role, NavItem[]> = {
  [ROLES.DEVELOPPEUR]: [
    { path: "/developpeur", label: "Tableau de bord", icon: "home", end: true },
    { path: "/developpeur/profil/creation", label: "Mon profil", icon: "user" },
    { path: "/developpeur/offres", label: "Rechercher des offres", icon: "search" },
    { path: "/developpeur/candidatures", label: "Mes candidatures", icon: "clipboard" },
    { path: "/developpeur", label: "Messages", icon: "messages", panel: "messages" },
  ],
  [ROLES.ORGANISATION]: [
    { path: "/organisation", label: "Tableau de bord", icon: "home", end: true },
    { path: "/organisation/offres/nouvelle", label: "Publier une offre", icon: "plus" },
    { path: "/organisation/offres", label: "Mes offres", icon: "briefcase", end: true },
    { path: "/organisation/candidatures", label: "Candidatures reçues", icon: "clipboard" },
    { path: "/organisation/developpeurs", label: "Développeurs", icon: "users" },
    { path: "/organisation/matching", label: "Matching", icon: "chart" },
    { path: "/organisation", label: "Messages", icon: "messages", panel: "messages" },
  ],
  [ROLES.ADMINISTRATEUR]: [
    { path: "/administrateur", label: "Tableau de bord", icon: "home", end: true },
    { path: "/administrateur/comptes", label: "Gestion des comptes", icon: "users" },
    { path: "/administrateur/offres", label: "Gestion des offres", icon: "briefcase" },
    {
      path: "/administrateur",
      label: "Supervision de l’activité",
      icon: "activity",
      panel: "activity",
    },
    { path: "/administrateur/statistiques", label: "Statistiques", icon: "chart" },
  ],
};

export function getNavigationForRole(role: Role | null | undefined): NavItem[] {
  return role ? NAVIGATION[role] : [];
}
