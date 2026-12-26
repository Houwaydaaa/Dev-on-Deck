import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import MesRecherchesSauvegardeesPage from "@/features/developpeur/pages/MesRecherchesSauvegardeesPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/recherches-sauvegardees")({
  head: () => ({
    meta: [
      { title: "Mes recherches sauvegardées — DevOnDeck" },
      {
        name: "description",
        content: "Retrouvez et relancez vos recherches d'offres sauvegardées.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.DEVELOPPEUR}>
      <MesRecherchesSauvegardeesPage />
    </RequireRole>
  ),
});

