import { Link } from "@tanstack/react-router";
import { useCallback, useEffect, useMemo, useState } from "react";
import type { OffreEmploi } from "../../devondeck/services/offreService";
import CarteMatching from "./CarteMatching";
import DetailMatching from "./DetailMatching";
import { pourcentageBorne, rangsExAequo } from "./matchingUtils";
import { listerMesOffres, obtenirClassement } from "./matchingService";
import type { ClassementMatching, MatchingResultat } from "./types";
import "./MatchingPage.css";

/** US-26 et US-27 : choisir une offre, voir les développeurs classés avec leur pourcentage. */
export default function MatchingPage() {
  const [offres, setOffres] = useState<OffreEmploi[]>([]);
  const [chargementOffres, setChargementOffres] = useState(true);
  const [erreurOffres, setErreurOffres] = useState("");
  const [offreId, setOffreId] = useState<number | null>(null);

  const [classement, setClassement] = useState<ClassementMatching | null>(null);
  const [chargementClassement, setChargementClassement] = useState(false);
  const [erreurClassement, setErreurClassement] = useState("");

  const [analyse, setAnalyse] = useState<MatchingResultat | null>(null);

  const chargerOffres = useCallback(async () => {
    setChargementOffres(true);
    setErreurOffres("");
    try {
      const liste = await listerMesOffres();
      setOffres(liste);
      setOffreId((courante) => courante ?? liste[0]?.id ?? null);
    } catch (error) {
      setErreurOffres(error instanceof Error ? error.message : "Impossible de charger vos offres.");
    } finally {
      setChargementOffres(false);
    }
  }, []);

  useEffect(() => {
    void chargerOffres();
  }, [chargerOffres]);

  const chargerClassement = useCallback(
    async (id: number, estAnnule: () => boolean = () => false) => {
      setChargementClassement(true);
      setErreurClassement("");
      try {
        const resultat = await obtenirClassement(id);
        if (!estAnnule()) setClassement(resultat);
      } catch (error) {
        if (!estAnnule()) {
          setClassement(null);
          setErreurClassement(
            error instanceof Error ? error.message : "Impossible de charger le classement.",
          );
        }
      } finally {
        if (!estAnnule()) setChargementClassement(false);
      }
    },
    [],
  );

  // Une seule réponse compte : si l'offre change pendant le chargement, l'ancienne est ignorée.
  useEffect(() => {
    if (offreId == null) return;
    let annule = false;
    setClassement(null);
    void chargerClassement(offreId, () => annule);
    return () => {
      annule = true;
    };
  }, [offreId, chargerClassement]);

  const exAequo = useMemo(() => rangsExAequo(classement?.developpeurs ?? []), [classement]);
  const meilleurScore = pourcentageBorne(classement?.developpeurs[0]?.pourcentage);
  const tresBonsProfils =
    classement?.developpeurs.filter((d) => pourcentageBorne(d.pourcentage) >= 80).length ?? 0;
  const offreChoisie = offres.find((o) => o.id === offreId) ?? null;

  return (
    <main className="mt-page">
      <header className="mt-entete">
        <h1>Matching profils et offres</h1>
        <p>
          Choisissez une offre : les développeurs sont classés selon les compétences qu'elle
          demande.
        </p>
      </header>

      {chargementOffres && (
        <p className="mt-message" role="status">
          Chargement de vos offres...
        </p>
      )}

      {!chargementOffres && erreurOffres && (
        <div className="mt-message mt-message--erreur" role="alert">
          <p>{erreurOffres}</p>
          <button type="button" className="mt-bouton" onClick={() => void chargerOffres()}>
            Réessayer
          </button>
        </div>
      )}

      {!chargementOffres && !erreurOffres && offres.length === 0 && (
        <div className="mt-message">
          <p>
            Vous n'avez pas encore publié d'offre. Publiez-en une pour voir les profils qui lui
            correspondent.
          </p>
          <Link className="mt-bouton" to="/organisation/offres/nouvelle">
            Publier une offre
          </Link>
        </div>
      )}

      {!chargementOffres && !erreurOffres && offres.length > 0 && (
        <>
          <section className="mt-panneau" aria-label="Choix de l'offre">
            <div className="mt-selecteur">
              <label htmlFor="mt-offre">Offre à analyser</label>
              <select
                id="mt-offre"
                value={offreId ?? ""}
                onChange={(event) => setOffreId(Number(event.target.value))}
              >
                {offres.map((offre) => (
                  <option key={offre.id} value={offre.id}>
                    {offre.title}
                    {offre.location ? ` — ${offre.location}` : ""}
                  </option>
                ))}
              </select>
            </div>

            {classement && classement.competencesRequises.length > 0 && (
              <div className="mt-requises">
                <p>Compétences demandées</p>
                <ul className="mt-badges mt-badges--clair">
                  {classement.competencesRequises.map((competence) => (
                    <li key={competence} className="mt-badge mt-badge--requise">
                      {competence}
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </section>

          {chargementClassement && (
            <ul className="mt-liste" aria-busy="true" aria-label="Chargement du classement">
              {[0, 1, 2].map((i) => (
                <li key={i} className="mt-carte mt-carte--chargement" aria-hidden="true" />
              ))}
            </ul>
          )}

          {!chargementClassement && erreurClassement && (
            <div className="mt-message mt-message--erreur" role="alert">
              <p>{erreurClassement}</p>
              <button
                type="button"
                className="mt-bouton"
                onClick={() => offreId != null && void chargerClassement(offreId)}
              >
                Réessayer
              </button>
            </div>
          )}

          {!chargementClassement && !erreurClassement && classement && !classement.evaluable && (
            <div className="mt-message">
              <p>
                L'offre « {classement.offreTitre} » ne précise aucune compétence : le matching ne
                peut pas être calculé. Ajoutez les compétences demandées pour obtenir un classement.
              </p>
              {offreChoisie && (
                <Link
                  className="mt-bouton"
                  to="/organisation/offres/$id/modifier"
                  params={{ id: String(offreChoisie.id) }}
                >
                  Modifier l'offre
                </Link>
              )}
            </div>
          )}

          {!chargementClassement &&
            !erreurClassement &&
            classement &&
            classement.evaluable &&
            classement.total === 0 && (
              <p className="mt-message">
                Aucun profil développeur n'est disponible pour le moment.
              </p>
            )}

          {!chargementClassement &&
            !erreurClassement &&
            classement &&
            classement.evaluable &&
            classement.total > 0 && (
              <>
                <dl className="mt-chiffres">
                  <div>
                    <dt>Profils classés</dt>
                    <dd>{classement.total}</dd>
                  </div>
                  <div>
                    <dt>Meilleur score</dt>
                    <dd>{meilleurScore} %</dd>
                  </div>
                  <div>
                    <dt>Profils à 80 % ou plus</dt>
                    <dd>{tresBonsProfils}</dd>
                  </div>
                </dl>

                <ol
                  className="mt-liste"
                  aria-label={`Classement des développeurs pour ${classement.offreTitre}`}
                >
                  {classement.developpeurs.map((dev) => (
                    <CarteMatching
                      key={dev.developpeurId}
                      developpeur={dev}
                      exAequo={dev.rang != null && exAequo.has(dev.rang)}
                      onAnalyser={setAnalyse}
                    />
                  ))}
                </ol>
              </>
            )}
        </>
      )}

      {analyse && offreId != null && (
        <DetailMatching offreId={offreId} developpeur={analyse} onFermer={() => setAnalyse(null)} />
      )}
    </main>
  );
}

