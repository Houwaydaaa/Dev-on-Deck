export const ROLES = Object.freeze({
  DEVELOPPEUR: "developpeur",
  ORGANISATION: "organisation",
  ADMINISTRATEUR: "administrateur",
} as const);

export type Role = (typeof ROLES)[keyof typeof ROLES];

export const ROLE_LABELS: Record<Role, string> = {
  developpeur: "Développeur",
  organisation: "Organisation",
  administrateur: "Administrateur",
};

/** Adapte les libellés habituels d'une API à une valeur interne stable. */
export function normalizeRole(role: unknown): Role | null {
  if (typeof role !== "string") return null;
  const key = role
    .toLowerCase()
    .trim()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/^role[_-]/, "");
  if (["developpeur", "developer", "dev"].includes(key)) return ROLES.DEVELOPPEUR;
  if (["organisation", "organization", "entreprise", "org"].includes(key))
    return ROLES.ORGANISATION;
  if (["admin", "administrateur", "administrator"].includes(key)) return ROLES.ADMINISTRATEUR;
  return null;
}

export function getHomePath(role: unknown): string {
  switch (normalizeRole(role)) {
    case ROLES.DEVELOPPEUR:
      return "/developpeur";
    case ROLES.ORGANISATION:
      return "/organisation";
    case ROLES.ADMINISTRATEUR:
      return "/administrateur";
    default:
      return "/acces-refuse";
  }
}
