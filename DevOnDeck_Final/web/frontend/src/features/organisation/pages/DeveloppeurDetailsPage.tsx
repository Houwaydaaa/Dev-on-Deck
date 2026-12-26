
import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "@tanstack/react-router";

import PublicHeader from "@/features/devondeck/components/PublicHeader";

import {
  listerDeveloppeurs,
  rechercherDeveloppeurs,
} from "@/features/devondeck/developpeurs/developpeurService";

import type { Developpeur } from "@/features/devondeck/developpeurs/types";

import "./DeveloppeursPage.css";

// Permet d'utiliser cette page dans l'espace organisation
// ou dans la partie publique du site.
interface Props {
  publicMode?: boolean;
}

export default function DeveloppeursPage({ publicMode = false }: Props) {
  // Liste des développeurs récupérés depuis le backend.
  const [developpeurs, setDeveloppeurs] = useState<Developpeur[]>([]);

  // Critères de recherche.
  const [recherche, setRecherche] = useState("");
  const [competence, setCompetence] = useState("");

  // États de chargement et d'erreur.
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  // Chargement des développeurs.
  const chargerDeveloppeurs = useCallback(async () => {
    setChargement(true);
    setErreur("");

    try {
      let donnees: Developpeur[];

      // Si une compétence est renseignée, utiliser la recherche
      // du backend. Sinon, récupérer tous les développeurs.
      if (competence.trim()) {
        donnees = await rechercherDeveloppeurs(competence.trim());
      } else {
        donnees = await listerDeveloppeurs();
      }

      setDeveloppeurs(donnees);
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Impossible de charger les développeurs.",
      );
    } finally {
      setChargement(false);
    }
  }, [competence]);

  // Recharger les données lorsque la compétence change.
  useEffect(() => {
    void chargerDeveloppeurs();
  }, [chargerDeveloppeurs]);

  // Filtrage local par nom, prénom, ville ou titre professionnel.
  const resultats = useMemo(() => {
    const terme = recherche.trim().toLowerCase();

    if (!terme) {
      return developpeurs;
    }

    return developpeurs.filter((dev) => {
      const nomComplet = `${dev.prenom} ${dev.nom}`.toLowerCase();

      return (
        nomComplet.includes(terme) ||
        dev.prenom?.toLowerCase().includes(terme) ||
        dev.nom?.toLowerCase().includes(terme) ||
        dev.ville?.toLowerCase().includes(terme) ||
        dev.titreProfessionnel?.toLowerCase().includes(terme)
      );
    });
  }, [developpeurs, recherche]);

  return (
    <>
      {/* Le header public apparaît uniquement en mode visiteur. */}
      {publicMode && <PublicHeader />}

      <main className="developpeurs-page">
        {/* En-tête de la page. */}
        <header className="page-heading">
          <span className="eyebrow">DEVONDECK</span>

          <h1>
            {publicMode
              ? "Découvrez nos développeurs"
              : "Rechercher des développeurs"}
          </h1>

          <p>
            Explorez les profils, les compétences et les expériences
            des talents du numérique.
          </p>
        </header>

        {/* Barre de recherche. */}
        <section className="developpeurs-search">
          <input
            type="search"
            value={recherche}
            onChange={(event) => setRecherche(event.target.value)}
            placeholder="Rechercher par nom, ville ou titre..."
            aria-label="Rechercher un développeur"
          />

          <input
            type="search"
            value={competence}
            onChange={(event) => setCompetence(event.target.value)}
            placeholder="Filtrer par compétence (ex. Java, Python)..."
            aria-label="Filtrer par compétence"
          />
        </section>

        {/* Nombre de résultats. */}
        {!chargement && !erreur && (
          <p className="developpeurs-count">
            {resultats.length} développeur(s) trouvé(s)
          </p>
        )}

        {/* Chargement. */}
        {chargement && (
          <p role="status" className="offres-message">
            Chargement des développeurs...
          </p>
        )}

        {/* Erreur avec possibilité de réessayer. */}
        {!chargement && erreur && (
          <div className="offres-message offres-message--erreur" role="alert">
            <p>{erreur}</p>

            <button
              type="button"
              className="button button--quiet"
              onClick={() => void chargerDeveloppeurs()}
            >
              Réessayer
            </button>
          </div>
        )}

        {/* Aucun résultat. */}
        {!chargement && !erreur && resultats.length === 0 && (
          <p className="offres-message">
            Aucun développeur ne correspond à votre recherche.
          </p>
        )}

        {/* Cartes des développeurs. */}
        {!chargement && !erreur && resultats.length > 0 && (
          <section className="developpeurs-list">
            {resultats.map((dev) => {
              const competences = [
                ...(dev.competencesPrincipales ?? []),
                ...(dev.competencesSupplementaires ?? []),
              ].filter(Boolean);

              return (
                <article className="developpeur-card" key={dev.id}>
                  <div className="developpeur-card-top">
                    <div className="developpeur-avatar" aria-hidden="true">
                      {(dev.prenom?.[0] || "?").toUpperCase()}
                      {(dev.nom?.[0] || "").toUpperCase()}
                    </div>

                    <div>
                      <h2>
                        {dev.prenom} {dev.nom}
                      </h2>

                      <p className="developpeur-title">
                        {dev.titreProfessionnel || "Développeur"}
                      </p>
                    </div>
                  </div>

                  {dev.ville && (
                    <p className="developpeur-city">⌖ {dev.ville}</p>
                  )}

                  {dev.bio && (
                    <p className="developpeur-bio">{dev.bio}</p>
                  )}

                  <div className="developpeur-skills">
                    {competences.length > 0 ? (
                      competences.slice(0, 8).map((skill, index) => (
                        <span key={`${skill}-${index}`}>{skill}</span>
                      ))
                    ) : (
                      <span>Aucune compétence renseignée</span>
                    )}
                  </div>

                  {/* Le lien dépend du contexte d'affichage. */}
                  {publicMode ? (
                    <Link
                      className="developpeur-details-link"
                      to="/developpeurs/$id"
                      params={{ id: String(dev.id) }}
                    >
                      Consulter le profil →
                    </Link>
                  ) : (
                    <Link
                      className="developpeur-details-link"
                      to="/organisation/developpeurs/$id"
                      params={{ id: String(dev.id) }}
                    >
                      Consulter le profil →
                    </Link>
                  )}
                </article>
              );
            })}
          </section>
        )}
      </main>
    </>
  );
}
