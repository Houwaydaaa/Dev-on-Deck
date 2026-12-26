import { useEffect, useState, type CSSProperties } from "react";
import { Link } from "@tanstack/react-router";

import Icon from "../../devondeck/components/Icon";
import { useAuth } from "../../devondeck/context/AuthContext";

import {
  getDeveloperProfile,
} from "../../devondeck/services/profileService";

import {
  getOffres,
  getMesCandidatures,
} from "../../devondeck/services/offreService";

import type {
  Offre,
  Candidature,
} from "../../devondeck/offres/types";

import type { Profile } from "../../devondeck/utils/profileValidation";

/** Ordre d'affichage des animations du tableau de bord. */
function reveal(order: number): CSSProperties {
  return { "--order": order } as CSSProperties;
}

/** Vérifie qu'une valeur contient réellement du texte. */
function estRenseigne(value: unknown): boolean {
  return typeof value === "string" && value.trim().length > 0;
}

/** Transforme les statuts techniques en libellés lisibles. */
function libelleStatut(statut: string): string {
  switch (statut?.toUpperCase()) {
    case "EN_ATTENTE":
      return "En attente";
    case "ACCEPTEE":
      return "Acceptée";
    case "REFUSEE":
      return "Refusée";
    default:
      return statut || "Statut indisponible";
  }
}

