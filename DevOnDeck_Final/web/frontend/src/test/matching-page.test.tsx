
import { QueryClient } from "@tanstack/react-query";
import { createRouter } from "@tanstack/react-router";
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import MatchingPage from "@/features/organisation/matching/MatchingPage";
import * as service from "@/features/organisation/matching/matchingService";
import type {
  ClassementMatching,
  MatchingResultat,
} from "@/features/organisation/matching/types";
import { routeTree } from "@/routeTree.gen";

// Remplace Link par un simple lien HTML pendant les tests.
vi.mock("@tanstack/react-router", async (importOriginal) => {
  const original =
    await importOriginal<typeof import("@tanstack/react-router")>();

  return {
    ...original,
    Link: ({
      children,
      to,
      className,
    }: {
      children: React.ReactNode;
      to: string;
      className?: string;
    }) => (
      <a href={to} className={className}>
        {children}
      </a>
    ),
  };
});

// Simule le service Matching sans appeler le vrai backend.
vi.mock("@/features/organisation/matching/matchingService");

// Fabrique une offre de test.
function offre(id: number, title: string) {
  return {
    id,
    title,
    location: "Tunis",
  } as never;
}

// Fabrique un profil développeur pour le classement.
function resultat(
  id: number,
  prenom: string,
  pourcentage: number,
  rang: number,
  communes: string[],
  manquantes: string[],
): MatchingResultat {
  return {
    offreId: 1,
    offreTitre: "Développeur full-stack",
    developpeurId: id,
    prenom,
    nom: "Test",
    titreProfessionnel: "Ingénieure logiciel",
    ville: "Bizerte",
    pourcentage,
    evaluable: true,
    competencesRequises: [...communes, ...manquantes],
    competencesCommunes: communes,
    competencesManquantes: manquantes,
    rang,
  };
}

// Données communes utilisées par les tests.
const CLASSEMENT: ClassementMatching = {
  offreId: 1,
  offreTitre: "Développeur full-stack",
  competencesRequises: ["Java", "React", "SQL", "Python"],
  evaluable: true,
  total: 3,
  developpeurs: [
    resultat(
      10,
      "Amal",
      100,
      1,
      ["Java", "React", "SQL", "Python"],
      [],
    ),
    resultat(
      11,
      "Bilel",
      50,
      2,
      ["Java", "React"],
      ["SQL", "Python"],
    ),
    resultat(
      12,
      "Chaima",
      50,
      2,
      ["Java", "SQL"],
      ["React", "Python"],
    ),
  ],
};

// Attend l'apparition de la liste principale du classement.
// On cible ol.mt-liste pour éviter les listes secondaires imbriquées.
async function attendreClassement(): Promise<HTMLOListElement> {
  await waitFor(() => {
    expect(document.querySelector("ol.mt-liste")).not.toBeNull();
  });

  return document.querySelector("ol.mt-liste") as HTMLOListElement;
}

beforeEach(() => {
  vi.mocked(service.listerMesOffres).mockResolvedValue([
    offre(1, "Développeur full-stack"),
    offre(2, "Data analyst"),
  ]);

  vi.mocked(service.obtenirClassement).mockResolvedValue(CLASSEMENT);
});

afterEach(() => {
  cleanup();
  vi.resetAllMocks();
});

