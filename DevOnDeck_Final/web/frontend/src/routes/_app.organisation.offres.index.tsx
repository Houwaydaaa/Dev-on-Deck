import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import RubriqueEnAttente from "@/features/devondeck/pages/RubriqueEnAttente";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Mes offres — DevOnDeck" },
      { name: "description", content: "Les offres de votre organisation seront regroupées ici." },
      { property: "og:title", content: "Mes offres — DevOnDeck" },
      { property: "og:description", content: "Les offres de votre organisation seront regroupées ici." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <RubriqueEnAttente title="Mes offres" description="Les offres de votre organisation seront regroupées ici." />
    </RequireRole>
  ),
});
