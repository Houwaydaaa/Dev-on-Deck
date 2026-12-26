import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";

import { useAuth } from "../../devondeck/context/AuthContext";
import RoleDashboard from "../../devondeck/components/RoleDashboard";
import { getMesOffresDashboard, type OffreDashboard } from "../../devondeck/services/offreService";

export default function EspaceOrganisation() {
  const { user } = useAuth();

  const [offres, setOffres] = useState<OffreDashboard[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    async function chargerMesOffres() {
      try {
        setLoading(true);
        setErreur("");

        const data = await getMesOffresDashboard();
        setOffres(data);
      } catch (error) {
        setErreur(error instanceof Error ? error.message : "Impossible de charger vos offres.");
      } finally {
        setLoading(false);
      }
    }

    void chargerMesOffres();
  }, []);

  return (
    <>
      <RoleDashboard
        eyebrow="ESPACE ORGANISATION"
        title="Bienvenue"
        firstName={user?.displayName || ""}
        subtitle="Pilotez vos recrutements depuis un espace clair et centralisé."
        icon="building"
        heroTitle="Recrutez les talents de demain"
        heroDescription="Publiez vos besoins, consultez vos offres et retrouvez les candidatures de vos futurs collaborateurs."
        cards={[
          {
            title: "Publier une offre",
            description: "Accédez à l’espace de publication des offres.",
            to: "/organisation/offres/nouvelle",
            icon: "plus",
          },
          {
            title: "Mes offres",
            description: "Retrouvez les annonces publiées par votre organisation.",
            to: "/organisation/offres",
            icon: "briefcase",
          },
          {
            title: "Candidatures reçues",
            description: "Accédez aux candidatures associées à vos offres.",
            to: "/organisation/candidatures",
            icon: "clipboard",
          },
          {
            title: "Rechercher des développeurs",
            description: "Accédez à la recherche de profils selon les compétences.",
            to: "/organisation/developpeurs",
            icon: "users",
          },
        ]}
      />

      <section className="page organisation-offres-widget">
        <div className="section-heading">
          <h2>Mes offres récentes</h2>
          <p>Suivez vos annonces et les candidatures reçues.</p>
        </div>

        {loading && <p className="offres-message">Chargement de vos offres...</p>}

        {!loading && erreur && (
          <div className="offres-message offres-message--erreur">{erreur}</div>
        )}

        {!loading && !erreur && offres.length === 0 && (
          <div className="offres-message">
            Vous n’avez pas encore publié d’offres.
            <Link to="/organisation/offres/nouvelle">Publier une offre</Link>
          </div>
        )}

        {!loading && !erreur && offres.length > 0 && (
          <div className="organisation-offres-list">
            {offres.map((item) => (
              <article className="organisation-offre-card" key={item.offre.id}>
                <div className="organisation-offre-info">
                  <h3>{item.offre.title}</h3>

                  <p>
                    {item.offre.location} · {item.offre.contractType}
                  </p>

                  <span className="organisation-offre-status">{item.offre.status}</span>
                </div>

                <div className="organisation-offre-candidatures">
                  <strong>{item.nombreCandidatures}</strong>
                  <span>Candidature(s)</span>
                </div>

                <Link className="button button--quiet" to="/organisation/offres">
                  Voir mes offres
                </Link>
              </article>
            ))}
          </div>
        )}

        <div className="organisation-offres-footer">
          <Link className="button button--primary" to="/organisation/offres">
            Gérer toutes mes offres
          </Link>
        </div>
      </section>
    </>
  );
}

