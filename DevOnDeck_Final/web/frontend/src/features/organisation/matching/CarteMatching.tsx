import { Link } from "@tanstack/react-router";
import JaugeMatching from "./JaugeMatching";
import { LIBELLES_NIVEAU, initiales, niveauMatching, pourcentageBorne } from "./matchingUtils";
import type { MatchingResultat } from "./types";

interface CarteMatchingProps {
  developpeur: MatchingResultat;
  exAequo: boolean;
  onAnalyser: (developpeur: MatchingResultat) => void;
}

/** Une ligne du classement : rang, identité, score, compétences et actions. */
export default function CarteMatching({
  developpeur: dev,
  exAequo,
  onAnalyser,
}: CarteMatchingProps) {
  const pourcentage = pourcentageBorne(dev.pourcentage);
  const niveau = niveauMatching(pourcentage);
  const nomComplet = `${dev.prenom} ${dev.nom}`.trim() || "Développeur";
  const requises = dev.competencesRequises.length;
  const podium = dev.rang != null && dev.rang <= 3;

  return (
    <li className={`mt-carte mt-carte--${niveau}${podium ? ` mt-carte--podium-${dev.rang}` : ""}`}>
      <div className="mt-rang" title="Rang dans le classement">
        <span className="mt-cache">Rang </span>
        <span className="mt-rang-numero">{dev.rang ?? "—"}</span>
        {exAequo && <span className="mt-rang-ex">ex æquo</span>}
      </div>

      <div className="mt-corps">
        <div className="mt-identite">
          <div className="mt-avatar" aria-hidden="true">
            {initiales(dev.prenom, dev.nom)}
          </div>
          <div>
            <h3 className="mt-nom">{nomComplet}</h3>
            <p className="mt-sous-titre">
              {dev.titreProfessionnel || "Développeur"}
              {dev.ville ? <span className="mt-ville">{dev.ville}</span> : null}
            </p>
          </div>
        </div>

        {dev.evaluable && (
          <>
            <div
              className="mt-barre"
              role="progressbar"
              aria-label={`Compétences requises possédées par ${nomComplet}`}
              aria-valuemin={0}
              aria-valuemax={100}
              aria-valuenow={pourcentage}
            >
              <span style={{ width: `${pourcentage}%` }} />
            </div>
            <p className="mt-compte">
              {dev.competencesCommunes.length} compétence(s) sur {requises} demandée(s)
            </p>

            <ul className="mt-badges" aria-label="Compétences demandées par l'offre">
              {dev.competencesCommunes.map((competence) => (
                <li key={`ok-${competence}`} className="mt-badge mt-badge--ok">
                  <span className="mt-cache">Possédée : </span>
                  {competence}
                </li>
              ))}
              {dev.competencesManquantes.map((competence) => (
                <li key={`ko-${competence}`} className="mt-badge mt-badge--manque">
                  <span className="mt-cache">Manquante : </span>
                  {competence}
                </li>
              ))}
            </ul>
          </>
        )}

        <div className="mt-actions">
          <button type="button" className="mt-bouton" onClick={() => onAnalyser(dev)}>
            Voir l'analyse
          </button>
          <Link
            className="mt-lien"
            to="/organisation/developpeurs/$id"
            params={{ id: String(dev.developpeurId) }}
          >
            Consulter le profil
          </Link>
        </div>
      </div>

      <div className="mt-score">
        <JaugeMatching valeur={pourcentage} etiquette={nomComplet} />
        <p className="mt-niveau">{LIBELLES_NIVEAU[niveau]}</p>
      </div>
    </li>
  );
}

