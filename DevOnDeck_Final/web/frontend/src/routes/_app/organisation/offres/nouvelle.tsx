import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import CreerOffrePage from "@/features/organisation/pages/CreerOffrePage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/nouvelle")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Publier une offre — DevOnDeck" },
      {
        name: "description",
        content: "Publiez une nouvelle offre d'emploi sur DevOnDeck.",
      },
      { property: "og:title", content: "Publier une offre — DevOnDeck" },
      {
        property: "og:description",
        content: "Publiez une nouvelle offre d'emploi sur DevOnDeck.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <CreerOffrePage />
    </RequireRole>
  ),
});

