import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import EspaceOrganisation from "@/features/organisation/pages/EspaceOrganisation";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Espace organisation — DevOnDeck" },
      {
        name: "description",
        content: "Pilotez vos recrutements depuis votre espace organisation.",
      },
      { property: "og:title", content: "Espace organisation — DevOnDeck" },
      {
        property: "og:description",
        content: "Pilotez vos recrutements depuis votre espace organisation.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <EspaceOrganisation />
    </RequireRole>
  ),
});

