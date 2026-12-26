
import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";

import {
  obtenirDeveloppeur,
} from "../developpeurs/developpeurService";

import type {
  Developpeur,
} from "../developpeurs/types";

import "./PublicDetails.css";

interface Props {
  id: number;
}

export default function PublicDeveloppeurDetailsPage({ id }: Props) {
  const [profil, setProfil] = useState<Developpeur | null>(null);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    let actif = true;

    async function charger() {
      setChargement(true);
      setErreur("");

      try {
        const resultat = await obtenirDeveloppeur(id);
        if (actif) setProfil(resultat);
      } catch (error) {
        if (actif) {
          setErreur(
            error instanceof Error
              ? error.message
              : "Impossible de charger ce profil.",
          );
        }
      } finally {
        if (actif) setChargement(false);
      }
    }

    void charger();

    return () => {
      actif = false;
    };
  }, [id]);

  if (chargement) {
    return (
      <main className="developpeurs-page">
        <p role="status">Chargement du profil...</p>
      </main>
    );
  }

  if (erreur || !profil) {
    return (
      <main className="developpeurs-page">
        <p role="alert">{erreur || "Profil introuvable."}</p>
        <Link to="/developpeurs">← Retour aux développeurs</Link>
      </main>
    );
  }

  const competences = [
    ...(profil.competencesPrincipales ?? []),
    ...(profil.competencesSupplementaires ?? []),
  ].filter(Boolean);

  return (
    <main className="developpeurs-page">
      <Link to="/developpeurs">← Retour aux développeurs</Link>

      <section className="public-developpeur-details">
        <div className="developpeur-card-top">
          <div className="developpeur-avatar" aria-hidden="true">
            {(profil.prenom?.[0] || "?").toUpperCase()}
            {(profil.nom?.[0] || "").toUpperCase()}
          </div>

          <div>
            <h1>{profil.prenom} {profil.nom}</h1>

            <p className="developpeur-title">
              {profil.titreProfessionnel || "Développeur"}
            </p>

            {profil.ville && (
              <p className="developpeur-city">⌖ {profil.ville}</p>
            )}
          </div>
        </div>

        {profil.bio && (
          <>
            <h2>Présentation</h2>
            <p>{profil.bio}</p>
          </>
        )}

        {profil.description && (
          <>
            <h2>À propos</h2>
            <p>{profil.description}</p>
          </>
        )}

        <h2>Compétences</h2>

        {competences.length > 0 ? (
          <div className="developpeur-skills">
            {competences.map((competence, index) => (
              <span key={`${competence}-${index}`}>
                {competence}
              </span>
            ))}
          </div>
        ) : (
          <p>Aucune compétence renseignée.</p>
        )}

        {profil.experiencesProfessionnelles?.length > 0 && (
          <>
            <h2>Expériences professionnelles</h2>
            <ul>
              {profil.experiencesProfessionnelles.map(
                (experience, index) => (
                  <li key={index}>{experience}</li>
                ),
              )}
            </ul>
          </>
        )}

        {profil.portfolioUrl && (
          <p>
            <strong>Portfolio :</strong>{" "}
            <a
              href={profil.portfolioUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              Consulter le portfolio
            </a>
          </p>
        )}

        <div className="public-developpeur-details__action">
          <p>Vous souhaitez contacter ce développeur ?</p>

          <Link to="/connexion" className="button button--primary">
            Se connecter pour contacter
          </Link>
        </div>
      </section>
    </main>
  );
}
