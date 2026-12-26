import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import OffresPage from "@/features/devondeck/offres/OffresPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/offres/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Rechercher des offres — DevOnDeck" },
      { name: "description", content: "Parcourez les offres d’emploi proposées aux développeurs." },
      { property: "og:title", content: "Rechercher des offres — DevOnDeck" },
      {
        property: "og:description",
        content: "Parcourez les offres d’emploi proposées aux développeurs.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <OffresPage />
    </RequireRole>
  ),
});
