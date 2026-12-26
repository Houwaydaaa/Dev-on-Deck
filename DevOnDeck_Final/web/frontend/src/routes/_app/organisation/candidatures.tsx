import { useEffect, useState } from "react";
import { createFileRoute } from "@tanstack/react-router";

import RequireRole from "@/features/devondeck/components/RequireRole";
import CandidaturesRecuesPage from "@/features/organisation/pages/CandidaturesRecuesPage";
import { getMesOffres, type OffreEmploi } from "@/features/devondeck/services/offreService";
import { ROLES } from "@/features/devondeck/utils/roles";

function ToutesLesCandidatures() {
  const [offres, setOffres] = useState<OffreEmploi[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    async function chargerOffres() {
      try {
        setLoading(true);
        setErreur("");

        const resultat = await getMesOffres(0, 100);
        setOffres(resultat.content);
      } catch (error) {
        setErreur(error instanceof Error ? error.message : "Impossible de charger vos offres.");
      } finally {
        setLoading(false);
      }
    }

    void chargerOffres();
  }, []);

  if (loading) {
    return (
      <div className="page">
        <h1>Candidatures reçues</h1>
        <p>Chargement de vos offres...</p>
      </div>
    );
  }

  if (erreur) {
    return (
      <div className="page">
        <h1>Candidatures reçues</h1>
        <p className="offres-message offres-message--erreur">{erreur}</p>
      </div>
    );
  }

  if (offres.length === 0) {
    return (
      <div className="page">
        <h1>Candidatures reçues</h1>
        <p className="offres-message">Vous n'avez pas encore publié d'offres.</p>
      </div>
    );
  }

  return (
    <div>
      {offres.map((offre) => (
        <CandidaturesRecuesPage key={offre.id} offreId={offre.id} />
      ))}
    </div>
  );
}

export const Route = createFileRoute("/_app/organisation/candidatures")({
  head: () => ({
    meta: [
      { title: "Candidatures reçues — DevOnDeck" },
      {
        name: "description",
        content: "Consultez les candidatures reçues pour vos offres.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <ToutesLesCandidatures />
    </RequireRole>
  ),
});

