import { useCallback, useEffect, useMemo, useState } from "react";
import OffreCard from "./OffreCard";
import Pagination from "./Pagination";
import SearchBar from "./SearchBar";
import { getToutesLesOffres } from "./offreService";
import type { Offre } from "./types";

const OFFRES_PAR_PAGE = 3;

/** Rubrique « Rechercher des offres » de l'espace développeur. */
export default function OffresPage() {
  const [offres, setOffres] = useState<Offre[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");
  const [page, setPage] = useState(1);
  const [recherche, setRecherche] = useState("");

  const charger = useCallback(async () => {
    setLoading(true);
    setErreur("");
    try {
      setOffres(await getToutesLesOffres());
    } catch (e) {
      setErreur(e instanceof Error ? e.message : "Impossible de charger les offres.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void charger();
  }, [charger]);

  const filtrees = useMemo(() => {
    if (!recherche) return offres;
    return offres.filter((o) =>
      [o.title, o.company, o.contractType, o.location, o.description, ...o.skills]
        .some((valeur) => (valeur || "").toLowerCase().includes(recherche)),
    );
  }, [offres, recherche]);

  const totalPages = Math.ceil(filtrees.length / OFFRES_PAR_PAGE);
  const debut = (page - 1) * OFFRES_PAR_PAGE;
  const courantes = filtrees.slice(debut, debut + OFFRES_PAR_PAGE);

  function rechercher(terme: string) {
    setRecherche(terme.toLowerCase().trim());
    setPage(1);
  }

  return (
    <div className="page offres-page">
      <div className="page-heading">
        <span className="eyebrow">DEVONDECK</span>
        <h1>Découvrez nos offres d’emploi</h1>
        <p>Trouvez l’opportunité qui correspond à vos compétences.</p>
      </div>

      <SearchBar onSearch={rechercher} />

      {loading && <p className="offres-message" role="status">Chargement des offres...</p>}

      {!loading && erreur && (
        <div className="offres-message offres-message--erreur" role="alert">
          <p>{erreur}</p>
          <button type="button" className="button button--quiet" onClick={() => void charger()}>Réessayer</button>
        </div>
      )}

      {!loading && !erreur && offres.length === 0 && (
        <p className="offres-message">Aucune offre disponible pour le moment.</p>
      )}

      {!loading && !erreur && offres.length > 0 && filtrees.length === 0 && (
        <p className="offres-message">Aucune offre ne correspond à votre recherche.</p>
      )}

      {!loading && !erreur && courantes.length > 0 && (
        <>
          <div className="offres-list">
            {courantes.map((offre) => <OffreCard key={offre.id} offre={offre} />)}
          </div>
          {totalPages > 1 && <Pagination currentPage={page} totalPages={totalPages} onPageChange={setPage} />}
        </>
      )}
    </div>
  );
}