/** Tableau de bord développeur alimenté par les données réelles du backend. */
export default function EspaceDeveloppeur() {
  const { user, ready } = useAuth();

  const [profil, setProfil] = useState<Partial<Profile> | null>(null);
  const [offres, setOffres] = useState<Offre[]>([]);
  const [candidatures, setCandidatures] = useState<Candidature[]>([]);

  const [chargementProfil, setChargementProfil] = useState(true);
  const [chargementOffres, setChargementOffres] = useState(true);
  const [chargementCandidatures, setChargementCandidatures] = useState(true);

  const [erreurProfil, setErreurProfil] = useState("");
  const [erreurOffres, setErreurOffres] = useState("");
  const [erreurCandidatures, setErreurCandidatures] = useState("");

  useEffect(() => {
    if (!ready || !user || user.role !== "developpeur") {
      return;
    }

    let actif = true;

    async function chargerProfil() {
      setChargementProfil(true);
      setErreurProfil("");

      try {
        const resultat = await getDeveloperProfile(user);

        if (actif) {
          setProfil(resultat);
        }
      } catch (error) {
        if (actif) {
          setErreurProfil(
            error instanceof Error
              ? error.message
              : "Impossible de charger votre profil.",
          );
        }
      } finally {
        if (actif) setChargementProfil(false);
      }
    }

    async function chargerOffres() {
      setChargementOffres(true);
      setErreurOffres("");

      try {
        const resultat = await getOffres(0, 3);

        if (actif) {
          setOffres(resultat.content ?? []);
        }
      } catch (error) {
        if (actif) {
          setErreurOffres(
            error instanceof Error
              ? error.message
              : "Impossible de charger les offres.",
          );
        }
      } finally {
        if (actif) setChargementOffres(false);
      }
    }

    async function chargerCandidatures() {
      setChargementCandidatures(true);
      setErreurCandidatures("");

      try {
        const resultat = await getMesCandidatures();

        if (actif) {
          setCandidatures(resultat);
        }
      } catch (error) {
        if (actif) {
          setErreurCandidatures(
            error instanceof Error
              ? error.message
              : "Impossible de charger les candidatures.",
          );
        }
      } finally {
        if (actif) setChargementCandidatures(false);
      }
    }

    void chargerProfil();
    void chargerOffres();
    void chargerCandidatures();

    return () => {
      actif = false;
    };
  }, [ready, user]);

  // Attendre que la session réelle soit initialisée.
  if (!ready) {
    return (
      <div className="page">
        <p role="status">Chargement de votre espace...</p>
      </div>
    );
  }

  if (!user || user.role !== "developpeur") {
    return (
      <div className="page">
        <p role="alert">Vous devez être connecté en tant que développeur.</p>
      </div>
    );
  }

  // Calcul de la progression à partir des données réelles du profil.
  const etapesProfil = [
    {
      label: "Informations personnelles",
      complete: estRenseigne(profil?.prenom) && estRenseigne(profil?.nom),
    },
    {
      label: "Titre professionnel",
      complete: estRenseigne(profil?.titreProfessionnel),
    },
    {
      label: "Localisation",
      complete: estRenseigne(profil?.ville),
    },
    {
      label: "Compétences techniques",
      complete:
        Array.isArray(profil?.competencesPrincipales) &&
        profil.competencesPrincipales.length > 0,
    },
    {
      label: "Présentation professionnelle",
      complete: estRenseigne(profil?.bio) || estRenseigne(profil?.description),
    },
  ];

  const nombreEtapesTerminees = etapesProfil.filter(
    (etape) => etape.complete,
  ).length;

  const progression = Math.round(
    (nombreEtapesTerminees / etapesProfil.length) * 100,
  );

  const candidaturesActives = candidatures.filter(
    (candidature) =>
      candidature.statut?.toUpperCase() === "EN_ATTENTE",
  ).length;

  return (
    <div className="page developer-dashboard">
      <header
        className="developer-editorial reveal-block"
        style={reveal(0)}
      >
        <span className="code-motif" aria-hidden="true">
          &lt;/&gt;
        </span>

        <div className="developer-editorial-copy">
          <p className="eyebrow">Espace développeur</p>

          <h1>
            Bonjour {user.prenom || user.displayName || "et bienvenue"}
          </h1>

          <p>
            Retrouvez votre profil professionnel, les offres disponibles
            et le suivi de vos candidatures.
          </p>
        </div>

        <div className="developer-editorial-actions">
          <Link
            className="button button--primary"
            to="/developpeur/profil/creation"
          >
            {profil ? "Modifier mon profil" : "Créer mon profil"}
            <Icon name="arrow" size={18} />
          </Link>

          <Link
            className="button button--primary"
            to="/developpeur/recherches-sauvegardees"
          >
            Mes recherches sauvegardées
            <Icon name="arrow" size={18} />
          </Link>
        </div>
      </header>

      <div className="developer-grid">
        <div className="developer-main">
          {/* Progression calculée à partir du profil enregistré. */}
          <section
            className="dashboard-panel reveal-block"
            style={reveal(1)}
            aria-labelledby="profil-progression-titre"
          >
            <div className="dashboard-panel-header">
              <div>
                <h2 id="profil-progression-titre">
                  Finalisez votre profil
                </h2>
                <p>
                  Votre progression dépend des informations réellement
                  enregistrées.
                </p>
              </div>
            </div>

            {chargementProfil ? (
              <p role="status">Chargement du profil...</p>
            ) : erreurProfil ? (
              <p role="alert">{erreurProfil}</p>
            ) : (
              <>
                <div className="progress-summary">
                  <strong>
                    {nombreEtapesTerminees} étape(s) sur {etapesProfil.length}
                  </strong>
                  <span>{progression} % complété</span>
                </div>

                <div
                  className="profile-progress-track"
                  role="progressbar"
                  aria-label="Progression réelle du profil"
                  aria-valuemin={0}
                  aria-valuemax={100}
                  aria-valuenow={progression}
                >
                  <div
                    className="profile-progress-value"
                    style={{ width: `${progression}%` }}
                  />
                </div>

                <ul className="profile-checklist">
                  {etapesProfil.map((etape) => (
                    <li
                      key={etape.label}
                      className={etape.complete ? "is-complete" : ""}
                    >
                      <span className="check-step" aria-hidden="true">
                        {etape.complete ? (
                          <Icon name="check" size={15} />
                        ) : null}
                      </span>
                      {etape.label}
                    </li>
                  ))}
                </ul>
              </>
            )}

            <Link
              className="panel-link"
              to="/developpeur/profil/creation"
            >
              Mettre à jour mon profil
              <Icon name="arrow" size={16} />
            </Link>
          </section>

          {/* Les offres affichées proviennent du backend. */}
          <section
            className="dashboard-panel reveal-block"
            style={reveal(2)}
            aria-labelledby="offres-recentes-titre"
          >
            <div className="dashboard-panel-header">
              <div>
                <h2 id="offres-recentes-titre">Offres récentes</h2>
                <p>Les dernières offres disponibles sur DevOnDeck.</p>
              </div>
            </div>

            {chargementOffres ? (
              <p role="status">Chargement des offres...</p>
            ) : erreurOffres ? (
              <p role="alert">{erreurOffres}</p>
            ) : offres.length === 0 ? (
              <p>Aucune offre disponible pour le moment.</p>
            ) : (
              <ul className="offer-list">
                {offres.map((offre) => (
                  <li key={offre.id}>
                    <Link
                      className="offer-row"
                      to="/developpeur/offres"
                      aria-label={`Consulter l'offre ${offre.title}`}
                    >
                      <span
                        className="offer-company-mark"
                        aria-hidden="true"
                      >
                        {offre.company?.slice(0, 2).toUpperCase() || "OF"}
                      </span>

                      <div className="offer-copy">
                        <h3>{offre.title}</h3>
                        <p>
                          <span>{offre.company || "Organisation"}</span>
                          <span>
                            <Icon name="location" size={14} />
                            {offre.location || "Lieu non précisé"}
                          </span>
                        </p>
                      </div>
                    </Link>
                  </li>
                ))}
              </ul>
            )}

            <Link className="panel-link" to="/developpeur/offres">
              Voir toutes les offres
              <Icon name="arrow" size={16} />
            </Link>
          </section>
        </div>

        {/* Suivi des candidatures réelles. */}
        <aside
          className="developer-aside"
          aria-label="Suivi des candidatures"
        >
          <section
            className="dashboard-panel reveal-block"
            style={reveal(3)}
            aria-labelledby="candidatures-titre"
          >
            <div className="dashboard-panel-header">
              <div>
                <h2 id="candidatures-titre">Mes candidatures</h2>
                <p>Suivez les réponses des organisations.</p>
              </div>
            </div>

            {chargementCandidatures ? (
              <p role="status">Chargement des candidatures...</p>
            ) : erreurCandidatures ? (
              <p role="alert">{erreurCandidatures}</p>
            ) : (
              <>
                <div className="application-total">
                  <strong>{candidaturesActives}</strong>
                  <span>candidatures en attente</span>
                </div>

                {candidatures.length === 0 ? (
                  <p>Vous n'avez pas encore envoyé de candidature.</p>
                ) : (
                  <ul className="application-list">
                    {candidatures.slice(0, 5).map((candidature) => (
                      <li
                        key={candidature.id}
                        className="application-row"
                      >
                        <h3>
                          {candidature.titreOffre || "Offre sans titre"}
                        </h3>

                        <span
                          className={`status-badge${
                            candidature.statut?.toUpperCase() === "EN_ATTENTE"
                              ? " status-badge--review"
                              : ""
                          }`}
                        >
                          {libelleStatut(candidature.statut)}
                        </span>
                      </li>
                    ))}
                  </ul>
                )}
              </>
            )}

            <Link
              className="panel-link"
              to="/developpeur/candidatures"
            >
              Suivre mes candidatures
              <Icon name="arrow" size={16} />
            </Link>
          </section>
        </aside>
      </div>
    </div>
  );
}