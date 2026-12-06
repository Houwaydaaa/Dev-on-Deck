import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import RubriqueEnAttente from "@/features/devondeck/pages/RubriqueEnAttente";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/candidatures")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Mes candidatures — DevOnDeck" },
      { name: "description", content: "Cette rubrique permettra de suivre les candidatures envoyées." },
      { property: "og:title", content: "Mes candidatures — DevOnDeck" },
      { property: "og:description", content: "Cette rubrique permettra de suivre les candidatures envoyées." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <RubriqueEnAttente title="Mes candidatures" description="Cette rubrique permettra de suivre les candidatures envoyées." />
    </RequireRole>
  ),
});
