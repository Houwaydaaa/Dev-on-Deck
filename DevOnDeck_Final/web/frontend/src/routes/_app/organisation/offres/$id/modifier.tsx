import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import ModifierOffrePage from "@/features/organisation/pages/ModifierOffrePage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/$id/modifier")({
  head: () => ({
    meta: [
      { title: "Modifier une offre — DevOnDeck" },
      { name: "description", content: "Modifiez votre offre d'emploi." },
    ],
  }),
  component: PageModification,
});

function PageModification() {
  const { id } = Route.useParams();

  return (
    <RequireRole role={ROLES.ORGANISATION}>
      <ModifierOffrePage id={Number(id)} />
    </RequireRole>
  );
}

