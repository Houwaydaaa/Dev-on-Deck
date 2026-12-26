import { describe, expect, it } from "vitest";

import {
  expliquerCalcul,
  initiales,
  libelleRang,
  niveauMatching,
  pourcentageBorne,
  rangsExAequo,
} from "@/features/organisation/matching/matchingUtils";
import type { MatchingResultat } from "@/features/organisation/matching/types";

function dev(id: number, pourcentage: number, rang: number): MatchingResultat {
  return {
    offreId: 1,
    offreTitre: "Offre",
    developpeurId: id,
    prenom: "Prénom",
    nom: `Nom${id}`,
    titreProfessionnel: "Développeur",
    ville: "Tunis",
    pourcentage,
    evaluable: true,
    competencesRequises: ["Java"],
    competencesCommunes: [],
    competencesManquantes: [],
    rang,
  };
}

describe("Matching : affichage du pourcentage", () => {
  it("borne le pourcentage entre 0 et 100", () => {
    expect(pourcentageBorne(75.4)).toBe(75);
    expect(pourcentageBorne(140)).toBe(100);
    expect(pourcentageBorne(-5)).toBe(0);
    expect(pourcentageBorne(null)).toBe(0);
    expect(pourcentageBorne(Number.NaN)).toBe(0);
  });

  it("classe le niveau d'un profil selon son score", () => {
    expect(niveauMatching(100)).toBe("excellent");
    expect(niveauMatching(80)).toBe("excellent");
    expect(niveauMatching(79)).toBe("bon");
    expect(niveauMatching(60)).toBe("bon");
    expect(niveauMatching(59)).toBe("partiel");
    expect(niveauMatching(40)).toBe("partiel");
    expect(niveauMatching(39)).toBe("faible");
    expect(niveauMatching(0)).toBe("faible");
  });

  it("calcule les initiales de l'avatar", () => {
    expect(initiales("lamis", "ben said")).toBe("LB");
    expect(initiales("Amal", "")).toBe("A");
    expect(initiales(null, undefined)).toBe("?");
  });

  it("explique le calcul avec les vrais nombres", () => {
    expect(
      expliquerCalcul({
        evaluable: true,
        pourcentage: 75,
        competencesRequises: ["Java", "React", "SQL", "Python"],
        competencesCommunes: ["Java", "React", "SQL"],
      }),
    ).toBe("3 compétence(s) commune(s) ÷ 4 requise(s) × 100 = 75 %");
    expect(
      expliquerCalcul({
        evaluable: false,
        pourcentage: 0,
        competencesRequises: [],
        competencesCommunes: [],
      }),
    ).toContain("aucune compétence requise");
  });
});

describe("Matching : égalités dans le classement", () => {
  it("repère les rangs partagés par plusieurs développeurs", () => {
    const classement = [dev(1, 80, 1), dev(2, 80, 1), dev(3, 50, 3)];
    expect([...rangsExAequo(classement)]).toEqual([1]);
    expect(rangsExAequo([dev(1, 80, 1), dev(2, 50, 2)]).size).toBe(0);
  });

  it("écrit le libellé du rang", () => {
    expect(libelleRang(1, false)).toBe("1");
    expect(libelleRang(1, true)).toBe("1 ex æquo");
    expect(libelleRang(null, false)).toBe("—");
  });
});

