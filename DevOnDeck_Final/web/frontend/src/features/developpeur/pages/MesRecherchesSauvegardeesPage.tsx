import { useCallback, useEffect, useState } from "react";
import {
  getRecherchesSauvegardees,
  relancerRecherche,
  supprimerRecherche,
} from "../../devondeck/services/offreService";
import type { RechercheSauvegardee } from "../../devondeck/services/offreService";
import OffreCard from "../../devondeck/offres/OffreCard";
import type { Offre } from "../../devondeck/offres/types";

export default function MesRecherchesSauvegardeesPage() {
  const [recherches, setRecherches] = useState<RechercheSauvegardee[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");
  const [actionEnCours, setActionEnCours] = useState<number | null>(null);
  const [resultats, setResultats] = useState<Offre[]>([]);
  const [rechercheActive, setRechercheActive] = useState<number | null>(null);

  const chargerRecherches = useCallback(async () => {
    setLoading(true);
    setErreur("");

    try {
      const data = await getRecherchesSauvegardees();
      setRecherches(data);
    } catch (e) {
      setErreur(
        e instanceof Error ? e.message : "Impossible de charger vos recherches sauvegardées.",
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void chargerRecherches();
  }, [chargerRecherches]);

  async function relancer(id: number) {
    setActionEnCours(id);
    setErreur("");
    setRechercheActive(id);
    setResultats([]);

    try {
      const data = await relancerRecherche(id, 0, 5);
      setResultats(data.content as Offre[]);
    } catch (e) {
      setErreur(e instanceof Error ? e.message : "Impossible de relancer cette recherche.");
      setRechercheActive(null);
    } finally {
      setActionEnCours(null);
    }
  }

  async function supprimer(id: number) {
    const confirmation = window.confirm(
      "Voulez-vous vraiment supprimer cette recherche sauvegardée ?",
    );

    if (!confirmation) return;

    setActionEnCours(id);
    setErreur("");

    try {
      await supprimerRecherche(id);
      setRecherches((anciennes) => anciennes.filter((recherche) => recherche.id !== id));

      if (rechercheActive === id) {
        setRechercheActive(null);
        setResultats([]);
      }
    } catch (e) {
      setErreur(e instanceof Error ? e.message : "Impossible de supprimer cette recherche.");
    } finally {
      setActionEnCours(null);
    }
  }

  return (
    <div className="page offres-page">
      <div className="page-heading">
        <span className="eyebrow">DEVONDECK</span>
        <h1>Mes recherches sauvegardées</h1>
        <p>
          Retrouvez vos critères de recherche et relancez votre recherche d'offres à tout moment.
        </p>
      </div>

      {loading && (
        <p className="offres-message" role="status">
          Chargement de vos recherches...
        </p>
      )}

      {!loading && erreur && (
        <div className="offres-message offres-message--erreur" role="alert">
          <p>{erreur}</p>
          <button
            type="button"
            className="button button--quiet"
            onClick={() => void chargerRecherches()}
          >
            Réessayer
          </button>
        </div>
      )}

      {!loading && !erreur && recherches.length === 0 && (
        <div className="offres-message">
          <p>Vous n'avez pas encore de recherche sauvegardée.</p>
        </div>
      )}

      {!loading && recherches.length > 0 && (
        <div className="saved-search-list">
          {recherches.map((recherche) => (
            <article className="offre-card" key={recherche.id}>
              <div className="offre-card__head">
                <div>
                  <h3>{recherche.nom}</h3>
                  <p className="offre-card__company">Recherche sauvegardée</p>
                </div>
              </div>

              <div className="offre-card__meta">
                <p>
                  <strong>Mot-clé :</strong> {recherche.motCle || "Tous les mots-clés"}
                </p>
                <p>
                  <strong>Compétence :</strong> {recherche.competence || "Toutes les compétences"}
                </p>
              </div>

              <div className="saved-search-actions">
                <button
                  type="button"
                  className="button button--primary"
                  disabled={actionEnCours !== null}
                  onClick={() => void relancer(recherche.id)}
                >
                  {actionEnCours === recherche.id ? "Chargement..." : "Relancer la recherche"}
                </button>

                <button
                  type="button"
                  className="button button--quiet"
                  disabled={actionEnCours !== null}
                  onClick={() => void supprimer(recherche.id)}
                >
                  {actionEnCours === recherche.id ? "Patientez..." : "Supprimer"}
                </button>
              </div>

              {rechercheActive === recherche.id && (
                <div className="saved-search-results">
                  <h4>Résultats de cette recherche</h4>

                  {resultats.length === 0 ? (
                    <p className="offres-message">Aucune offre trouvée pour cette recherche.</p>
                  ) : (
                    <div className="offres-list">
                      {resultats.map((offre) => (
                        <OffreCard key={offre.id} offre={offre} />
                      ))}
                    </div>
                  )}
                </div>
              )}
            </article>
          ))}
        </div>
      )}
    </div>
  );
}


