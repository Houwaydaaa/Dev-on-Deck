import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import CreationProfil from "@/features/developpeur/pages/CreationProfil";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/profil/creation")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Mon profil — DevOnDeck" },
      { name: "description", content: "Créez votre profil développeur et prévisualisez-le." },
      { property: "og:title", content: "Mon profil — DevOnDeck" },
      {
        property: "og:description",
        content: "Créez votre profil développeur et prévisualisez-le.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <CreationProfil />
    </RequireRole>
  ),
});

