import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import DeveloppeursPage from "@/features/devondeck/developpeurs/DeveloppeursPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/developpeurs/")({
  head: () => ({
    meta: [
      { title: "Rechercher des développeurs — DevOnDeck" },
      {
        name: "description",
        content: "Rechercher des développeurs selon leurs compétences et leurs profils.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <DeveloppeursPage />
    </RequireRole>
  ),
});

