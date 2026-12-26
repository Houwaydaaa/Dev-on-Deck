
import { useCallback, useEffect, useState } from "react";

import PublicHeader from "../components/PublicHeader";
import OffreCard from "./OffreCard";
import Pagination from "./Pagination";
import SearchBar from "./SearchBar";

import {
  rechercherOffres,
  sauvegarderRecherche,
} from "../services/offreService";

import type { Offre, PageOffres } from "./types";

const OFFRES_PAR_PAGE = 3;

/** Permet de distinguer la page publique de celle de l'espace développeur. */
interface Props {
  publicMode?: boolean;
}

/**
 * Convertit une valeur reçue de l'API en texte.
 * Évite d'afficher undefined dans les cartes.
 */
function texte(valeur: unknown): string {
  return valeur === null || valeur === undefined ? "" : String(valeur);
}

/**
 * Convertit les compétences, missions, profils et avantages en tableaux.
 * Le backend peut les envoyer sous forme de texte séparé par des retours à la ligne.
 */
function liste(valeur: unknown): string[] {
  if (Array.isArray(valeur)) {
    return valeur.map((element) => texte(element)).filter(Boolean);
  }

  if (typeof valeur === "string") {
    return valeur
      .split(/\r?\n/)
      .map((element) => element.trim())
      .filter(Boolean);
  }

  return [];
}

/**
 * Adapte une offre du backend (noms français) au format utilisé par React.
 */
function convertirOffre(donnee: unknown): Offre {
  const offre = (donnee ?? {}) as Record<string, unknown>;

  return {
    id: Number(offre["id"] ?? 0),
    title: texte(offre["title"] ?? offre["titre"]),
    description: texte(
      offre["description"] ?? offre["descriptionCourte"],
    ),
    details: texte(
      offre["details"] ?? offre["descriptionDetaillee"],
    ),
    company: texte(offre["company"] ?? offre["entreprise"]),
    companyDescription: texte(
      offre["companyDescription"] ?? offre["descriptionEntreprise"],
    ),
    location: texte(offre["location"] ?? offre["lieu"]),
    contractType: texte(
      offre["contractType"] ?? offre["typeContrat"],
    ),
    workMode: texte(
      offre["workMode"] ?? offre["modeTravail"],
    ),
    duration: texte(offre["duration"] ?? offre["duree"]),
    experience: texte(offre["experience"]),
    salary: texte(offre["salary"] ?? offre["salaire"]),
    status: texte(offre["status"] ?? offre["statut"]),
    publishedDate: texte(
      offre["publishedDate"] ?? offre["datePublication"],
    ),
    deadline: texte(
      offre["deadline"] ?? offre["dateLimite"],
    ),
    skills: liste(offre["skills"] ?? offre["competences"]),
    missions: liste(offre["missions"]),
    profile: liste(offre["profile"] ?? offre["profilRecherche"]),
    advantages: liste(offre["advantages"] ?? offre["avantages"]),
  };
}

