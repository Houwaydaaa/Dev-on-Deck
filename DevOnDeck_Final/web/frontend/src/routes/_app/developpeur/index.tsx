import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import EspaceDeveloppeur from "@/features/developpeur/pages/EspaceDeveloppeur";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Espace développeur — DevOnDeck" },
      { name: "description", content: "Votre tableau de bord développeur sur DevOnDeck." },
      { property: "og:title", content: "Espace développeur — DevOnDeck" },
      { property: "og:description", content: "Votre tableau de bord développeur sur DevOnDeck." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <EspaceDeveloppeur />
    </RequireRole>
  ),
});

