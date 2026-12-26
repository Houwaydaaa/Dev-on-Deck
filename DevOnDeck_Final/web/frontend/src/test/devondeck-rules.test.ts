import { describe, expect, it } from "vitest";
import { getHomePath, normalizeRole, ROLES } from "@/features/devondeck/utils/roles";
import { getNavigationForRole } from "@/features/devondeck/utils/navigation";
import { cleanProfile, validateProfile } from "@/features/devondeck/utils/profileValidation";

describe("rôles", () => {
  it("normalise les rôles transmis par le backend", () => {
    expect(normalizeRole("ROLE_DEVELOPPEUR")).toBe(ROLES.DEVELOPPEUR);
    expect(normalizeRole("Organization")).toBe(ROLES.ORGANISATION);
    expect(normalizeRole("admin")).toBe(ROLES.ADMINISTRATEUR);
    expect(normalizeRole("other")).toBeNull();
  });
  it("envoie les utilisateurs sur leur espace", () => {
    expect(getHomePath("developpeur")).toBe("/developpeur");
    expect(getHomePath("organisation")).toBe("/organisation");
    expect(getHomePath("administrateur")).toBe("/administrateur");
    expect(getHomePath(null)).toBe("/acces-refuse");
  });
});

describe("navigation", () => {
  it("chaque rôle a son accueil et ses rubriques", () => {
    for (const role of Object.values(ROLES)) {
      const items = getNavigationForRole(role);
      expect(items[0]?.label).toBe("Tableau de bord");
    }
    expect(
      getNavigationForRole(ROLES.DEVELOPPEUR)
        .slice(1)
        .map((i) => i.label),
    ).toEqual(["Mon profil", "Rechercher des offres", "Mes candidatures", "Messages"]);
    expect(
      getNavigationForRole(ROLES.ORGANISATION)
        .slice(1)
        .map((i) => i.label),
    ).toEqual([
      "Publier une offre",
      "Mes offres",
      "Candidatures reçues",
      "Développeurs",
      "Matching",
      "Messages",
    ]);
    expect(
      getNavigationForRole(ROLES.ADMINISTRATEUR)
        .slice(1)
        .map((i) => i.label),
    ).toEqual([
      "Gestion des comptes",
      "Gestion des offres",
      "Supervision de l’activité",
      "Statistiques",
    ]);
  });
});

describe("validation du profil", () => {
  const valid = {
    nom: "Ben Salem",
    prenom: "Amal",
    titreProfessionnel: "Développeuse web",
    ville: "Bizerte",
    portfolioUrl: "https://github.com/amal",
  };
  it("accepte un profil complet", () => expect(validateProfile(valid)).toEqual({}));
  it("refuse les champs obligatoires manquants", () => {
    const e = validateProfile({});
    expect(e.nom && e.prenom && e.titreProfessionnel && e.ville).toBeTruthy();
  });
  it("refuse une URL dangereuse ou malformée", () => {
    expect(
      validateProfile({ ...valid, portfolioUrl: "javascript:alert(1)" }).portfolioUrl,
    ).toBeTruthy();
    expect(validateProfile({ ...valid, portfolioUrl: "pasunlien" }).portfolioUrl).toBeTruthy();
  });
  it("supprime les espaces superflus", () =>
    expect(cleanProfile({ nom: "  Ben Salem  " }).nom).toBe("Ben Salem"));
});
