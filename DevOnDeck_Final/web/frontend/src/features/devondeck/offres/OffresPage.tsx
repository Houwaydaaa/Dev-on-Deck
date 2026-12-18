
import { useCallback, useEffect, useState } from "react";
import OffreCard from "./OffreCard";
import Pagination from "./Pagination";
import SearchBar from "./SearchBar";
import { rechercherOffres } from "../services/offreService";
import type { Offre, PageOffres } from "./types";

const OFFRES_PAR_PAGE = 3;

/** Rubrique « Rechercher des offres » de l'espace développeur. */
export default function OffresPage() {
  const [resultat, setResultat] = useState<PageOffres | null>(null);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");
  const [page, setPage] = useState(0);
  const [recherche, setRecherche] = useState("");
  const [competence, setCompetence] = useState("");

  const charger = useCallback(async () => {
    setLoading(true);
    setErreur("");

    try {
      const data = await rechercherOffres({
        motCle: recherche,
        competence: competence,
        page,
        size: OFFRES_PAR_PAGE,
      });

      setResultat({
        content: data.content as Offre[],
        number: data.page,
        size: data.size,
        totalElements: data.totalElements,
        totalPages: data.totalPages,
        last: data.last,
      });
    } catch (e) {
      setErreur(
        e instanceof Error
          ? e.message
          : "Impossible de charger les offres."
      );
    } finally {
      setLoading(false);
    }
  }, [page, recherche, competence]);

  useEffect(() => {
    void charger();
  }, [charger]);

  function rechercher(motCle: string, competenceRecherchee: string) {
    setRecherche(motCle);
    setCompetence(competenceRecherchee);
    setPage(0);
  }

  const offres = resultat?.content ?? [];
  const totalPages = resultat?.totalPages ?? 0;
  const totalElements = resultat?.totalElements ?? 0;

  return (
    <div className="page offres-page">
      <div className="page-heading">
        <span className="eyebrow">DEVONDECK</span>
        <h1>Découvrez nos offres d’emploi</h1>
        <p>Trouvez l’opportunité qui correspond à vos compétences.</p>
      </div>

      <SearchBar onSearch={rechercher} />

      {loading && (
        <p className="offres-message" role="status">
          Chargement des offres...
        </p>
      )}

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

      {!loading && !erreur && totalElements === 0 && (
        <p className="offres-message">
          {recherche || competence
            ? "Aucune offre ne correspond à vos critères de recherche."
            : "Aucune offre disponible pour le moment."}
        </p>
      )}

      {!loading && !erreur && offres.length > 0 && (
        <>
          <div className="offres-list">
            {offres.map((offre) => (
              <OffreCard key={offre.id} offre={offre} />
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
  );
}
