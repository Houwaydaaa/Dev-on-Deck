import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import RubriqueEnAttente from "@/features/devondeck/pages/RubriqueEnAttente";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/candidatures")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Candidatures reçues — DevOnDeck" },
      { name: "description", content: "Les candidatures reçues seront regroupées ici." },
      { property: "og:title", content: "Candidatures reçues — DevOnDeck" },
      { property: "og:description", content: "Les candidatures reçues seront regroupées ici." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <RubriqueEnAttente title="Candidatures reçues" description="Les candidatures reçues seront regroupées ici." />
    </RequireRole>
  ),
});
