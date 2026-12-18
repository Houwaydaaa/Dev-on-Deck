import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "@tanstack/react-router";
import { listerDeveloppeurs, rechercherDeveloppeurs } from "./developpeurService";
import type { Developpeur } from "./types";
import "./DeveloppeursPage.css";

export default function DeveloppeursPage() {
  const [developpeurs, setDeveloppeurs] = useState<Developpeur[]>([]);
  const [recherche, setRecherche] = useState("");
  const [competence, setCompetence] = useState("");
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  const chargerDeveloppeurs = useCallback(async () => {
    setChargement(true);
    setErreur("");

    try {
      const resultat = competence.trim() ? await rechercherDeveloppeurs(competence.trim()) : await listerDeveloppeurs();
      setDeveloppeurs(resultat);
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Une erreur est survenue lors du chargement."
      );
    } finally {
      setChargement(false);
    }
  }, [competence]);

  useEffect(() => {
    void chargerDeveloppeurs();
  }, [chargerDeveloppeurs]);

  const resultats = useMemo(() => {
    const terme = recherche.trim().toLocaleLowerCase();

    if (!terme) return developpeurs;

    return developpeurs.filter((dev) => {
      const contenu = [
        dev.prenom,
        dev.nom,
        dev.titreProfessionnel,
        dev.ville,
        ...dev.competencesPrincipales,
        ...dev.competencesSupplementaires,
      ]
        .filter(Boolean)
        .join(" ")
        .toLocaleLowerCase();

      return contenu.includes(terme);
    });
  }, [developpeurs, recherche]);

  return (
    <main className="developpeurs-page">
      <header className="developpeurs-header">
        <div>
          <p className="developpeurs-eyebrow">TALENTS DÉVELOPPEURS</p>
          <h1>Rechercher des développeurs</h1>
          <p>
            Découvrez les profils et trouvez les compétences adaptées à vos besoins.
          </p>
        </div>
        <span className="developpeurs-count">
          {developpeurs.length} profil(s)
        </span>
      </header>

      <div className="developpeurs-search">
        <span aria-hidden="true">⌕</span>
        <input
          type="search"
          value={recherche}
          onChange={(event) => setRecherche(event.target.value)}
          placeholder="Rechercher par nom, ville ou titre..."
          aria-label="Rechercher un développeur"
        />
      </div>

      <div className="developpeurs-search">
        <span aria-hidden="true">⚙</span>
        <input
          type="search"
          value={competence}
          onChange={(event) => setCompetence(event.target.value)}
          placeholder="Filtrer par compétence (ex. Java, Python)..."
          aria-label="Filtrer par compétence"
        />
      </div>

      {chargement && (
        <p className="developpeurs-message" role="status">
          Chargement des développeurs...
        </p>
      )}

      {!chargement && erreur && (
        <div className="developpeurs-message developpeurs-error" role="alert">
          <p>{erreur}</p>
          <button type="button" onClick={() => void chargerDeveloppeurs()}>
            Réessayer
          </button>
        </div>
      )}

      {!chargement && !erreur && resultats.length === 0 && (
        <p className="developpeurs-message">
          {developpeurs.length === 0
            ? "Aucun profil développeur disponible pour le moment."
            : "Aucun développeur ne correspond à votre recherche."}
        </p>
      )}

      {!chargement && !erreur && resultats.length > 0 && (
        <section className="developpeurs-grid" aria-label="Liste des développeurs">
          {resultats.map((dev) => (
            <article className="developpeur-card" key={dev.id}>
              <div className="developpeur-card-top">
                <div className="developpeur-avatar" aria-hidden="true">
                  {(dev.prenom?.[0] || "?").toUpperCase()}
                  {(dev.nom?.[0] || "").toUpperCase()}
                </div>
                <div>
                  <h2>{dev.prenom} {dev.nom}</h2>
                  <p className="developpeur-title">
                    {dev.titreProfessionnel || "Développeur"}
                  </p>
                </div>
              </div>

              {dev.ville && (
                <p className="developpeur-city">⌖ {dev.ville}</p>
              )}

              <div className="developpeur-skills">
                {[...dev.competencesPrincipales, ...dev.competencesSupplementaires]
                  .filter(Boolean)
                  .slice(0, 8)
                  .map((competence, index) => (
                    <span key={`${competence}-${index}`}>{competence}</span>
                  ))}
              </div>

              {dev.bio && <p className="developpeur-bio">{dev.bio}</p>}

              <Link
                className="developpeur-details-link"
                to="/organisation/developpeurs/$id"
                params={{ id: String(dev.id) }}
              >
                Consulter le profil →
              </Link>
            </article>
          ))}
        </section>
      )}
    </main>
  );
}

