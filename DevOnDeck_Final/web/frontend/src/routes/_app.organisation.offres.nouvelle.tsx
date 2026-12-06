import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import RubriqueEnAttente from "@/features/devondeck/pages/RubriqueEnAttente";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/nouvelle")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Publier une offre — DevOnDeck" },
      { name: "description", content: "La création des offres sera accessible dans cette rubrique." },
      { property: "og:title", content: "Publier une offre — DevOnDeck" },
      { property: "og:description", content: "La création des offres sera accessible dans cette rubrique." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <RubriqueEnAttente title="Publier une offre" description="La création des offres sera accessible dans cette rubrique." />
    </RequireRole>
  ),
});
