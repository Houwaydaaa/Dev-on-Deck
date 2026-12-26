import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import MesCandidaturesPage from "@/features/developpeur/pages/MesCandidaturesPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/candidatures")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Mes candidatures — DevOnDeck" },
      {
        name: "description",
        content: "Consultez et suivez vos candidatures envoyées.",
      },
      {
        property: "og:title",
        content: "Mes candidatures — DevOnDeck",
      },
      {
        property: "og:description",
        content: "Consultez et suivez vos candidatures envoyées.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <MesCandidaturesPage />
    </RequireRole>
  ),
});

