import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import MesOffresPage from "@/features/organisation/pages/MesOffresPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Mes offres — DevOnDeck" },
      {
        name: "description",
        content: "Consultez et gérez les offres de votre organisation.",
      },
      { property: "og:title", content: "Mes offres — DevOnDeck" },
      {
        property: "og:description",
        content: "Consultez et gérez les offres de votre organisation.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <MesOffresPage />
    </RequireRole>
  ),
});