describe("Page Matching", () => {
  it("la route /organisation/matching existe", () => {
    const router = createRouter({
      routeTree,
      context: {
        queryClient: new QueryClient(),
      },
    });

    expect(
      router.matchRoutes("/organisation/matching").at(-1)?.routeId,
    ).toBe("/_app/organisation/matching");
  });

  it("affiche le classement du meilleur au moins bon score", async () => {
    const { container } = render(<MatchingPage />);

    const liste = await attendreClassement();

    expect(service.obtenirClassement).toHaveBeenCalledWith(1);

    // Vérifie l'ordre des développeurs dans le classement.
    const noms = Array.from(liste.querySelectorAll("h3")).map(
      (element) => element.textContent?.trim(),
    );

    expect(noms).toEqual(["Amal Test", "Bilel Test", "Chaima Test"]);

    // Vérifie que les profils sont affichés.
    expect(liste.querySelectorAll("li").length).toBeGreaterThanOrEqual(3);

    // Vérifie la présence du meilleur score.
    expect(liste.textContent).toContain("100");
    expect(container.textContent).toContain("Amal");
  });

  it("recharge le classement quand l'organisation change d'offre", async () => {
    render(<MatchingPage />);

    await attendreClassement();

    // Sélectionne la deuxième offre.
    fireEvent.change(screen.getByRole("combobox"), {
      target: {
        value: "2",
      },
    });

    // Vérifie que le service est rappelé avec l'identifiant de la deuxième offre.
    await waitFor(() => {
      expect(service.obtenirClassement).toHaveBeenCalledWith(2);
    });
  });

  it("ouvre l'analyse détaillée avec l'API de matching unitaire", async () => {
    vi.mocked(service.obtenirMatching).mockResolvedValue(
      CLASSEMENT.developpeurs[1]!,
    );

    render(<MatchingPage />);

    await attendreClassement();

    // Ouvre l'analyse du deuxième développeur.
    const boutonsAnalyse = screen.getAllByRole("button", {
      name: /Voir l'analyse/i,
    });

    fireEvent.click(boutonsAnalyse[1]!);

    const dialogue = await screen.findByRole("dialog");

    // Vérifie l'appel au service avec l'offre 1 et le développeur 11.
    expect(service.obtenirMatching).toHaveBeenCalledWith(1, 11);

    // Vérifie les informations de l'analyse.
    expect(dialogue.textContent).toContain("50");
    expect(dialogue.textContent).toContain("Comp");
  });

  it("affiche un message quand l'organisation n'a aucune offre", async () => {
    vi.mocked(service.listerMesOffres).mockResolvedValue([]);

    const { container } = render(<MatchingPage />);

    // Attend l'affichage du message d'absence d'offre.
    await waitFor(() => {
      expect(container.querySelector(".mt-message")).not.toBeNull();
    });

    const message =
      container.querySelector(".mt-message")?.textContent ?? "";

    expect(message).toContain("offre");

    // Aucun classement ne doit être demandé sans offre.
    expect(service.obtenirClassement).not.toHaveBeenCalled();
  });

  it("affiche l'erreur du serveur et permet de réessayer", async () => {
    vi.mocked(service.obtenirClassement).mockRejectedValueOnce(
      new Error("Cette offre n'appartient pas à votre organisation."),
    );

    render(<MatchingPage />);

    // Attend l'affichage de l'erreur.
    const alerte = await screen.findByRole("alert");

    expect(alerte.textContent).toContain(
      "Cette offre n'appartient pas",
    );

    // Récupère le bouton de réessai directement dans l'alerte.
    const bouton = alerte.querySelector("button");

    expect(bouton).not.toBeNull();

    fireEvent.click(bouton!);

    // Après le nouvel essai, le classement doit apparaître.
    await attendreClassement();

    expect(service.obtenirClassement).toHaveBeenCalledWith(1);
  });

  it("explique qu'une offre sans compétence ne peut pas être classée", async () => {
    vi.mocked(service.obtenirClassement).mockResolvedValue({
      ...CLASSEMENT,
      competencesRequises: [],
      evaluable: false,
      developpeurs: [],
      total: 0,
    });

    const { container } = render(<MatchingPage />);

    // Attend l'affichage du message explicatif.
    await waitFor(() => {
      expect(container.querySelector(".mt-message")).not.toBeNull();
    });

    const contenu = container.textContent?.toLowerCase() ?? "";

    // Vérifie que la page explique pourquoi le matching est impossible.
    expect(contenu).toContain("matching");

    // Aucun appel au service n'est attendu dans ce cas.
    expect(service.obtenirClassement).not.toHaveBeenCalled();
  });

  it("indique quand aucun profil développeur n'existe", async () => {
    vi.mocked(service.obtenirClassement).mockResolvedValue({
      ...CLASSEMENT,
      developpeurs: [],
      total: 0,
    });

    const { container } = render(<MatchingPage />);

    // Attend l'affichage du message d'absence de profils.
    await waitFor(() => {
      expect(container.textContent).toContain("Aucun profil");
    });

    expect(container.textContent).toContain("Aucun profil");
    expect(service.obtenirClassement).toHaveBeenCalledWith(1);
  });
});
