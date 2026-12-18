
import { useCallback, useEffect, useState } from "react";
import {
  getCandidaturesRecues,
  type CandidatureRecue,
} from "../services/offreService";
import "../styles/candidatures-recues.css";

interface CandidaturesRecuesPageProps {
  offreId: number;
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

function afficherStatut(statut: string) {
  switch (statut.toUpperCase()) {
    case "EN_ATTENTE":
      return "En attente";
    case "ACCEPTEE":
      return "Acceptée";
    case "REFUSEE":
      return "Refusée";
    default:
      return statut.replaceAll("_", " ");
  }
}

export default function CandidaturesRecuesPage({
  offreId,
}: CandidaturesRecuesPageProps) {
  const [candidatures, setCandidatures] = useState<CandidatureRecue[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  const chargerCandidatures = useCallback(async () => {
    setLoading(true);
    setErreur("");

    try {
      const resultat = await getCandidaturesRecues(offreId);
      setCandidatures(resultat);
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Impossible de charger les candidatures reçues."
      );
    } finally {
      setLoading(false);
    }
  }, [offreId]);

  useEffect(() => {
    void chargerCandidatures();
  }, [chargerCandidatures]);

  return (
    <div className="page offres-page candidatures-recues-page">
      <div className="page-heading">
        <span className="eyebrow">ESPACE ORGANISATION</span>
        <h1>Candidatures reçues</h1>
        <p>
          Consultez les profils des développeurs ayant postulé à cette offre.
        </p>
      </div>

      {!loading && !erreur && (
        <p className="offres-message">
          {candidatures.length} candidature(s) reçue(s).
        </p>
      )}

      {loading && (
        <p className="offres-message" role="status">
          Chargement des candidatures...
        </p>
      )}

      {!loading && erreur && (
        <div className="offres-message offres-message--erreur" role="alert">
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
          <h3>Aucune candidature reçue</h3>
          <p>
            Aucun développeur n'a encore postulé à cette offre.
          </p>
        </div>
      )}

      {!loading && !erreur && candidatures.length > 0 && (
        <div className="offres-list">
          {candidatures.map((candidature) => {
            const profil = candidature.profil;

            return (
              <article className="offre-card candidat-card" key={candidature.id}>
                <div className="offre-card__head">
                  <div>
                    <h3>
                      {profil.prenom} {profil.nom}
                    </h3>
                    <p className="offre-card__company">
                      {profil.titreProfessionnel || "Profil développeur"}
                    </p>
                  </div>

                  <span className="status-badge">
                    {afficherStatut(candidature.statut)}
                  </span>
                </div>

                {profil.ville && (
                  <p className="offre-card__meta">
                    Ville : {profil.ville}
                  </p>
                )}

                {profil.bio && (
                  <div className="candidat-section">
                    <h4>Biographie</h4>
                    <p>{profil.bio}</p>
                  </div>
                )}

                {profil.description && (
                  <div className="candidat-section">
                    <h4>Description</h4>
                    <p>{profil.description}</p>
                  </div>
                )}

                {profil.competencesPrincipales.length > 0 && (
                  <div className="candidat-section">
                    <h4>Compétences principales</h4>
                    <div className="candidat-tags">
                      {profil.competencesPrincipales.map((competence) => (
                        <span key={competence}>{competence}</span>
                      ))}
                    </div>
                  </div>
                )}

                {profil.competencesSupplementaires.length > 0 && (
                  <div className="candidat-section">
                    <h4>Autres compétences</h4>
                    <div className="candidat-tags">
                      {profil.competencesSupplementaires.map((competence) => (
                        <span key={competence}>{competence}</span>
                      ))}
                    </div>
                  </div>
                )}

                {profil.experiencesProfessionnelles.length > 0 && (
                  <div className="candidat-section">
                    <h4>Expériences professionnelles</h4>

                    {profil.experiencesProfessionnelles.map((experience) => (
                      <div className="candidat-experience" key={experience.id}>
                        <strong>{experience.poste}</strong>
                        <p>{experience.entreprise}</p>
                        <p>
                          {experience.dateDebut} —{" "}
                          {experience.posteActuel
                            ? "Poste actuel"
                            : experience.dateFin || "Non précisée"}
                        </p>
                        {experience.description && (
                          <p>{experience.description}</p>
                        )}
                      </div>
                    ))}
                  </div>
                )}

                {profil.portfolioUrl && (
                  <p className="candidat-portfolio">
                    <a
                      href={profil.portfolioUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                    >
                      Consulter le portfolio
                    </a>
                  </p>
                )}

                <p className="offre-card__meta">
                  Candidature envoyée le {afficherDate(candidature.dateCandidature)}
                </p>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
