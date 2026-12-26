import { describe, expect, it } from "vitest";
import {
  validerConnexion,
  validerDeveloppeur,
  validerOrganisation,
} from "@/features/devondeck/auth/validation";
import { isTokenExpired } from "@/features/devondeck/services/api";

const dev = {
  prenom: "Amal",
  nom: "Ben Salem",
  email: "amal@mail.com",
  adresse: "1 rue X",
  ville: "Tunis",
  region: "Tunis",
  motDePasse: "Motdepasse1",
  confirmation: "Motdepasse1",
};

describe("connexion", () => {
  it("accepte des identifiants complets", () =>
    expect(validerConnexion({ email: "a@b.co", motDePasse: "x" })).toEqual({}));
  it("refuse champs vides et e-mail invalide", () => {
    expect(validerConnexion({ email: "", motDePasse: "" })).toHaveProperty("email");
    expect(validerConnexion({ email: "", motDePasse: "" })).toHaveProperty("motDePasse");
    expect(validerConnexion({ email: "pas-un-mail", motDePasse: "x" }).email).toMatch(/invalide/);
  });
});

describe("inscription développeur", () => {
  it("accepte un formulaire correct", () => expect(validerDeveloppeur(dev)).toEqual({}));
  it("contrôle le mot de passe et sa confirmation", () => {
    expect(
      validerDeveloppeur({ ...dev, motDePasse: "court", confirmation: "court" }).motDePasse,
    ).toMatch(/8 caractères/);
    expect(validerDeveloppeur({ ...dev, confirmation: "autre" }).confirmation).toMatch(
      /identiques/,
    );
  });
  it("refuse un mot de passe sans majuscule", () => {
    expect(
      validerDeveloppeur({ ...dev, motDePasse: "motdepasse1", confirmation: "motdepasse1" })
        .motDePasse,
    ).toMatch(/majuscule/);
  });
  it("exige la région", () =>
    expect(validerDeveloppeur({ ...dev, region: "" }).region).toBeTruthy());
});

describe("inscription organisation", () => {
  const org = {
    nomOrganisation: "Studio",
    prenomContact: "Sam",
    nomContact: "Ali",
    emailContact: "c@o.com",
    adresse: "2 rue Y",
    ville: "Sfax",
    region: "Sfax",
    motDePasse: "Motdepasse1",
    confirmation: "Motdepasse1",
  };
  it("accepte un formulaire correct", () => expect(validerOrganisation(org)).toEqual({}));
  it("refuse un nom d'organisation vide", () =>
    expect(validerOrganisation({ ...org, nomOrganisation: " " }).nomOrganisation).toBeTruthy());
});

describe("jeton JWT", () => {
  const faux = (exp: number) => `x.${btoa(JSON.stringify({ exp })).replace(/=/g, "")}.y`;
  it("détecte l'expiration", () => {
    expect(isTokenExpired(faux(Math.floor(Date.now() / 1000) + 3600))).toBe(false);
    expect(isTokenExpired(faux(Math.floor(Date.now() / 1000) - 10))).toBe(true);
    expect(isTokenExpired("illisible")).toBe(true);
  });
});
