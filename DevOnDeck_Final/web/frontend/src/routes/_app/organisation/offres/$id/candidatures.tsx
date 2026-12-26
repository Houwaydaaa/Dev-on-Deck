import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import CandidaturesRecuesPage from "@/features/organisation/pages/CandidaturesRecuesPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/offres/$id/candidatures")({
  head: () => ({
    meta: [
      { title: "Candidatures reçues — DevOnDeck" },
      {
        name: "description",
        content: "Consultez les candidatures reçues pour votre offre.",
      },
    ],
  }),
  component: PageCandidatures,
});

function PageCandidatures() {
  const { id } = Route.useParams();

  return (
    <RequireRole role={ROLES.ORGANISATION}>
      <CandidaturesRecuesPage offreId={Number(id)} />
    </RequireRole>
  );
}

