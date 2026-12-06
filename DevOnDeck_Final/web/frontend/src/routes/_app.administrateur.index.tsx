import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import EspaceAdministrateur from "@/features/devondeck/pages/EspaceAdministrateur";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/administrateur/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Espace administrateur — DevOnDeck" },
      { name: "description", content: "Supervisez les comptes, les offres et l’activité de DevOnDeck." },
      { property: "og:title", content: "Espace administrateur — DevOnDeck" },
      { property: "og:description", content: "Supervisez les comptes, les offres et l’activité de DevOnDeck." },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ADMINISTRATEUR}>
      <EspaceAdministrateur />
    </RequireRole>
  ),
});
