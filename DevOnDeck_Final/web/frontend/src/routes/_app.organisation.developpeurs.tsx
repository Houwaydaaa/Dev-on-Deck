import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import RubriqueEnAttente from "@/features/devondeck/pages/RubriqueEnAttente";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/developpeurs")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Rechercher des développeurs — DevOnDeck" },
      { name: "description", content: "La recherche et le filtrage des développeurs selon leurs compétences seront disponibles ici." },
      { property: "og:title", content: "Rechercher des développeurs — DevOnDeck" },
      { property: "og:description", content: "La recherche et le filtrage des développeurs selon leurs compétences seront disponibles ici." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <RubriqueEnAttente title="Rechercher des développeurs" description="La recherche et le filtrage des développeurs selon leurs compétences seront disponibles ici." />
    </RequireRole>
  ),
});
