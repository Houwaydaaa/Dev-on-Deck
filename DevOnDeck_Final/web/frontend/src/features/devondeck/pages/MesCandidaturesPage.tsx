
import { useCallback, useEffect, useState } from "react";
import {
  getMesCandidatures,
} from "../offres/offreService";
import type { Candidature } from "../offres/types";

function afficherStatut(statut: string) {
  switch (statut.toUpperCase()) {
    case "EN_ATTENTE":
      return {
        label: "En attente",
        classe: "status-badge--pending",
      };

    case "ACCEPTEE":
      return {
        label: "Acceptée",
        classe: "status-badge--accepted",
      };

    case "REFUSEE":
      return {
        label: "Refusée",
        classe: "status-badge--rejected",
      };

    default:
      return {
        label: statut.replaceAll("_", " "),
        classe: "",
      };
  }
}

function afficherDate(date: string) {
  const valeur = new Date(date);

  if (Number.isNaN(valeur.getTime())) {
    return "Date non disponible";
  }

  return new Intl.DateTimeFormat("fr-FR", {
    day: "2-digit",
    month: "long",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  }).format(valeur);
}

export default function MesCandidaturesPage() {
  const [candidatures, setCandidatures] = useState<Candidature[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  const chargerCandidatures = useCallback(async () => {
    setLoading(true);
    setErreur("");

    try {
      const resultat = await getMesCandidatures();
      setCandidatures(resultat);
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Impossible de charger vos candidatures."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void chargerCandidatures();
  }, [chargerCandidatures]);

  return (
    <div className="page offres-page">
      <div className="page-heading">
        <span className="eyebrow">ESPACE DÉVELOPPEUR</span>
        <h1>Mes candidatures</h1>
        <p>
          Retrouvez les offres auxquelles vous avez postulé
          et suivez l'évolution de vos candidatures.
        </p>
      </div>

      {!loading && !erreur && (
        <p className="offres-message">
          {candidatures.length} candidature(s) envoyée(s).
        </p>
      )}

      {loading && (
        <p className="offres-message" role="status">
          Chargement de vos candidatures...
        </p>
      )}

      {!loading && erreur && (
        <div
          className="offres-message offres-message--erreur"
          role="alert"
        >
          <p>{erreur}</p>

          <button
            type="button"
            className="button button--quiet"
            onClick={() => void chargerCandidatures()}
          >
            Réessayer
          </button>
        </div>
      )}

      {!loading && !erreur && candidatures.length === 0 && (
        <div className="offres-message">
          <h3>Aucune candidature pour le moment</h3>
          <p>
            Vous n'avez pas encore postulé à une offre d'emploi.
            Consultez les offres disponibles pour trouver une opportunité.
          </p>
        </div>
      )}

      {!loading && !erreur && candidatures.length > 0 && (
        <div className="offres-list">
          {candidatures.map((candidature) => {
            const statut = afficherStatut(candidature.statut);

            return (
              <article
                className="offre-card"
                key={candidature.id}
              >
                <div className="offre-card__head">
                  <div>
                    <h3>{candidature.titreOffre}</h3>
                    <p className="offre-card__company">
                      Offre n° {candidature.offreEmploiId}
                    </p>
                  </div>

                  <span
                    className={`status-badge ${statut.classe}`}
                  >
                    {statut.label}
                  </span>
                </div>

                <p className="offre-card__meta">
                  Candidature envoyée le{" "}
                  {afficherDate(candidature.dateCandidature)}
                </p>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
