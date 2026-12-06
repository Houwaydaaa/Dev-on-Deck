import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import OffreDetailsPage from "@/features/devondeck/offres/OffreDetailsPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/offres/$id")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Détail de l’offre — DevOnDeck" },
      { name: "description", content: "Consultez le détail d’une offre d’emploi." },
      { property: "og:title", content: "Détail de l’offre — DevOnDeck" },
      { property: "og:description", content: "Consultez le détail d’une offre d’emploi." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <OffreDetailsPage />
    </RequireRole>
  ),
});
