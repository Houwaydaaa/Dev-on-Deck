import { useCallback, useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";
import { getMesOffresDashboard, supprimerOffre, type OffreEmploi } from "../../devondeck/services/offreService";
import "../../devondeck/styles/offres.pages.css";

const PAGE_SIZE = 5;

export default function MesOffresPage() {
  const [offres, setOffres] = useState<OffreEmploi[]>([]);
  const [nombreCandidatures, setNombreCandidatures] = useState<Record<number, number>>({});
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [totalElements, setTotalElements] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [deletingId, setDeletingId] = useState<number | null>(null);
  const [message, setMessage] = useState("");

  const chargerOffres = useCallback(async () => {
    setLoading(true);
    setError("");

    try {
      const resultat = await getMesOffresDashboard();
      const debut = page * PAGE_SIZE;
      const offresPage = resultat.slice(debut, debut + PAGE_SIZE);

      setOffres(offresPage.map((item) => item.offre));

      const compteurs: Record<number, number> = {};
      resultat.forEach((item) => {
        compteurs[item.offre.id] = item.nombreCandidatures;
      });

      setNombreCandidatures(compteurs);
      setTotalElements(resultat.length);
      setTotalPages(Math.ceil(resultat.length / PAGE_SIZE));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Impossible de charger vos offres.");
    } finally {
      setLoading(false);
    }
  }, [page]);

  useEffect(() => {
    void chargerOffres();
  }, [chargerOffres]);

  const handleSupprimer = async (offre: OffreEmploi) => {
    const nombre = nombreCandidatures[offre.id] ?? 0;

    const confirmation = window.confirm(
      nombre > 0
        ? `L'offre "${offre.title}" possède ${nombre} candidature(s). Elle sera fermée et les candidatures seront conservées. Voulez-vous continuer ?`
        : `Voulez-vous vraiment supprimer l'offre "${offre.title}" ?`,
    );

    if (!confirmation) return;

    setDeletingId(offre.id);
    setMessage("");
    setError("");

    try {
      await supprimerOffre(offre.id);

      if (nombre > 0) {
        setMessage(
          `L'offre "${offre.title}" a été fermée avec succès. Les candidatures ont été conservées.`,
        );
      } else {
        setMessage(`L'offre "${offre.title}" a été supprimée avec succès.`);
      }

      const resultat = await getMesOffresDashboard();
      const nouveauTotal = resultat.length;
      const nouvellesPages = Math.ceil(nouveauTotal / PAGE_SIZE);

      setTotalElements(nouveauTotal);
      setTotalPages(nouvellesPages);

      if (page > 0 && page >= nouvellesPages) {
        setPage((anciennePage) => Math.max(0, anciennePage - 1));
      } else {
        const debut = page * PAGE_SIZE;

        setOffres(resultat.slice(debut, debut + PAGE_SIZE).map((item) => item.offre));

        const compteurs: Record<number, number> = {};

        resultat.forEach((item) => {
          compteurs[item.offre.id] = item.nombreCandidatures;
        });

        setNombreCandidatures(compteurs);
      }
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : "La suppression a échoué. Vérifiez votre connexion ou vos droits.",
      );
    } finally {
      setDeletingId(null);
    }
  };

  return (
    <main className="offres-page">
      <div className="page-heading">
        <div>
          <h1>Mes offres</h1>
          <p>Gérez vos offres d'emploi et consultez les candidatures reçues.</p>
        </div>

        <div className="offres-actions">
          <Link to="/organisation/offres/nouvelle" className="button button--primary">
            + Publier une offre
          </Link>
        </div>
      </div>

      <div className="offres-summary">
        <p>
          Nombre total d'offres : <strong>{totalElements}</strong>
        </p>
      </div>

      {message && (
        <div className="success-message" role="status">
          {message}
        </div>
      )}

      {error && (
        <div className="error-message" role="alert">
          <p>{error}</p>
          <button
            type="button"
            className="button button--quiet"
            onClick={() => void chargerOffres()}
          >
            Réessayer
          </button>
        </div>
      )}

      {loading ? (
        <p className="offres-loading">Chargement de vos offres...</p>
      ) : offres.length === 0 ? (
        <div className="offres-empty">
          <h2>Aucune offre pour le moment</h2>
          <p>Vous n'avez pas encore publié d'offre d'emploi.</p>
          <Link to="/organisation/offres/nouvelle" className="button button--primary">
            Publier ma première offre
          </Link>
        </div>
      ) : (
        <>
          <div className="offres-list">
            {offres.map((offre) => {
              const nombre = nombreCandidatures[offre.id] ?? 0;

              return (
                <article className="offre-card" key={offre.id}>
                  <div className="offre-card__head">
                    <div>
                      <h2>{offre.title}</h2>
                      <p>{offre.company}</p>
                    </div>
                    <span className="offre-status">{offre.status}</span>
                  </div>

                  <div className="offre-card__details">
                    <p>
                      <strong>Type de contrat :</strong> {offre.contractType}
                    </p>
                    <p>
                      <strong>Localisation :</strong> {offre.location}
                    </p>
                    <p>
                      <strong>Mode de travail :</strong> {offre.workMode}
                    </p>
                    <p>
                      <strong>Description :</strong> {offre.description}
                    </p>
                    <p>
                      <strong>Date limite :</strong> {offre.deadline}
                    </p>
                    <p>
                      <strong>Nombre de candidatures :</strong> {nombre}
                    </p>
                  </div>

                  <div className="offre-actions">
                    <Link
                      to="/organisation/offres/$id/candidatures"
                      params={{ id: String(offre.id) }}
                      className="button button--quiet"
                    >
                      Voir les candidatures
                    </Link>

                    <Link
                      to="/organisation/offres/$id/modifier"
                      params={{ id: String(offre.id) }}
                      className="button button--quiet"
                    >
                      Modifier l'offre
                    </Link>

                    <button
                      type="button"
                      className="button button--danger"
                      onClick={() => void handleSupprimer(offre)}
                      disabled={deletingId !== null}
                    >
                      {deletingId === offre.id
                        ? nombre > 0
                          ? "Fermeture..."
                          : "Suppression..."
                        : nombre > 0
                          ? "Fermer l'offre"
                          : "Supprimer"}
                    </button>
                  </div>
                </article>
              );
            })}
          </div>

          {totalPages > 1 && (
            <div className="offres-pagination">
              <button
                type="button"
                className="button button--quiet"
                disabled={page === 0}
                onClick={() => setPage((anciennePage) => anciennePage - 1)}
              >
                Précédent
              </button>

              <span>
                Page {page + 1} sur {totalPages}
              </span>

              <button
                type="button"
                className="button button--quiet"
                disabled={page >= totalPages - 1}
                onClick={() => setPage((anciennePage) => anciennePage + 1)}
              >
                Suivant
              </button>
            </div>
          )}
        </>
      )}
    </main>
  );
}