/** Rubrique « Rechercher des offres » de DevOnDeck. */
export default function OffresPage({ publicMode = false }: Props) {
  const [resultat, setResultat] = useState<PageOffres | null>(null);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");
  const [page, setPage] = useState(0);
  const [recherche, setRecherche] = useState("");
  const [competence, setCompetence] = useState("");

  const [sauvegardeEnCours, setSauvegardeEnCours] = useState(false);
  const [messageSauvegarde, setMessageSauvegarde] = useState("");
  const [erreurSauvegarde, setErreurSauvegarde] = useState("");

  // Charge les offres selon les critères de recherche et la pagination.
  const charger = useCallback(async () => {
    setLoading(true);
    setErreur("");

    try {
      const data = await rechercherOffres({
        motCle: recherche,
        competence,
        page,
        size: OFFRES_PAR_PAGE,
      });

      // Adapte les propriétés renvoyées par le backend.
      const offresConverties = Array.isArray(data["content"])
        ? data["content"].map((offre) => convertirOffre(offre))
        : [];

      // Gère les différentes propriétés possibles de pagination.
      const pagination = data as unknown as Record<string, unknown>;

      setResultat({
        content: offresConverties,
        number: Number(pagination["page"] ?? pagination["number"] ?? page),
        size: Number(pagination["size"] ?? OFFRES_PAR_PAGE),
        totalElements: Number(
          pagination["totalElements"] ?? offresConverties.length,
        ),
        totalPages: Number(pagination["totalPages"] ?? 1),
        last: Boolean(pagination["last"] ?? true),
      });
    } catch (e) {
      setErreur(
        e instanceof Error
          ? e.message
          : "Impossible de charger les offres.",
      );
    } finally {
      setLoading(false);
    }
  }, [page, recherche, competence]);

  // Recharge les offres lorsque les critères ou la page changent.
  useEffect(() => {
    void charger();
  }, [charger]);

  // Met à jour les critères de recherche.
  function rechercher(motCle: string, competenceRecherchee: string) {
    setRecherche(motCle);
    setCompetence(competenceRecherchee);
    setPage(0);
    setMessageSauvegarde("");
    setErreurSauvegarde("");
  }

  // La sauvegarde est réservée à l'espace développeur connecté.
  async function sauvegarder() {
    const nom = window.prompt(
      "Donnez un nom à cette recherche :",
      recherche || competence || "Ma recherche",
    );

    if (nom === null) return;

    if (!nom.trim()) {
      setErreurSauvegarde("Le nom de la recherche est obligatoire.");
      setMessageSauvegarde("");
      return;
    }

    setSauvegardeEnCours(true);
    setErreurSauvegarde("");
    setMessageSauvegarde("");

    try {
      await sauvegarderRecherche({
        nom: nom.trim(),
        motCle: recherche,
        competence,
      });

      setMessageSauvegarde(
        "Votre recherche a été sauvegardée avec succès.",
      );
    } catch (e) {
      setErreurSauvegarde(
        e instanceof Error
          ? e.message
          : "Impossible de sauvegarder cette recherche.",
      );
    } finally {
      setSauvegardeEnCours(false);
    }
  }

  const offres = resultat?.content ?? [];
  const totalPages = resultat?.totalPages ?? 0;
  const totalElements = resultat?.totalElements ?? 0;

  return (
    <>
      {/* Header public : accueil et bouton rejoindre la plateforme. */}
      {publicMode && <PublicHeader />}

      <div className="page offres-page">
        {/* Présentation de la page. */}
        <div className="page-heading">
          <span className="eyebrow">DEVONDECK</span>
          <h1>Découvrez nos offres d'emploi</h1>
          <p>
            Trouvez l'opportunité qui correspond à vos compétences.
          </p>
        </div>

        {/* Barre de recherche des offres. */}
        <SearchBar onSearch={rechercher} />

        {/* Le visiteur peut rechercher, mais pas sauvegarder sa recherche. */}
        {!publicMode && (recherche || competence) && (
          <div className="saved-search-action">
            <button
              type="button"
              className="button button--primary"
              onClick={() => void sauvegarder()}
              disabled={sauvegardeEnCours}
            >
              {sauvegardeEnCours
                ? "Sauvegarde en cours..."
                : "Sauvegarder ma recherche"}
            </button>
          </div>
        )}

        {!publicMode && messageSauvegarde && (
          <p className="offres-message" role="status">
            {messageSauvegarde}
          </p>
        )}

        {!publicMode && erreurSauvegarde && (
          <p className="offres-message offres-message--erreur" role="alert">
            {erreurSauvegarde}
          </p>
        )}

        {/* État de chargement. */}
        {loading && (
          <p className="offres-message" role="status">
            Chargement des offres...
          </p>
        )}

        {/* Erreur avec possibilité de réessayer. */}
        {!loading && erreur && (
          <div className="offres-message offres-message--erreur" role="alert">
            <p>{erreur}</p>
            <button
              type="button"
              className="button button--quiet"
              onClick={() => void charger()}
            >
              Réessayer
            </button>
          </div>
        )}

        {/* Aucun résultat. */}
        {!loading && !erreur && totalElements === 0 && (
          <p className="offres-message">
            {recherche || competence
              ? "Aucune offre ne correspond à vos critères de recherche."
              : "Aucune offre disponible pour le moment."}
          </p>
        )}

        {/* Liste des offres et pagination. */}
        {!loading && !erreur && offres.length > 0 && (
          <>
            <div className="offres-list">
              {offres.map((offre) => (
                <OffreCard
                  key={offre.id}
                  offre={offre}
                  publicMode={publicMode}
                />
              ))}
            </div>

            {totalPages > 1 && (
              <Pagination
                currentPage={page + 1}
                totalPages={totalPages}
                onPageChange={(nouvellePage) => setPage(nouvellePage - 1)}
              />
            )}
          </>
        )}
      </div>
    </>
  );
}
