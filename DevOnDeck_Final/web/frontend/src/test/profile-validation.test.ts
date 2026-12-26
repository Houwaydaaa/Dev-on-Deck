import { describe, expect, it } from "vitest";
import {
  EMPTY_PROFILE,
  addAdditionalSkill,
  togglePrimarySkill,
  validateProfile,
} from "../features/devondeck/utils/profileValidation";

describe("profil développeur et compétences", () => {
  it("limite les compétences principales à cinq", () => {
    const selected = ["Java", "Python", "C", "C++", "JavaScript"];
    expect(togglePrimarySkill(selected, "Dart")).toEqual(selected);
    expect(togglePrimarySkill(selected, "Java")).toEqual(["Python", "C", "C++", "JavaScript"]);
  });

  it("refuse les compétences supplémentaires en doublon sans tenir compte de la casse", () => {
    expect(addAdditionalSkill(["React"], " react ")).toEqual(["React"]);
    expect(addAdditionalSkill(["React"], "Docker")).toEqual(["React", "Docker"]);
  });

  it("valide les champs description et biographie", () => {
    const valid = {
      ...EMPTY_PROFILE,
      prenom: "A",
      nom: "B",
      titreProfessionnel: "Dev",
      ville: "Tunis",
      bio: "x".repeat(500),
      description: "x".repeat(2000),
    };
    expect(validateProfile(valid)).toEqual({});
    expect(validateProfile({ ...valid, bio: "x".repeat(501) }).bio).toBeTruthy();
    expect(validateProfile({ ...valid, description: "x".repeat(2001) }).description).toBeTruthy();
  });
});
