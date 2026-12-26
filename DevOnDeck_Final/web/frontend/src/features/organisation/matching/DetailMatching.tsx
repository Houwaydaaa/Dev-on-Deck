import { Link } from "@tanstack/react-router";
import { useCallback, useEffect, useRef, useState } from "react";
import JaugeMatching from "./JaugeMatching";
import { LIBELLES_NIVEAU, expliquerCalcul, initiales, niveauMatching } from "./matchingUtils";
import { obtenirMatching } from "./matchingService";
import type { MatchingResultat } from "./types";

interface DetailMatchingProps {
  offreId: number;
  developpeur: MatchingResultat;
  onFermer: () => void;
}

/** Analyse détaillée d'un développeur : appelle GET /api/matching (US-26). */
export default function DetailMatching({ offreId, developpeur, onFermer }: DetailMatchingProps) {
  const [resultat, setResultat] = useState<MatchingResultat | null>(null);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);
  const boutonFermer = useRef<HTMLButtonElement>(null);

  const charger = useCallback(async () => {
    setChargement(true);
    setErreur("");
    try {
      setResultat(await obtenirMatching(offreId, developpeur.developpeurId));
    } catch (error) {
      setErreur(error instanceof Error ? error.message : "Impossible de calculer le matching.");
    } finally {
      setChargement(false);
    }
  }, [offreId, developpeur.developpeurId]);

  useEffect(() => {
    void charger();
  }, [charger]);

  useEffect(() => {
    boutonFermer.current?.focus();
    const surTouche = (event: KeyboardEvent) => {
      if (event.key === "Escape") onFermer();
    };
    window.addEventListener("keydown", surTouche);
    return () => window.removeEventListener("keydown", surTouche);
  }, [onFermer]);

  const nomComplet = `${developpeur.prenom} ${developpeur.nom}`.trim() || "Développeur";

  return (
    <div className="mt-voile" onClick={onFermer}>
      <section
        className="mt-dialogue"
        role="dialog"
        aria-modal="true"
        aria-labelledby="mt-dialogue-titre"
        onClick={(event) => event.stopPropagation()}
      >
        <header className="mt-dialogue-entete">
          <div className="mt-avatar" aria-hidden="true">
            {initiales(developpeur.prenom, developpeur.nom)}
          </div>
          <div>
            <h2 id="mt-dialogue-titre">{nomComplet}</h2>
            <p className="mt-sous-titre">{developpeur.titreProfessionnel || "Développeur"}</p>
          </div>
          <button
            ref={boutonFermer}
            type="button"
            className="mt-fermer"
            onClick={onFermer}
            aria-label="Fermer l'analyse"
          >
            ×
          </button>
        </header>

        {chargement && (
          <p className="mt-message" role="status">
            Calcul du matching en cours...
          </p>
        )}

        {!chargement && erreur && (
          <div className="mt-message mt-message--erreur" role="alert">
            <p>{erreur}</p>
            <button type="button" className="mt-bouton" onClick={() => void charger()}>
              Réessayer
            </button>
          </div>
        )}

        {!chargement && !erreur && resultat && (
          <div className="mt-dialogue-corps">
            <div className="mt-dialogue-score">
              <JaugeMatching valeur={resultat.pourcentage} taille={132} etiquette={nomComplet} />
              <div>
                <p className="mt-niveau mt-niveau--grand">
                  {LIBELLES_NIVEAU[niveauMatching(resultat.pourcentage)]}
                </p>
                <p className="mt-calcul">{expliquerCalcul(resultat)}</p>
                <p className="mt-offre-ref">Offre : {resultat.offreTitre}</p>
              </div>
            </div>

            <div className="mt-colonnes">
              <div>
                <h3>Compétences possédées ({resultat.competencesCommunes.length})</h3>
                {resultat.competencesCommunes.length === 0 ? (
                  <p className="mt-vide">
                    Aucune compétence demandée n'est présente dans ce profil.
                  </p>
                ) : (
                  <ul className="mt-badges">
                    {resultat.competencesCommunes.map((c) => (
                      <li key={c} className="mt-badge mt-badge--ok">
                        {c}
                      </li>
                    ))}
                  </ul>
                )}
              </div>
              <div>
                <h3>Compétences manquantes ({resultat.competencesManquantes.length})</h3>
                {resultat.competencesManquantes.length === 0 ? (
                  <p className="mt-vide">Le profil couvre toutes les compétences demandées.</p>
                ) : (
                  <ul className="mt-badges">
                    {resultat.competencesManquantes.map((c) => (
                      <li key={c} className="mt-badge mt-badge--manque">
                        {c}
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          </div>
        )}

        <footer className="mt-dialogue-pied">
          <Link
            className="mt-lien"
            to="/organisation/developpeurs/$id"
            params={{ id: String(developpeur.developpeurId) }}
          >
            Consulter le profil complet
          </Link>
          <button type="button" className="mt-bouton mt-bouton--discret" onClick={onFermer}>
            Fermer
          </button>
        </footer>
      </section>
    </div>
  );
}

